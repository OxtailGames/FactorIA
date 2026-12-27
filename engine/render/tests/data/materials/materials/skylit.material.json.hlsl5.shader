{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6476[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _737_fa_camera_pos : packoffset(c0);\n    float4 _737_fa_ambient : packoffset(c1);\n    float4 _737_fa_base_color : packoffset(c2);\n    float4 _737_fa_emissive : packoffset(c3);\n    float4 _737_fa_model_emissive : packoffset(c4);\n    float4 _737_fa_pbr : packoffset(c5);\n    float4 _737_fa_maps : packoffset(c6);\n    float4 _737_fa_fog : packoffset(c7);\n    float4 _737_fa_fog_b : packoffset(c8);\n    float4 _737_fa_fog_c : packoffset(c9);\n    float4 _737_fa_counts : packoffset(c10);\n    float4 _737_fa_env_sky : packoffset(c11);\n    float4 _737_fa_env_horizon : packoffset(c12);\n    float4 _737_fa_time : packoffset(c13);\n    float4 _737_fa_cl_vpx : packoffset(c14);\n    float4 _737_fa_cl_vpy : packoffset(c15);\n    float4 _737_fa_cl_vpw : packoffset(c16);\n    float4 _737_fa_cl_fwd : packoffset(c17);\n    float4 _737_fa_cl_grid : packoffset(c18);\n    float4 _737_fa_cl_info : packoffset(c19);\n    float4 _737_fa_layers_a : packoffset(c20);\n    float4 _737_fa_layers_b : packoffset(c21);\n    float4 _737_fa_layers_c : packoffset(c22);\n    float4 _737_fa_layers_d : packoffset(c23);\n    float4 _737_fa_ct_a : packoffset(c24);\n    float4 _737_fa_ct_b : packoffset(c25);\n    float4 _737_fa_ct_vpx : packoffset(c26);\n    float4 _737_fa_ct_vpy : packoffset(c27);\n    float4 _737_fa_ct_vpw : packoffset(c28);\n    float4 _737_fa_ct_fwd : packoffset(c29);\n    float4 _737_fa_tr_a : packoffset(c30);\n    float4 _737_fa_tr_b : packoffset(c31);\n    float4 _737_fa_probe_sh[9] : packoffset(c32);\n    float4 _737_fa_atlas : packoffset(c41);\n    float4 _737_fa_rpa_tile : packoffset(c42);\n    float4 _737_fa_rpa_pos : packoffset(c43);\n    float4 _737_fa_rpa_bx : packoffset(c44);\n    float4 _737_fa_rpa_by : packoffset(c45);\n    float4 _737_fa_rpa_bz : packoffset(c46);\n    float4 _737_fa_rpb_tile : packoffset(c47);\n    float4 _737_fa_rpb_pos : packoffset(c48);\n    float4 _737_fa_rpb_bx : packoffset(c49);\n    float4 _737_fa_rpb_by : packoffset(c50);\n    float4 _737_fa_rpb_bz : packoffset(c51);\n    float4 _737_fa_gi : packoffset(c52);\n    float4 _737_fa_gi_px : packoffset(c53);\n    float4 _737_fa_pv : packoffset(c54);\n    float4 _737_fa_retro : packoffset(c55);\n    float4 _737_fa_retro_b : packoffset(c56);\n    float4 _737_fa_layers_e : packoffset(c57);\n    float4 _737_fa_layers_f : packoffset(c58);\n    float4 _737_fa_leaf_a : packoffset(c59);\n    float4 _737_fa_leaf_b : packoffset(c60);\n    float4 _737_fa_weather : packoffset(c61);\n    float4 _737_fa_weather2 : packoffset(c62);\n    float4 _737_fa_weather3 : packoffset(c63);\n    float4 _737_fa_weather4 : packoffset(c64);\n    float4 _737_fa_camera_pos_r : packoffset(c65);\n    float4 _737_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2412_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2412_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2412_fa_shadow_info[4] : packoffset(c20);\n    float4 _2412_fa_shadow_split : packoffset(c24);\n    float4 _2412_fa_shadow_cfg : packoffset(c25);\n    float4 _2412_fa_shadow_bias : packoffset(c26);\n    float4 _2412_fa_shadow_eye : packoffset(c27);\n    float4 _2412_fa_shadow_fwd : packoffset(c28);\n    float4 _2412_fa_shadow_lcfg : packoffset(c29);\n    float4 _2412_fa_vsm_win[12] : packoffset(c30);\n    float4 _2412_fa_vsm_ax : packoffset(c42);\n    float4 _2412_fa_vsm_ay : packoffset(c43);\n    float4 _2412_fa_vsm_az : packoffset(c44);\n    float4 _2412_fa_vsm_sel : packoffset(c45);\n    float4 _2412_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7801;\n    if (_737_fa_retro_b.z > 0.5f)\n    {\n        _7801 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7801 = uv;\n    }\n    return _7801;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1674 = _737_fa_cl_info.x < 0.0f;\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = _737_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    bool _1689;\n    if (!_1681)\n    {\n        _1689 = _737_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1689 = _1681;\n    }\n    bool _1696;\n    if (!_1689)\n    {\n        _1696 = _737_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1696 = _1689;\n    }\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = _737_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    if (_1703)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1713 = float4(world_pos, 1.0f);\n    float _1719 = dot(_737_fa_cl_vpw, _1713);\n    if (!(_1719 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1741 = float2(dot(_737_fa_cl_vpx, _1713), dot(_737_fa_cl_vpy, _1713)) / _1719.xx;\n    int _1745 = int(_737_fa_cl_grid.x);\n    int _1749 = int(_737_fa_cl_grid.y);\n    int param = (int(_737_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_737_fa_cl_fwd.xyz, world_pos) + _737_fa_cl_fwd.w, _737_fa_cl_grid.w) / _737_fa_cl_grid.w) * _737_fa_cl_grid.z)), 0, int(_737_fa_cl_info.y) - 1) * _1749) + clamp(int(floor(((_1741.y * 0.5f) + 0.5f) * _737_fa_cl_grid.y)), 0, _1749 - 1)) * _1745)) + clamp(int(floor(((_1741.x * 0.5f) + 0.5f) * _737_fa_cl_grid.x)), 0, _1745 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1825 = fa_cluster_texel(param);\n    return int2(int(_1825.x), int(_1825.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7497 = dot(_737_fa_ct_fwd.xyz, world_pos) + _737_fa_ct_fwd.w;\n    float _7500 = fwidth(_7497);\n    bool _7503 = _737_fa_ct_b.y > 0.5f;\n    bool _7510;\n    if (!_7503)\n    {\n        _7510 = _737_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7510 = _7503;\n    }\n    if (_7510)\n    {\n        fa_rt_slope = min(1.5f * _7500, 0.100000001490116119384765625f * _7497);\n    }\n    fa_cl_ndir = int(_737_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7525 = fa_cluster_lookup(param);\n    fa_cl_slot = _7525.x;\n    fa_cl_local = _7525.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7785 = fa_linear_to_srgb(param);\n        c = _7785;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7793 = fa_srgb_to_linear(param_1);\n            c = _7793;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _546;\n    if (i.front_facing)\n    {\n        _546 = i.world_normal;\n    }\n    else\n    {\n        _546 = -i.world_normal;\n    }\n    float3 _570 = normalize(i.world_tangent.xyz - (_546 * dot(_546, i.world_tangent.xyz)));\n    float3 _597 = normalize(((_570 * m.x) + ((cross(_546, _570) * i.world_tangent.w) * m.y)) + (_546 * m.z));\n    float3 _600;\n    if (i.front_facing)\n    {\n        _600 = _597;\n    }\n    else\n    {\n        _600 = -_597;\n    }\n    return _600;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _737_fa_env_horizon.w);\n    float param = _737_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7947 = fa_tex_fix(param_2, param_3);\n    float4 _12267 = base_t;\n    _12267.x = _7947.x;\n    _12267.y = _7947.y;\n    _12267.z = _7947.z;\n    base_t = _12267;\n    float4 _7961 = (_12267 * _737_fa_base_color) * i.vertex_color;\n    float3 _11969 = i.world_normal;\n    float2 _11992 = 0.0f.xx;\n    if (_737_fa_maps.z > 0.5f)\n    {\n        float param_4 = _737_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _737_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7996 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7996 * 2.0f) - 1.0f.xxx;\n        bool _8003 = _737_fa_layers_f.w > 0.5f;\n        bool _8010;\n        if (_8003)\n        {\n            _8010 = _737_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8010 = _8003;\n        }\n        if (_8010)\n        {\n            _11992 = m.xy;\n        }\n        else\n        {\n            float3 _8019 = m;\n            float2 _8021 = _8019.xy * _737_fa_maps.x;\n            float3 _12275 = _8019;\n            _12275.x = _8021.x;\n            _12275.y = _8021.y;\n            m = _12275;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12275;\n            _11969 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _737_fa_env_horizon.w);\n    float param_10 = _737_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8051 = fa_tex_fix(param_12, param_13);\n    float4 _12278 = mrt;\n    _12278.x = _8051.x;\n    _12278.y = _8051.y;\n    _12278.z = _8051.z;\n    mrt = _12278;\n    float4 _8081 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _737_fa_env_horizon.w);\n    float param_14 = _737_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8081.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8092 = fa_tex_fix(param_16, param_17);\n    float param_18 = _737_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _737_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8124 = fa_tex_fix(param_20, param_21);\n    float _11974 = _737_fa_layers_a.x;\n    float _11975 = _737_fa_layers_a.y;\n    float _11978 = _737_fa_layers_a.z;\n    float _11977 = _737_fa_layers_b.w;\n    float _11980 = _737_fa_layers_c.x;\n    if (_737_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_737_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11974 *= _8092.y;\n            _11975 *= _8092.z;\n            _11977 *= _8081.w;\n        }\n        if (_737_fa_layers_c.z > 1.5f)\n        {\n            _11978 *= mrt.x;\n            _11980 *= mrt.w;\n        }\n    }\n    Surface _12019 = { _7961.xyz, _7961.w, _11969, clamp(_737_fa_pbr.x * _8051.z, 0.0f, 1.0f), clamp(_737_fa_pbr.y * _8051.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_737_fa_maps.y * (_8092.x - 1.0f)), _737_fa_emissive.xyz + (_737_fa_model_emissive.xyz * _8124), _11974, _11975, _737_fa_layers_b.xyz, _11977, _11978, _737_fa_layers_a.w, _11980, _737_fa_layers_c.y, _737_fa_layers_d.xyz, _737_fa_tr_a.x, _737_fa_tr_a.y, _737_fa_tr_b.xyz, _737_fa_tr_a.z, _737_fa_layers_e.x, _737_fa_layers_e.y, _737_fa_layers_e.z, _737_fa_layers_f.xyz, _737_fa_layers_e.w, _11992 };\n    return _12019;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1905 = rect.zw - rect.xy;\n    float2 _1909 = _1905 * atlas;\n    float2 _1913 = ddx * _1909;\n    float2 _1917 = ddy * _1909;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1905), clamp(0.5f * log2(max(max(dot(_1913, _1913), dot(_1917, _1917)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1950 = _737_fa_counts.y < 0.5f;\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = _737_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return;\n    }\n    float3 _1963 = ddx(world_pos);\n    float3 _1966 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1970 = fa_cluster_texel(param);\n    int _1974 = int(_1970.w);\n    if (_1974 < 1)\n    {\n        return;\n    }\n    int _1984 = int(_737_fa_counts.y + 0.5f);\n    int param_1 = _1984;\n    float4 _1988 = fa_light_texel(param_1);\n    float2 _1991 = _1988.yz;\n    int _1995 = int(_1988.w);\n    int param_2 = _1984 + 1;\n    float4 _2000 = fa_light_texel(param_2);\n    float _2001 = _2000.x;\n    int _2007 = int(_737_fa_counts.w + 0.5f) - 1;\n    int _2011 = int(_1970.z);\n    float3 _2276;\n    for (int k = 0; k < _1974; k++)\n    {\n        int _2024 = _2011 + k;\n        int param_3 = _1995 + (_2024 >> 2);\n        int _2041 = (_1984 + 2) + (int(fa_light_texel(param_3)[_2024 & 3]) * 7);\n        int param_4 = _2041 + 6;\n        float4 _2046 = fa_light_texel(param_4);\n        if (((int(_2046.w + 0.5f) >> _2007) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2041;\n        float4 _2061 = fa_light_texel(param_5);\n        int param_6 = _2041 + 1;\n        float4 _2066 = fa_light_texel(param_6);\n        int param_7 = _2041 + 2;\n        float4 _2071 = fa_light_texel(param_7);\n        float3 _2074 = _2061.xyz;\n        float _2079 = dot(_2074, world_pos) + _2061.w;\n        float3 _2081 = _2066.xyz;\n        float _2086 = dot(_2081, world_pos) + _2066.w;\n        float3 _2088 = _2071.xyz;\n        float _2093 = dot(_2088, world_pos) + _2071.w;\n        bool _2098 = abs(_2079) > 0.5f;\n        bool _2106;\n        if (!_2098)\n        {\n            _2106 = abs(_2086) > 0.5f;\n        }\n        else\n        {\n            _2106 = _2098;\n        }\n        bool _2114;\n        if (!_2106)\n        {\n            _2114 = abs(_2093) > 0.5f;\n        }\n        else\n        {\n            _2114 = _2106;\n        }\n        if (_2114)\n        {\n            continue;\n        }\n        float _2129 = clamp(dot(geo_normal, normalize(_2088)) * _2046.z, 0.0f, 1.0f);\n        if (_2129 <= 0.0f)\n        {\n            continue;\n        }\n        float _2149 = (clamp((0.5f - abs(_2093)) * 10.0f, 0.0f, 1.0f) * _2129) * _2046.x;\n        float2 _2157 = float2(_2079 + 0.5f, 0.5f - _2086);\n        float2 _2167 = float2(dot(_2074, _1963), dot(_2081, _1963));\n        float2 _2177 = float2(dot(_2074, _1966), dot(_2081, _1966));\n        int param_8 = _2041 + 5;\n        float4 _2182 = fa_light_texel(param_8);\n        int param_9 = _2041 + 3;\n        float4 _2187 = fa_light_texel(param_9);\n        int param_10 = _2041 + 4;\n        float4 _2192 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2182.xyz;\n        bool _2202 = _2187.z > _2187.x;\n        if (_2202)\n        {\n            float4 param_11 = _2187;\n            float2 param_12 = _2157;\n            float2 param_13 = _1991;\n            float2 param_14 = _2167;\n            float2 param_15 = _2177;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2001 > 0.5f) && (_2001 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2228 = fa_dc_to_linear(param_16);\n                float4 _12070 = tx;\n                _12070.x = _2228.x;\n                _12070.y = _2228.y;\n                _12070.z = _2228.z;\n                tx = _12070;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2149 * tex_a) * _2182.w, 0.0f, 1.0f).xxx);\n        if (_2192.z > _2192.x)\n        {\n            float4 param_17 = _2192;\n            float2 param_18 = _2157;\n            float2 param_19 = _1991;\n            float2 param_20 = _2167;\n            float2 param_21 = _2177;\n            float4 _2272 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2001 > 1.5f)\n            {\n                float3 param_22 = _2272.xyz;\n                float3 _2282 = fa_dc_to_srgb(param_22);\n                _2276 = _2282;\n            }\n            else\n            {\n                _2276 = _2272.xyz;\n            }\n            float3 _2291 = (_2276 * 2.0f) - 1.0f.xxx;\n            float2 _2296 = _2291.xy * _2046.y;\n            float3 _2318 = (normalize(_2074) * _2296.x) + (normalize(_2081) * _2296.y);\n            float3 _2321 = normalize(normal);\n            normal = normalize(lerp(_2321, normalize((_2321 * max(_2291.z, 0.0500000007450580596923828125f)) + (_2318 - (_2321 * dot(_2321, _2318)))), clamp(_2149 * (_2202 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8455 = ix < org.x;\n    bool _8464;\n    if (!_8455)\n    {\n        _8464 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8464 = _8455;\n    }\n    bool _8472;\n    if (!_8464)\n    {\n        _8472 = iz < org.y;\n    }\n    else\n    {\n        _8472 = _8464;\n    }\n    bool _8481;\n    if (!_8472)\n    {\n        _8481 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8481 = _8472;\n    }\n    if (_8481)\n    {\n        return 0.0f;\n    }\n    int _8491 = ((ix & 31) * 32) + (iz & 31);\n    int _8496 = base + (_8491 >> 2);\n    float4 _8507 = fa_light_tex.Load(int3(int2(_8496 & 1023, _8496 >> 10), 0));\n    int _8510 = _8491 & 3;\n    float _8514;\n    if (_8510 == 0)\n    {\n        _8514 = _8507.x;\n    }\n    else\n    {\n        float _8522;\n        if (_8510 == 1)\n        {\n            _8522 = _8507.y;\n        }\n        else\n        {\n            float _8530;\n            if (_8510 == 2)\n            {\n                _8530 = _8507.z;\n            }\n            else\n            {\n                _8530 = _8507.w;\n            }\n            _8522 = _8530;\n        }\n        _8514 = _8522;\n    }\n    return float(y < (_8514 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_737_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8560 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8565 = _8560.xz - 0.5f.xx;\n    float2 _8568 = floor(_8565);\n    float2 _8572 = _8565 - _8568;\n    int _8576 = int(_8568.x);\n    int _8580 = int(_8568.y);\n    int _8584 = int(_737_fa_weather3.x);\n    int2 _8592 = int2(int(_737_fa_weather3.y), int(_737_fa_weather3.z));\n    int param = _8576;\n    int param_1 = _8580;\n    float _8600 = _8560.y;\n    float param_2 = _8600;\n    int param_3 = _8584;\n    int2 param_4 = _8592;\n    int _8608 = _8576 + 1;\n    int param_5 = _8608;\n    int param_6 = _8580;\n    float param_7 = _8600;\n    int param_8 = _8584;\n    int2 param_9 = _8592;\n    int _8622 = _8580 + 1;\n    int param_10 = _8576;\n    int param_11 = _8622;\n    float param_12 = _8600;\n    int param_13 = _8584;\n    int2 param_14 = _8592;\n    int param_15 = _8608;\n    int param_16 = _8622;\n    float param_17 = _8600;\n    int param_18 = _8584;\n    int2 param_19 = _8592;\n    float _8652 = _8572.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8652), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8652), _8572.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _737_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8242 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8252 = _8242 + dot(_8242, _8242.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8252.x + _8252.y) * _8252.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8266 = floor(p);\n    float2 _8269 = frac(p);\n    float2 _8277 = (_8269 * _8269) * (3.0f.xx - (_8269 * 2.0f));\n    float2 _8282 = mod(_8266, period.xx);\n    float2 _8289 = mod(_8266 + 1.0f.xx, period.xx);\n    float2 param = _8282;\n    float2 param_1 = float2(_8289.x, _8282.y);\n    float _8301 = _8277.x;\n    float2 param_2 = float2(_8282.x, _8289.y);\n    float2 param_3 = _8289;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8301), lerp(fa_hash21(param_2), fa_hash21(param_3), _8301), _8277.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8344 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8344 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8352 = xz * 3.0f;\n    float2 _8358 = mod(floor(_8352), 3840.0f.xx);\n    float2 param = _8358 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8376 = frac(_8352) - 0.5f.xx;\n    float2 param_1 = _8358 + 3.0f.xx;\n    float2 param_2 = _8358 + 29.0f.xx;\n    float2 _8394 = _8376 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8358 + 17.0f.xx;\n    float _8406 = frac((_737_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8409 = length(_8394);\n    float _8414 = _8409 - (_8406 * 0.3499999940395355224609375f);\n    return (_8394 / max(_8409, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8414 * 70.0f) * (((1.0f - _8406) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8414)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8376.x), abs(_8376.y))))) * _8344);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8668 = clamp(_737_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8668;\n    float _8672 = clamp(_737_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8672;\n    float _8676 = clamp(_737_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8676;\n    if (((_8668 <= 0.0f) && (_8672 <= 0.0f)) && (_8676 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8694 = 1.0f - fa_shelter(param);\n    float _8696 = wet;\n    float _8697 = _8696 * _8694;\n    wet = _8697;\n    float _8699 = snow;\n    float _8700 = _8699 * _8694;\n    snow = _8700;\n    float _8702 = pud;\n    float _8703 = _8702 * _8694;\n    pud = _8703;\n    if (((_8697 <= 0.0f) && (_8700 <= 0.0f)) && (_8703 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8718 = s.normal;\n    float _8722 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8718).y);\n    float _8725 = s.metallic;\n    float _8727 = 1.0f - clamp(_8725, 0.0f, 1.0f);\n    float _8731 = 1.0f - _8722;\n    float _8732 = wet * _8731;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8732) * _8727));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8732);\n    float _8755 = (0.300000011920928955078125f * _8732) * _8727;\n    if (_8755 > s.clearcoat)\n    {\n        s.clearcoat = _8755;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8768;\n    if (pud > 0.0f)\n    {\n        _8768 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8768 = 0.0f;\n    }\n    if (_8768 > 0.0f)\n    {\n        float2 _8786 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8786 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8786 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8820 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8768) * _8731;\n        if (_8820 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8820.xxx);\n            float _8835 = clamp(_737_fa_weather2.x, 0.0f, 1.0f);\n            if (_8835 > 0.0f)\n            {\n                float2 param_5 = _8786;\n                float param_6 = _8835;\n                float param_7 = fa_footprint;\n                float2 _8847 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8847.x, 0.0f, _8847.y) * _8820);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8820));\n            s.metallic *= (1.0f - _8820);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8820);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8820);\n            s.clearcoat = max(s.clearcoat, _8820);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_737_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8722 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8731;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8722);\n    s.clearcoat *= _8731;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9551 = float(3 << rootLevel);\n    float span = _9551;\n    float3 _9557 = floor(rel / _9551.xxx);\n    bool _9560 = any(bool3(_9557.x < 0.0f.xxx.x, _9557.y < 0.0f.xxx.y, _9557.z < 0.0f.xxx.z));\n    bool _9568;\n    if (!_9560)\n    {\n        _9568 = any(bool3(_9557.x >= dims.x, _9557.y >= dims.y, _9557.z >= dims.z));\n    }\n    else\n    {\n        _9568 = _9560;\n    }\n    if (_9568)\n    {\n        return 0;\n    }\n    int _9588 = int((_9557.x + (dims.x * (_9557.y + (dims.y * _9557.z)))) + 0.5f);\n    int param = base + (_9588 / 4);\n    int code = int(fa_light_texel(param)[_9588 & 3]);\n    float3 org = _9557 * span;\n    int _9606 = rootLevel + 2;\n    for (int k = 0; (k < _9606) && (code > 0); k++)\n    {\n        float _9619 = span;\n        float _9620 = _9619 * 0.5f;\n        span = _9620;\n        float3 _9622 = org;\n        float3 _9627 = step(_9622 + _9620.xxx, rel);\n        org = _9622 + (_9627 * _9620);\n        int _9645 = int(((_9627.x + (2.0f * _9627.y)) + (4.0f * _9627.z)) + 0.5f);\n        int param_1 = (base + code) + (_9645 / 4);\n        code = int(fa_light_texel(param_1)[_9645 & 3]);\n    }\n    int _9662;\n    if (code < 0)\n    {\n        _9662 = -code;\n    }\n    else\n    {\n        _9662 = 0;\n    }\n    return _9662;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5620_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5620_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5581 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5584 = _5581.x;\n    float _5586 = _5581.z;\n    float2 e = float2(_5584, _5586);\n    if (_5581.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5586)) * ((_5584 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5584)) * ((_5586 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9677 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9685 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9693 = fa_light_texel(param_2);\n    float _9697 = max(_9677.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9705 = (fa_world_pos - _9677.xyz) / _9697.xxx;\n    int _9712 = region + int(_9693.x + 0.5f);\n    int param_3 = _9712;\n    float3 param_4 = _9705;\n    float3 param_5 = _9685.xyz;\n    int param_6 = int(_9685.w + 0.5f);\n    int _9726 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9726 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9740 = _9705 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9744 = _9712 + _9726;\n    int param_7 = _9744;\n    float4 _9746 = fa_light_texel(param_7);\n    bool _9750 = _9746.x < 0.0f;\n    int _9753;\n    if (_9750)\n    {\n        _9753 = min(int(_9746.y + 0.5f), 8);\n    }\n    else\n    {\n        _9753 = 1;\n    }\n    float _9767 = 0.3257350027561187744140625f * n.y;\n    float _9771 = 0.3257350027561187744140625f * n.z;\n    float _9775 = 0.3257350027561187744140625f * n.x;\n    float _9782 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9789 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9798 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9805 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9818 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9828 = 8 + int(_9693.w);\n    int _9840;\n    float _9996;\n    float _10009;\n    float _10023;\n    for (int i = 0; i < _9753; i++)\n    {\n        if (_9750)\n        {\n            int param_8 = (_9744 + 1) + (i / 4);\n            _9840 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9840 = _9726;\n        }\n        float4 brick = _9746;\n        if (_9750)\n        {\n            int param_9 = _9712 + _9840;\n            brick = fa_light_texel(param_9);\n        }\n        int _9873 = int(brick.x + 0.5f);\n        int _9876 = _9873 & 15;\n        float _9880 = float(1 << _9876);\n        bool _9883 = !_9750;\n        bool _9889;\n        if (_9883)\n        {\n            _9889 = (_9873 & 16) != 0;\n        }\n        else\n        {\n            _9889 = _9883;\n        }\n        bool _9893 = (_9873 & 32) != 0;\n        float3 spot = _9705;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9750)\n        {\n            float3 _9902 = spot;\n            float3 _9911 = clamp(_9902, brick.yzw, brick.yzw + (3.0f * _9880).xxx);\n            float _9918 = 1.0f - (length(_9902 - _9911) / _9880);\n            within = _9918;\n            spot = _9911;\n            if (!(_9918 > 0.0f))\n            {\n                continue;\n            }\n            float _9928 = 1.0f - within;\n            pull = within / max(_9928 * _9928, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9697 * _9880;\n            info.x = float(_9876);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9955 = (spot - brick.yzw) / _9880.xxx;\n        float3 _9958 = floor(_9955);\n        float3 _9959 = clamp(_9958, 0.0f.xxx, 2.0f.xxx);\n        float3 _9964 = clamp(_9955 - _9959, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9828; k++)\n        {\n            float _9982 = float(k & 1);\n            float _9986 = float((k >> 1) & 1);\n            float _9990 = float((k >> 2) & 1);\n            if (_9982 > 0.5f)\n            {\n                _9996 = _9964.x;\n            }\n            else\n            {\n                _9996 = 1.0f - _9964.x;\n            }\n            if (_9986 > 0.5f)\n            {\n                _10009 = _9964.y;\n            }\n            else\n            {\n                _10009 = 1.0f - _9964.y;\n            }\n            if (_9990 > 0.5f)\n            {\n                _10023 = _9964.z;\n            }\n            else\n            {\n                _10023 = 1.0f - _9964.z;\n            }\n            float w = (_9996 * _10009) * _10023;\n            float3 _10037 = _9959 + float3(_9982, _9986, _9990);\n            int _10050 = int(((_10037.x + (4.0f * _10037.y)) + (16.0f * _10037.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9712 + _9840) + 1) + (_10050 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10070 = int(blocks[_10050 & 3]);\n            if (_10070 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10070 < 0))\n            {\n                continue;\n            }\n            float2 _10097 = float2(float(_10070 % 102) * 10.0f, 1024.0f + (float(_10070 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9893)\n            {\n                float2 param_11 = _10097 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10120 = ((_9740 - (brick.yzw + (_10037 * _9880))) * _9697) - moved;\n            float _10123 = length(_10120);\n            if (_10123 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10132 = _10120 / _10123.xxx;\n                float _10139 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10132, n)) * 0.5f);\n                w *= (_10139 * _10139);\n                if (!_9889)\n                {\n                    float3 param_12 = _10132;\n                    float2 param_13 = (_10097 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10160 = fa_gi_fetch(param_13);\n                    float _10167 = min(_10123 / _9693.y, 1.0f);\n                    float _10170 = _10160.x;\n                    if (_10167 > _10170)\n                    {\n                        float _10183 = max(_10160.y - (_10170 * _10170), 0.0f);\n                        float _10188 = _10167 - _10170;\n                        float _10197 = _10183 / max(_10183 + (_10188 * _10188), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10197 * _10197) * _10197);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10097 + float2(0.5f, 10.5f);\n            float4 _10217 = fa_gi_fetch(param_14);\n            float2 param_15 = _10097 + float2(1.5f, 10.5f);\n            float4 _10222 = fa_gi_fetch(param_15);\n            float2 param_16 = _10097 + float2(2.5f, 10.5f);\n            float4 _10227 = fa_gi_fetch(param_16);\n            float2 param_17 = _10097 + float2(3.5f, 10.5f);\n            float4 _10232 = fa_gi_fetch(param_17);\n            float2 param_18 = _10097 + float2(4.5f, 10.5f);\n            float4 _10237 = fa_gi_fetch(param_18);\n            float2 param_19 = _10097 + float2(5.5f, 10.5f);\n            float4 _10242 = fa_gi_fetch(param_19);\n            float2 param_20 = _10097 + float2(6.5f, 10.5f);\n            here += ((((((((((_10217.xyz * 0.2820948064327239990234375f) + (float3(_10217.w, _10222.xy) * _9767)) + (float3(_10222.zw, _10227.x) * _9771)) + (_10227.yzw * _9775)) + (_10232.xyz * _9782)) + (float3(_10232.w, _10237.xy) * _9789)) + (float3(_10237.zw, _10242.x) * _9798)) + (_10242.yzw * _9805)) + (fa_gi_fetch(param_20).xyz * _9818)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10333 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10333 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10333 / total));\n        weights += _10333;\n        if (_9883 || (_10333 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9958, 1.0f.xxx), 2.0f);\n        }\n        if (_9750 && (_10333 > strongest))\n        {\n            strongest = _10333;\n            spacing = _9697 * _9880;\n            info.x = float(_9876);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9693.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10407 = !moving;\n    bool _10414;\n    if (_10407)\n    {\n        _10414 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10414 = _10407;\n    }\n    if (_10414)\n    {\n        return;\n    }\n    float4 _10419 = slot;\n    float _10421 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10419;\n    spacing = _10421;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10430 = left * layer.w;\n    bool _10433 = !(left > 0.001000000047497451305389404296875f);\n    bool _10440;\n    if (!_10433)\n    {\n        _10440 = !(_10430 > 0.0f);\n    }\n    else\n    {\n        _10440 = _10433;\n    }\n    if (_10440)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10430);\n    left -= _10430;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10458 = int(_737_fa_pv.x + 0.5f);\n    int _10463 = int(_737_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10463) && (i < 8); i++)\n    {\n        int param = _10458;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10505 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10505;\n        if (!(_10505.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10463 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_737_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5561 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5561;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_737_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6213 = (1.0f - _737_fa_rpa_tile.w) - _737_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6218 = _737_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6213 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6218)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _737_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6213;\n            }\n        }\n        else\n        {\n            amb = _737_fa_ambient.xyz * _6213;\n        }\n    }\n    bool _6268 = _737_fa_rpa_tile.w > 0.0f;\n    if (_6268)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _737_fa_rpa_tile.xy;\n            float param_4 = _737_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _737_fa_rpa_tile.w);\n        }\n    }\n    bool _6299 = _737_fa_rpb_tile.w > 0.0f;\n    if (_6299)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _737_fa_rpb_tile.xy;\n            float param_7 = _737_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _737_fa_rpb_tile.w);\n        }\n    }\n    if ((_6218 || _6268) || _6299)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8936 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8941 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8946 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8951 = fa_light_texel(param_3);\n    bool _8954 = _8951.z < 0.5f;\n    bool _8962;\n    if (!_8954)\n    {\n        _8962 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8962 = _8954;\n    }\n    if (_8962)\n    {\n        return 0.0f.xxx;\n    }\n    float _8969 = max(_8936.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8972 = _8941.xyz;\n    float3 _8976 = _8936.xyz;\n    float3 _8980 = (fa_world_pos - _8976) / _8969.xxx;\n    float3 _8989 = min(_8980 + 0.5f.xxx, (_8972 - 0.5f.xxx) - _8980);\n    float _8998 = min(_8989.x, min(_8989.y, _8989.z));\n    if (!(_8998 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9013 = _8972 - 1.0f.xxx;\n    float3 _9014 = clamp(_8980, 0.0f.xxx, _9013);\n    float3 _9022 = min(floor(_9014), max(_8972 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9026 = _9014 - _9022;\n    float3 _9037 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8969));\n    int _9042 = int(_8946.y + 0.5f);\n    float _9047 = 0.3257350027561187744140625f * n.y;\n    float _9051 = 0.3257350027561187744140625f * n.z;\n    float _9055 = 0.3257350027561187744140625f * n.x;\n    float _9062 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9069 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9078 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9085 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9098 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9105 = 8 + int(_8951.w);\n    float _9132;\n    float _9145;\n    float _9159;\n    for (int k = 0; k < _9105; k++)\n    {\n        float _9118 = float(k & 1);\n        float _9122 = float((k >> 1) & 1);\n        float _9126 = float((k >> 2) & 1);\n        if (_9118 > 0.5f)\n        {\n            _9132 = _9026.x;\n        }\n        else\n        {\n            _9132 = 1.0f - _9026.x;\n        }\n        if (_9122 > 0.5f)\n        {\n            _9145 = _9026.y;\n        }\n        else\n        {\n            _9145 = 1.0f - _9026.y;\n        }\n        if (_9126 > 0.5f)\n        {\n            _9159 = _9026.z;\n        }\n        else\n        {\n            _9159 = 1.0f - _9026.z;\n        }\n        float _9169 = (_9132 * _9145) * _9159;\n        if (!(_9169 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9182 = min(_9022 + float3(_9118, _9122, _9126), _9013);\n        int _9202 = int(((_8946.x + _9182.x) + (_8941.x * (_9182.y + (_8941.y * _9182.z)))) + 0.5f);\n        float2 _9216 = float2(float(_9202 % _9042) * 10.0f, 1024.0f + (float(_9202 / _9042) * 11.0f));\n        float2 param_4 = _9216 + float2(9.5f, 10.5f);\n        float4 _9224 = fa_gi_fetch(param_4);\n        bool _9227 = _9224.y < 0.5f;\n        bool _9236;\n        if (!_9227)\n        {\n            _9236 = _9224.x > _8951.y;\n        }\n        else\n        {\n            _9236 = _9227;\n        }\n        if (_9236)\n        {\n            continue;\n        }\n        float3 _9248 = _9037 - (_8976 + (_9182 * _8969));\n        float _9251 = length(_9248);\n        float3 _9257 = _9248 / max(_9251, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9267 = max(9.9999997473787516355514526367188e-05f, (dot(-_9257, n) + 1.0f) * 0.5f);\n        float w = _9169 * (_9267 * _9267);\n        float3 param_5 = _9257;\n        float2 param_6 = (_9216 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9286 = fa_gi_fetch(param_6);\n        float _9293 = _9251 / max(_8946.z, 9.9999997473787516355514526367188e-05f);\n        float _9296 = _9286.x;\n        if (_9293 > _9296)\n        {\n            float _9309 = max(_9286.y - (_9296 * _9296), 0.0f);\n            float _9314 = _9293 - _9296;\n            float _9323 = _9309 / max(_9309 + (_9314 * _9314), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9323 * _9323) * _9323);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9216 + float2(0.5f, 10.5f);\n        float2 param_8 = _9216 + float2(1.5f, 10.5f);\n        float2 param_9 = _9216 + float2(2.5f, 10.5f);\n        float2 param_10 = _9216 + float2(3.5f, 10.5f);\n        float2 param_11 = _9216 + float2(4.5f, 10.5f);\n        float2 param_12 = _9216 + float2(5.5f, 10.5f);\n        float2 param_13 = _9216 + float2(6.5f, 10.5f);\n        float2 param_14 = _9216 + float2(7.5f, 10.5f);\n        float2 param_15 = _9216 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9047)) + (fa_gi_fetch(param_9).xyz * _9051)) + (fa_gi_fetch(param_10).xyz * _9055)) + (fa_gi_fetch(param_11).xyz * _9062)) + (fa_gi_fetch(param_12).xyz * _9069)) + (fa_gi_fetch(param_13).xyz * _9078)) + (fa_gi_fetch(param_14).xyz * _9085)) + (fa_gi_fetch(param_15).xyz * _9098)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8998 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9448;\n    if (_737_fa_gi.z > 0.5f)\n    {\n        _9448 = _8951.x;\n    }\n    else\n    {\n        _9448 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8946.w * _9448);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9468 = _737_fa_stereo_px.x > 0.0f;\n    bool _9476;\n    if (_9468)\n    {\n        _9476 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n    }\n    else\n    {\n        _9476 = _9468;\n    }\n    float4 _9477;\n    if (_9476)\n    {\n        _9477 = _737_fa_camera_pos_r;\n    }\n    else\n    {\n        _9477 = _737_fa_camera_pos;\n    }\n    float3 _9489 = normalize(_9477.xyz - fa_world_pos);\n    int _9494 = int(_737_fa_gi.x + 0.5f);\n    int _9499 = int(_737_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9499) && (k < 8); k++)\n    {\n        int param = _9494 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9489;\n        float3 _9524 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9529 = param_3 * left;\n        acc += (_9524 * _9529);\n        left -= _9529;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10805 = 1.0f - fa_pv_cover;\n    float left = _10805;\n    if ((_737_fa_gi.y > 0.5f) && (_10805 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10820 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10820;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_737_fa_gi_px.x > 0.5f)\n    {\n        float4 _10861 = float4(fa_world_pos, 1.0f);\n        float2 _10880 = float2(dot(_737_fa_ct_vpx, _10861), dot(_737_fa_ct_vpy, _10861)) / max(dot(_737_fa_ct_vpw, _10861), 9.9999997473787516355514526367188e-05f).xx;\n        float _10889;\n        if (_737_fa_ct_a.y > 0.5f)\n        {\n            _10889 = (_10880.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10889 = 0.5f - (_10880.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10880.x * 0.5f) + 0.5f, _10889) * _737_fa_ct_a.zw), int2(0, 0), int2(_737_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_737_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _737_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_737_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6401 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6409 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6412 = int(_6401);\n    int _6415 = int(_6409);\n    float _6425 = _6409 - float(_6415);\n    int _6480 = (_6412 * 9) + _6415;\n    int _6500 = ((_6412 + 1) * 9) + _6415;\n    return lerp(lerp(_6476[_6480], _6476[_6480 + 1], _6425), lerp(_6476[_6500], _6476[_6500 + 1], _6425), _6401 - float(_6412));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11793 = false;\n    float _11794 = 1.0f;\n    float _11795 = 1.0f;\n    float _11796 = 1.0f;\n    float _11797 = 0.0f;\n    float _11798 = 0.0f;\n    float _11799 = 0.0f;\n    float _11800 = 0.0f;\n    float _11802 = 1.0f;\n    bool _11803 = false;\n    float3 _11804 = 0.0f.xxx;\n    float _11805 = 1.0f;\n    float _11806 = 1.0f;\n    float _11807 = 1.0f;\n    float _11808 = 0.0f;\n    float _11809 = 0.0f;\n    float3 _11810 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11811 = float3(0.0f, 0.0f, 1.0f);\n    float _11812 = 1.0f;\n    float _11813 = 1.0f;\n    bool _11814 = false;\n    float _11815 = 0.0f;\n    float3 _11816 = float3(1.0f, 0.0f, 0.0f);\n    float _11817 = 0.0f;\n    float _11818 = 0.0f;\n    float3 _11819 = 1.0f.xxx;\n    float _11820 = 0.0f;\n    float _6559 = clamp(s.specular, 0.0f, 1.0f);\n    float _6563 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6568 = (_6559 != 1.0f) || (_6563 != 1.5f);\n    bool _6576;\n    if (!_6568)\n    {\n        _6576 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6576 = _6568;\n    }\n    if (_6576)\n    {\n        float _6584 = (_6563 - 1.0f) / (_6563 + 1.0f);\n        f0 = lerp(min((_6584 * _6584).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6559, s.albedo, metallic.xxx);\n        _11794 = lerp(_6559, 1.0f, metallic);\n        _11793 = true;\n    }\n    float _6611 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6611 > 0.0f)\n    {\n        float _6619 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11797 = _6611;\n        _11798 = _6619;\n        float _6626 = _6619 * _6619;\n        _11799 = _6626;\n        _11800 = _6626 * _6626;\n        float _6638 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11802 = _6638;\n        _11795 = 1.0f - (_6611 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6638, 0.0f, 1.0f), 5.0f))));\n        _11793 = true;\n    }\n    float3 _6657 = max(s.sheen_color, 0.0f.xxx);\n    float _6666 = max(_6657.x, max(_6657.y, _6657.z));\n    if (_6666 > 0.0f)\n    {\n        float _6674 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11803 = true;\n        _11804 = _6657;\n        _11805 = _6674;\n        _11806 = _6674 * _6674;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6674;\n        float _6691 = fa_sheen_albedo(param, param_1);\n        _11808 = _6691;\n        _11807 = 1.0f - min(_6666 * _6691, 1.0f);\n        _11793 = true;\n    }\n    _11796 = _11795 * _11807;\n    float _6710 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6710 != 0.0f)\n    {\n        float3 _6725 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6725;\n        if (dot(_6725, _6725) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6737 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6737.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6737.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6737.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6741 = t;\n        float3 _6742 = normalize(_6741);\n        t = _6742;\n        float3 _6767 = normalize((_6742 * cos(s.anisotropy_rotation)) + ((cross(n, _6742) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11810 = _6767;\n        _11811 = cross(n, _6767);\n        float _6777 = roughness * roughness;\n        float _6783 = lerp(_6777, 1.0f, _6710 * _6710);\n        bool _6785 = _6710 > 0.0f;\n        _11812 = _6785 ? _6783 : _6777;\n        _11813 = _6785 ? _6777 : _6783;\n        _11809 = _6710;\n        _11793 = true;\n    }\n    float _6802 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6802 > 0.0f)\n    {\n        float3 _6817 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6817;\n        if (dot(_6817, _6817) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6828 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6828.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6828.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6828.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6832 = t_1;\n        float3 _6833 = normalize(_6832);\n        t_1 = _6833;\n        float3 _6842 = cross(n, _6833) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11816 = normalize((t_1 * s.hair_flow.x) + (_6842 * s.hair_flow.y));\n        }\n        else\n        {\n            _11816 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6842 * sin(s.anisotropy_rotation)));\n        }\n        _11814 = true;\n        _11815 = _6802;\n        _11817 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11818 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11819 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11820 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6802;\n        _11793 = true;\n    }\n    FaLayers _11849 = { _11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, i.world_normal, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820 };\n    return _11849;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6365 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6368 = _6365.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6368 * _6368, exp2((-9.27999973297119140625f) * ndv)) * _6368) + _6365.y)) + _6365.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5800 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5807 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5814 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5820 = dot(bx.xyz, d);\n    float _5824 = dot(by.xyz, d);\n    float _5828 = dot(bz.xyz, d);\n    float _5834;\n    if (_5820 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5834 = (1.0f - _5800) / _5820;\n    }\n    else\n    {\n        float _5848;\n        if (_5820 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5848 = ((-1.0f) - _5800) / _5820;\n        }\n        else\n        {\n            _5848 = 1000000015047466219876688855040.0f;\n        }\n        _5834 = _5848;\n    }\n    float tx = _5834;\n    float _5865;\n    if (_5824 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5865 = (1.0f - _5807) / _5824;\n    }\n    else\n    {\n        float _5878;\n        if (_5824 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5878 = ((-1.0f) - _5807) / _5824;\n        }\n        else\n        {\n            _5878 = 1000000015047466219876688855040.0f;\n        }\n        _5865 = _5878;\n    }\n    float ty = _5865;\n    float _5894;\n    if (_5828 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5894 = (1.0f - _5814) / _5828;\n    }\n    else\n    {\n        float _5907;\n        if (_5828 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5907 = ((-1.0f) - _5814) / _5828;\n        }\n        else\n        {\n            _5907 = 1000000015047466219876688855040.0f;\n        }\n        _5894 = _5907;\n    }\n    float _5919 = tx;\n    float _5922 = (_5919 > 0.0f) ? _5919 : 1000000015047466219876688855040.0f;\n    tx = _5922;\n    float _5923 = ty;\n    float _5926 = (_5923 > 0.0f) ? _5923 : 1000000015047466219876688855040.0f;\n    ty = _5926;\n    float _5936 = min(_5922, min(_5926, (_5894 > 0.0f) ? _5894 : 1000000015047466219876688855040.0f));\n    if (_5936 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5952 = (fa_world_pos + (d * _5936)) - posw.xyz;\n    float3 _5957;\n    if (dot(_5952, _5952) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5957 = normalize(_5952);\n    }\n    else\n    {\n        _5957 = d;\n    }\n    return _5957;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5633;\n    if (lv == 0)\n    {\n        _5633 = 0.0f;\n    }\n    else\n    {\n        _5633 = res + 2.0f;\n    }\n    float _5643;\n    if (lv == 0)\n    {\n        _5643 = 0.0f;\n    }\n    else\n    {\n        _5643 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5633, _5643)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5689;\n    if (res > 64.5f)\n    {\n        _5689 = 5.0f;\n    }\n    else\n    {\n        _5689 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5704 = clamp(rough, 0.0f, 1.0f) * (_5689 - 1.0f);\n    int _5711 = int(min(floor(_5704), _5689 - 2.0f));\n    float _5716 = _5704 - float(_5711);\n    float3 param = d;\n    float2 _5720 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5711;\n    float2 param_4 = _5720;\n    float3 _5730 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5716 < 0.00200000009499490261077880859375f)\n    {\n        return _5730;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5711 + 1;\n    float2 param_8 = _5720;\n    return lerp(_5730, fa_probe_level(param_5, param_6, param_7, param_8), _5716.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5983 = (1.0f - _737_fa_rpa_tile.w) - _737_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5987 = _5983 > 0.0005000000237487256526947021484375f;\n    bool _5993;\n    if (_5987)\n    {\n        _5993 = _737_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5993 = _5987;\n    }\n    if (_5993)\n    {\n        float _5999 = rough * rough;\n        float _6028 = 0.60000002384185791015625f * _5999;\n        outc = lerp(lerp(_737_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_737_fa_env_horizon.xyz, _737_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5999)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6028, 0.0500000007450580596923828125f + _6028, d.y).xxx), ((_737_fa_env_sky.xyz + _737_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5999 * 0.60000002384185791015625f).xxx) * _5983;\n    }\n    float4 _6092;\n    float4 _6113;\n    float4 _6127;\n    float4 _6141;\n    float4 _6155;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _737_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5983;\n        bool _6082;\n        if (_5987)\n        {\n            _6082 = _737_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6082 = _5987;\n        }\n        bool run = _6082;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6092 = _737_fa_rpa_tile;\n            }\n            else\n            {\n                _6092 = _737_fa_rpb_tile;\n            }\n            origin = _6092.xy;\n            res = _6092.z;\n            wgt = _6092.w;\n            run = _6092.w > 0.0f;\n            if (t == 1)\n            {\n                _6113 = _737_fa_rpa_pos;\n            }\n            else\n            {\n                _6113 = _737_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6127 = _737_fa_rpa_bx;\n            }\n            else\n            {\n                _6127 = _737_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6141 = _737_fa_rpa_by;\n            }\n            else\n            {\n                _6141 = _737_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6155 = _737_fa_rpa_bz;\n            }\n            else\n            {\n                _6155 = _737_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6113;\n                float4 param_2 = _6127;\n                float4 param_3 = _6141;\n                float4 param_4 = _6155;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6921 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6921, _6921) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6921), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6949;\n            if (L.aniso >= 0.0f)\n            {\n                _6949 = L.b;\n            }\n            else\n            {\n                _6949 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6949, v), _6949), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6980 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6980.x) + (L.f90.xxx * _6980.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7050 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7050.x) + _7050.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7101 = clamp(s.metallic, 0.0f, 1.0f);\n    float _7105 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7116 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7116;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7101;\n    float param_5 = _7105;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _7101.xxx);\n    FaLayers _7133 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7133;\n    float3 param_8 = _7116;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7105;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_737_fa_cl_info.x) + int(_737_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_737_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7427;\n    if (fa_lm.z > 0.5f)\n    {\n        _7427 = 0.0f;\n    }\n    else\n    {\n        _7427 = (1.0f - clamp(_737_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7443 = _737_fa_gi_px.y > 0.5f;\n    if ((_7427 >= 1.0f) && (!_7443))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7458 = fa_light_texel(param_1);\n    bool _7473;\n    if (_7443)\n    {\n        _7473 = (int(_7458.y + 0.5f) & (int(_737_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7473 = _7443;\n    }\n    if (_7473)\n    {\n        return 0.0f;\n    }\n    bool _7478 = _7427 < 1.0f;\n    bool _7484;\n    if (_7478)\n    {\n        _7484 = _7458.w > 0.5f;\n    }\n    else\n    {\n        _7484 = _7478;\n    }\n    return _7484 ? _7427 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _904 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _917 = (c - (ru * hx)) - p;\n        float3 _923 = ru * (2.0f * hx);\n        float _929 = max(dot(_923, _923), 9.9999999392252902907785028219223e-09f);\n        float _933 = dot(_917, _923);\n        float t = clamp((-_933) / _929, 0.0f, 1.0f);\n        if (_904)\n        {\n            float _948 = dot(r, _923);\n            float _954 = _929 - (_948 * _948);\n            if (abs(_954) > (9.9999997473787516355514526367188e-06f * _929))\n            {\n                t = clamp(((dot(r, _917) * _948) - _933) / _954, 0.0f, 1.0f);\n            }\n        }\n        return (p + _917) + (_923 * t);\n    }\n    float3 q = p;\n    float _986 = dot(r, axis);\n    bool _994;\n    if (_904)\n    {\n        _994 = abs(_986) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _994 = _904;\n    }\n    if (_994)\n    {\n        float _1004 = dot(c - p, axis) / _986;\n        if (_1004 > 0.0f)\n        {\n            q = p + (r * _1004);\n        }\n    }\n    float3 _1017 = q - c;\n    float2 xy = float2(dot(_1017, ru), dot(_1017, uu));\n    if (shape > 0.5f)\n    {\n        float _1032 = length(xy);\n        if (_1032 > hx)\n        {\n            xy *= (hx / _1032);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _785_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _785_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _823 = dot(d, right);\n    float _827 = dot(d, up);\n    float _838;\n    if (((_823 * _823) + (_827 * _827)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _838 = atan2(_827, _823) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _838 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_838 - floor(_838)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _612 = abs(d);\n    float _614 = _612.x;\n    float _616 = _612.y;\n    bool _617 = _614 >= _616;\n    bool _625;\n    if (_617)\n    {\n        _625 = _614 >= _612.z;\n    }\n    else\n    {\n        _625 = _617;\n    }\n    int _626;\n    if (_625)\n    {\n        _626 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _639;\n        if (_616 >= _612.z)\n        {\n            _639 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _639 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _626 = _639;\n    }\n    return _626;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1070 = fa_light_base(param);\n    bool _1074 = _737_fa_ambient.w > 4.5f;\n    int param_1 = _1070;\n    float4 _1078 = fa_light_texel(param_1);\n    int param_2 = _1070 + 1;\n    float4 _1083 = fa_light_texel(param_2);\n    float _1086 = _1083.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1096 = _1074 && (_1086 > 2.5f);\n    fa_light_is_area = _1096;\n    bool _1098 = _1086 < 0.5f;\n    float3 l;\n    if (_1098)\n    {\n        l = normalize(_1078.xyz);\n        if (_1074)\n        {\n            int param_3 = _1070 + 6;\n            float4 _1112 = fa_light_texel(param_3);\n            if (_1112.z > 0.5f)\n            {\n                int param_4 = _1070 + 4;\n                float4 _1122 = fa_light_texel(param_4);\n                int param_5 = _1070 + 5;\n                float4 _1127 = fa_light_texel(param_5);\n                float2 param_6 = _1112.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1157 = _1078.xyz;\n        float3 _1159 = _1157 - world_pos;\n        float3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1070 + 7;\n            reach = max(_1162 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1070 + 4;\n            float4 _1186 = fa_light_texel(param_9);\n            int param_10 = _1070 + 5;\n            float4 _1191 = fa_light_texel(param_10);\n            int param_11 = _1070 + 6;\n            float4 _1196 = fa_light_texel(param_11);\n            float _1197 = _1196.w;\n            int param_12 = _1070 + 2;\n            float3 _1204 = normalize(fa_light_texel(param_12).xyz);\n            bool _1206 = _1197 > 1.5f;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0f;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            float3 r = 0.0f.xxx;\n            bool _1220 = _737_fa_stereo_px.x > 0.0f;\n            bool _1231;\n            if (_1220)\n            {\n                _1231 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n            }\n            else\n            {\n                _1231 = _1220;\n            }\n            float4 _1232;\n            if (_1231)\n            {\n                _1232 = _737_fa_camera_pos_r;\n            }\n            else\n            {\n                _1232 = _737_fa_camera_pos;\n            }\n            float3 _1245 = _1232.xyz - world_pos;\n            bool _1249 = dot(n, n) > 0.5f;\n            bool _1257;\n            if (_1249)\n            {\n                _1257 = dot(_1245, _1245) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1257 = _1249;\n            }\n            if (_1257)\n            {\n                r = reflect(-normalize(_1245), normalize(n));\n            }\n            float3 param_13 = _1157;\n            float3 param_14 = _1204;\n            float3 param_15 = _1186.xyz;\n            float3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1293 = length(to_light);\n        dist = _1293;\n        l = to_light / max(_1293, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1307 = reach / max(_1078.w, 0.001000000047497451305389404296875f);\n        float _1313 = clamp(1.0f - (_1307 * _1307), 0.0f, 1.0f);\n        float _1315;\n        if (front)\n        {\n            _1315 = _1313 * _1313;\n        }\n        else\n        {\n            _1315 = 0.0f;\n        }\n        atten = _1315;\n        bool _1326 = _1086 < 2.5f;\n        if ((_1086 > 1.5f) && _1326)\n        {\n            int param_22 = _1070 + 2;\n            float4 _1334 = fa_light_texel(param_22);\n            float _1344 = _1334.w;\n            int param_23 = _1070 + 3;\n            float4 _1349 = fa_light_texel(param_23);\n            float _1350 = _1349.x;\n            float cos_inner = _1350;\n            if (_1350 > 1.5f)\n            {\n                cos_inner = lerp(_1344, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1344, cos_inner, dot(-l, normalize(_1334.xyz)));\n        }\n        if (_1074 && (_1086 < 1.5f))\n        {\n            int param_24 = _1070 + 6;\n            float4 _1374 = fa_light_texel(param_24);\n            if (_1374.z > 0.5f)\n            {\n                float3 _1382 = -to_light;\n                int param_25 = _1070 + 4;\n                int param_26 = _1070 + 5;\n                float3 _1396 = fa_light_texel(param_25).xyz;\n                float3 _1400 = fa_light_texel(param_26).xyz;\n                float3 _1409 = float3(dot(_1382, _1396), dot(_1382, _1400), dot(_1382, cross(_1396, _1400)));\n                float3 param_27 = _1409;\n                int _1413 = fa_cube_face(param_27);\n                int param_28 = _1413;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1440 = float2(dot(_1409, cross(param_29, param_30)), dot(_1409, param_30)) / max(dot(_1409, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1444 = _1413 / 3;\n                float2 param_31 = _1374.xy + (float2(float(_1413 - (_1444 * 3)), float(_1444)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1440.x), 0.5f - (0.5f * _1440.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1070 + 7;\n            float4 _1474 = fa_light_texel(param_33);\n            if (_1474.z > 0.5f)\n            {\n                int param_34 = _1070 + 2;\n                int param_35 = _1070 + 4;\n                int param_36 = _1070 + 5;\n                float2 param_37 = _1474.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1074 && _1326)\n            {\n                int param_42 = _1070 + 6;\n                float4 _1521 = fa_light_texel(param_42);\n                int param_43 = _1070 + 7;\n                float4 _1526 = fa_light_texel(param_43);\n                bool _1529 = _1521.z > 0.5f;\n                bool _1536;\n                if (!_1529)\n                {\n                    _1536 = _1526.z > 0.5f;\n                }\n                else\n                {\n                    _1536 = _1529;\n                }\n                if (_1536)\n                {\n                    int param_44 = _1070 + 2;\n                    float4 _1543 = fa_light_texel(param_44);\n                    float3 _1547 = normalize(_1543.xyz);\n                    int param_45 = _1070 + 4;\n                    float4 _1552 = fa_light_texel(param_45);\n                    int param_46 = _1070 + 5;\n                    float4 _1557 = fa_light_texel(param_46);\n                    if (_1529)\n                    {\n                        float3 _1565 = -to_light;\n                        float _1572 = _1543.w;\n                        float _1588 = 0.5f / max(dot(_1565, _1547) * (sqrt(max(1.0f - (_1572 * _1572), 0.0f)) / max(_1572, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1521.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1565, _1552.xyz) * _1588), 0.5f - (dot(_1565, _1557.xyz) * _1588));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1526.z > 0.5f)\n                    {\n                        float2 param_49 = _1526.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1547;\n                        float3 param_52 = _1552.xyz;\n                        float3 param_53 = _1557.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11781 = _1083.xyz * atten;\n    if (_1074)\n    {\n        _11781 *= fa_light_tint;\n    }\n    int _1656;\n    if (_1098)\n    {\n        _1656 = 0;\n    }\n    else\n    {\n        _1656 = ((_1086 > 1.5f) && (_1086 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11792 = { l, _11781, atten, 1.0f, dist, _1656 };\n    return _11792;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5051 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5058 = fa_screen_tex.Load(int3(_5051, 0));\n    bool _5061 = _5058.w > 0.5f;\n    bool _5071;\n    if (_5061)\n    {\n        _5071 = abs(d - _5058.x) <= tol;\n    }\n    else\n    {\n        _5071 = _5061;\n    }\n    if (_5071)\n    {\n        best = min(best, mod(floor(_5058.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5051;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3247 = int(face.y + 0.5f);\n    int _3258 = 32 >> _3247;\n    int _3261 = 32 >> ((want < _3247) ? _3247 : want);\n    int n = _3261;\n    float2 _3273 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3285 = int2(clamp(floor(_3273 * float(_3261)), 0.0f.xx, float(_3261 - 1).xx));\n    int2 page = _3285;\n    int _3303 = (((((_3258 * _3258) - (_3261 * _3261)) * 4) / 3) + (_3285.y * _3261)) + _3285.x;\n    int param = int(face.x + 0.5f) + (_3303 >> 2);\n    float4 _3313 = fa_light_texel(param);\n    int _3316 = _3303 & 3;\n    float _3320;\n    if (_3316 == 0)\n    {\n        _3320 = _3313.x;\n    }\n    else\n    {\n        float _3328;\n        if (_3316 == 1)\n        {\n            _3328 = _3313.y;\n        }\n        else\n        {\n            float _3336;\n            if (_3316 == 2)\n            {\n                _3336 = _3313.z;\n            }\n            else\n            {\n                _3336 = _3313.w;\n            }\n            _3328 = _3336;\n        }\n        _3320 = _3328;\n    }\n    if (_3320 < 0.5f)\n    {\n        return -1;\n    }\n    int _3355 = int(_3320 + 0.5f);\n    int _3359 = (_3355 >> 14) & 15;\n    int _3361 = 32 >> _3359;\n    n = _3361;\n    float _3364 = float(_3361);\n    page = int2(clamp(floor(_3273 * _3364), 0.0f.xx, float(_3361 - 1).xx));\n    int _3376 = (_3355 & 16383) - 1;\n    int _3381 = int(_2412_fa_vsm_az.w + 0.5f);\n    float _3392 = ((2.0f * face.z) * q.z) / (_3364 * 128.0f);\n    float _3397;\n    if (biases.y > 0.0f)\n    {\n        _3397 = biases.y;\n    }\n    else\n    {\n        _3397 = 1.5f * _3392;\n    }\n    float3 _3411 = q + (dq * _3397);\n    float _3419 = _3411.z;\n    int _3439 = _3376 / _3381;\n    float2 _3449 = float2(float(_3376 - (_3439 * _3381)), float(_3439)) * 136.0f;\n    uv = ((_3449 + 4.0f.xx) + clamp(((((_3411.xy / ((2.0f * face.z) * max(_3419, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2412_fa_vsm_atlas.xy;\n    rect = float4((_3449 + 0.5f.xx) / _2412_fa_vsm_atlas.xy, (_3449 + 135.5f.xx) / _2412_fa_vsm_atlas.xy);\n    float _3479;\n    if (biases.x > 0.0f)\n    {\n        _3479 = biases.x;\n    }\n    else\n    {\n        _3479 = 1.5f * _3392;\n    }\n    z = float4(_3419 - (_3479 * (1.0f + (0.5f * biases.z))), _3392, (_3392 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3355 >> 18);\n    return _3359;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1);\n    float _2463;\n    if (conv.x < 0.5f)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2361;\n    if (gl_FragCoord.x >= _737_fa_stereo_px.x)\n    {\n        _2361 = _737_fa_stereo_px.x;\n    }\n    else\n    {\n        _2361 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2361, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2509 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2515 = float2(cos(_2509), sin(_2509));\n    float2 dir = _2515;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0f)\n        {\n            _2524 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2547 = clamp((_2524 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2565 = sqrt((float(i) + 0.5f) * 0.0625f) * _2547;\n            float2 param_3 = uv + (dir * (_2412_fa_shadow_bias.zw * _2565));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2579 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2579 < (zr - (_2565 * plane)))\n            {\n                sum += _2579;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2607 = sum / cnt;\n        float _2617;\n        if (k < 0.0f)\n        {\n            _2617 = (-k) / max(_2607, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2617 = k;\n        }\n        fa_shadow_want = ((max(zr - _2607, 0.0f) * unit) * _2617) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2515;\n    }\n    float lit = 0.0f;\n    int _2651 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2651; i_1++)\n    {\n        float _2670 = sqrt((float(i_1) + 0.5f) / float(_2651)) * radius;\n        float2 param_7 = uv + (dir * (_2412_fa_shadow_bias.zw * _2670));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2670 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2651);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3513 = _737_fa_pbr.z < 0.5f;\n    bool _3520;\n    if (!_3513)\n    {\n        _3520 = _2412_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3520 = _3513;\n    }\n    if (_3520)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3533 = fa_light_texel(param);\n    float _3534 = _3533.x;\n    if (_3534 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3543 = int(_3534 + 0.5f);\n    int param_1 = _3543;\n    float4 _3547 = fa_light_texel(param_1);\n    int param_2 = _3543 + 1;\n    float4 _3552 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3555 = _3547.y;\n    if (_3555 > 0.0f)\n    {\n        float _3572 = 1.0f - smoothstep(0.75f * _3555, _3555, length(world - _2412_fa_shadow_eye.xyz));\n        fade = _3572;\n        if (_3572 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3580 = _3547.x;\n    bool _3581 = _3580 > 2.5f;\n    int face = 0;\n    bool _3585 = _3580 > 3.5f;\n    bool _3597;\n    if (!_3585)\n    {\n        bool _3590 = !_3581;\n        bool _3596;\n        if (_3590)\n        {\n            _3596 = _3580 > 1.5f;\n        }\n        else\n        {\n            _3596 = _3590;\n        }\n        _3597 = _3596;\n    }\n    else\n    {\n        _3597 = _3585;\n    }\n    if (_3597)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3611 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3617 = sqrt(1.0f - (_3611 * _3611));\n    int _3622 = int(_3547.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3581)\n    {\n        int param_4 = _3543 + 2;\n        float4 _3641 = fa_light_texel(param_4);\n        int param_5 = (_3543 + 3) + face;\n        float4 _3648 = fa_light_texel(param_5);\n        if (_3648.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3659 = world - lpos;\n        float3 axis;\n        if (_3585)\n        {\n            int param_6 = face;\n            float3 param_7 = _3659;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3617;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3543 + 4;\n            float3 _3689 = fa_light_texel(param_12).xyz;\n            int param_13 = _3543 + 5;\n            float3 _3695 = fa_light_texel(param_13).xyz;\n            int param_14 = _3543 + 6;\n            float3 _3701 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3659, _3689), dot(_3659, _3695), dot(_3659, _3701));\n            float3 _3721 = float3(dot(n, _3689), dot(n, _3695), dot(n, _3701));\n            axis = _3721;\n            dq = _3721 * _3617;\n        }\n        planes = _3641.xy;\n        bool _3731 = q.z < _3641.x;\n        bool _3740;\n        if (!_3731)\n        {\n            _3740 = q.z > planes.y;\n        }\n        else\n        {\n            _3740 = _3731;\n        }\n        bool _3753;\n        if (!_3740)\n        {\n            _3753 = abs(q.x) > (_3641.w * q.z);\n        }\n        else\n        {\n            _3753 = _3740;\n        }\n        bool _3766;\n        if (!_3753)\n        {\n            _3766 = abs(q.y) > (_3641.w * q.z);\n        }\n        else\n        {\n            _3766 = _3753;\n        }\n        if (_3766)\n        {\n            return 1.0f;\n        }\n        float _3773 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3552.xy, min(sqrt(1.0f - (_3773 * _3773)) / max(abs(dot(n, _3659)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3648.xy, _3641.w, 0.0f);\n        int _3846 = clamp(int(floor(log2(max(max((_2412_fa_vsm_sel.x * dot(world - _2412_fa_shadow_eye.xyz, _2412_fa_shadow_fwd.xyz)) + _2412_fa_vsm_sel.y, 0.0f) / max(_3641.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3552.z)), int(_3648.z + 0.5f), 5);\n        own = _3846;\n        bool _3851 = (_3622 == 2) && (_3846 < 5);\n        wide = _3851;\n        tries = _3851 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3860 = (_3543 + 2) + (face * 6);\n        int param_15 = _3860;\n        int param_16 = _3860 + 1;\n        int param_17 = _3860 + 3;\n        float4 _3874 = fa_light_texel(param_17);\n        int param_18 = _3860 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3860 + 5;\n        float4 _3883 = fa_light_texel(param_19);\n        float _3895 = _3883.x * max(dot(_3874, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3912 = clamp(dot(n, _3874.xyz), -1.0f, 1.0f);\n        float _3931 = min(sqrt(1.0f - (_3912 * _3912)) / max(abs(dot(n, world - lpos)) / max(dot(_3874, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3934 = _3552.y;\n        float _3936;\n        if (_3934 > 0.0f)\n        {\n            _3936 = _3934;\n        }\n        else\n        {\n            _3936 = 1.5f * _3895;\n        }\n        float4 _3956 = float4(world + (n * (_3936 * _3617)), 1.0f);\n        float _3960 = dot(_3874, _3956);\n        if (_3960 < _3883.y)\n        {\n            return 1.0f;\n        }\n        float2 _3977 = float2(dot(fa_light_texel(param_15), _3956), dot(fa_light_texel(param_16), _3956)) / _3960.xx;\n        uv = _3977;\n        bool _3982 = _3977.x < rect.x;\n        bool _3991;\n        if (!_3982)\n        {\n            _3991 = uv.x > rect.z;\n        }\n        else\n        {\n            _3991 = _3982;\n        }\n        bool _4000;\n        if (!_3991)\n        {\n            _4000 = uv.y < rect.y;\n        }\n        else\n        {\n            _4000 = _3991;\n        }\n        bool _4009;\n        if (!_4000)\n        {\n            _4009 = uv.y > rect.w;\n        }\n        else\n        {\n            _4009 = _4000;\n        }\n        if (_4009)\n        {\n            return 1.0f;\n        }\n        float _4015 = _3552.x;\n        float _4017;\n        if (_4015 > 0.0f)\n        {\n            _4017 = _4015;\n        }\n        else\n        {\n            _4017 = 1.5f * _3895;\n        }\n        z = float4(_3960 - (_4017 * (1.0f + (0.5f * _3931))), _3895, (_3895 * min(_3931, 3.0f)) * 0.5f, 0.0f);\n        planes = _3883.yz;\n    }\n    float s = -1.0f;\n    int _4057;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4089;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3581)\n        {\n            if (wide)\n            {\n                _4057 = min((own + 2), 5);\n            }\n            else\n            {\n                _4057 = own;\n            }\n            int param_20 = _4057;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4078 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4078;\n            if (_4078 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4089 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4089 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3622;\n        float param_37 = _3547.w;\n        float param_38 = _4089;\n        float _4132 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4132 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4132;\n        if (_3581)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4152;\n    if (s < 0.0f)\n    {\n        _4152 = 1.0f;\n    }\n    else\n    {\n        _4152 = lerp(1.0f, s, fade);\n    }\n    return _4152;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5091 = _737_fa_ct_b.w > 0.5f;\n    bool _5097;\n    if (_5091)\n    {\n        _5097 = _737_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5097 = _5091;\n    }\n    bool _5103;\n    if (_5097)\n    {\n        _5103 = _2412_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5103 = _5097;\n    }\n    if (_5103)\n    {\n        int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5115 = fa_light_texel(param);\n        float _5116 = _5115.z;\n        if (_5116 > 0.5f)\n        {\n            traced = true;\n            float _5129 = dot(_737_fa_ct_fwd.xyz, world) + _737_fa_ct_fwd.w;\n            float _5134 = fa_rt_slope;\n            float _5135 = ((0.00200000009499490261077880859375f * _5129) + 0.00999999977648258209228515625f) + _5134;\n            float4 _5141 = float4(world, 1.0f);\n            float _5146 = dot(_737_fa_ct_vpw, _5141);\n            if (_5146 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5163 = float2(dot(_737_fa_ct_vpx, _5141), dot(_737_fa_ct_vpy, _5141)) / _5146.xx;\n                float _5168 = (_5163.x * 0.5f) + 0.5f;\n                float _5172;\n                if (_737_fa_ct_a.y > 0.5f)\n                {\n                    _5172 = (_5163.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5172 = 0.5f - (_5163.y * 0.5f);\n                }\n                bool _5188 = _5168 >= 0.0f;\n                bool _5194;\n                if (_5188)\n                {\n                    _5194 = _5168 < 1.0f;\n                }\n                else\n                {\n                    _5194 = _5188;\n                }\n                bool _5200;\n                if (_5194)\n                {\n                    _5200 = _5172 >= 0.0f;\n                }\n                else\n                {\n                    _5200 = _5194;\n                }\n                bool _5206;\n                if (_5200)\n                {\n                    _5206 = _5172 < 1.0f;\n                }\n                else\n                {\n                    _5206 = _5200;\n                }\n                if (_5206)\n                {\n                    int2 _5213 = int2(_737_fa_ct_a.zw);\n                    int2 _5224 = clamp(int2(float2(_5168, _5172) * _737_fa_ct_a.zw), int2(0, 0), _5213 - int2(1, 1));\n                    bool _5227 = _5116 < 1.5f;\n                    float _5228;\n                    if (_5227)\n                    {\n                        _5228 = 1.0f;\n                    }\n                    else\n                    {\n                        _5228 = (_5116 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5242 = fa_screen_tex.Load(int3(_5224, 0));\n                    bool _5245 = _5242.w > 0.5f;\n                    bool _5255;\n                    if (_5245)\n                    {\n                        _5255 = abs(_5129 - _5242.x) <= _5135;\n                    }\n                    else\n                    {\n                        _5255 = _5245;\n                    }\n                    if (_5255)\n                    {\n                        best = mod(floor(_5242.z / _5228), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5224;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5224 + int2(-1, -1);\n                        int2 param_2 = _5213;\n                        float param_3 = _5129;\n                        float param_4 = _5135;\n                        float param_5 = _5228;\n                        float param_6 = best;\n                        float _5280 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5280;\n                        int2 param_7 = _5224 + int2(0, -1);\n                        int2 param_8 = _5213;\n                        float param_9 = _5129;\n                        float param_10 = _5135;\n                        float param_11 = _5228;\n                        float param_12 = _5280;\n                        float _5295 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5295;\n                        int2 param_13 = _5224 + int2(1, -1);\n                        int2 param_14 = _5213;\n                        float param_15 = _5129;\n                        float param_16 = _5135;\n                        float param_17 = _5228;\n                        float param_18 = _5295;\n                        float _5310 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5310;\n                        int2 param_19 = _5224 + int2(-1, 0);\n                        int2 param_20 = _5213;\n                        float param_21 = _5129;\n                        float param_22 = _5135;\n                        float param_23 = _5228;\n                        float param_24 = _5310;\n                        float _5325 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5325;\n                        int2 param_25 = _5224 + int2(1, 0);\n                        int2 param_26 = _5213;\n                        float param_27 = _5129;\n                        float param_28 = _5135;\n                        float param_29 = _5228;\n                        float param_30 = _5325;\n                        float _5340 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5340;\n                        int2 param_31 = _5224 + int2(-1, 1);\n                        int2 param_32 = _5213;\n                        float param_33 = _5129;\n                        float param_34 = _5135;\n                        float param_35 = _5228;\n                        float param_36 = _5340;\n                        float _5355 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5355;\n                        int2 param_37 = _5224 + int2(0, 1);\n                        int2 param_38 = _5213;\n                        float param_39 = _5129;\n                        float param_40 = _5135;\n                        float param_41 = _5228;\n                        float param_42 = _5355;\n                        float _5370 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5370;\n                        int2 param_43 = _5224 + int2(1, 1);\n                        int2 param_44 = _5213;\n                        float param_45 = _5129;\n                        float param_46 = _5135;\n                        float param_47 = _5228;\n                        float param_48 = _5370;\n                        float _5385 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5385;\n                    }\n                    if ((_737_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5404 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5213.x, 0), 0));\n                        float _5408;\n                        if (_5227)\n                        {\n                            _5408 = _5404.y;\n                        }\n                        else\n                        {\n                            float _5416;\n                            if (_5116 < 2.5f)\n                            {\n                                _5416 = _5404.z;\n                            }\n                            else\n                            {\n                                _5416 = _5404.w;\n                            }\n                            _5408 = _5416;\n                        }\n                        if (_5408 < 16777214.0f)\n                        {\n                            float param_49 = _5408;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5435 = !traced;\n    bool _5442;\n    if (!_5435)\n    {\n        _5442 = _737_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5442 = _5435;\n    }\n    if (_5442)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5455 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5455;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2400;\n    if (i == 0)\n    {\n        _2400 = _2412_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = _2412_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = _2412_fa_shadow_split.z;\n            }\n            else\n            {\n                _2426 = _2412_fa_shadow_split.w;\n            }\n            _2418 = _2426;\n        }\n        _2400 = _2418;\n    }\n    return _2400;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2716 = max(_2412_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2721 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2727 = sqrt(1.0f - (_2721 * _2721));\n    float _2735 = min(_2727 / max(_2721, 0.20000000298023223876953125f), 4.0f);\n    float _2740;\n    if (_2412_fa_shadow_bias.y > 0.0f)\n    {\n        _2740 = _2412_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2740 = 1.5f * _2412_fa_shadow_info[ci].x;\n    }\n    float4 _2765 = mul(float4(world + (n * (_2740 * _2727)), 1.0f), _2412_fa_shadow_mat[ci]);\n    rect = _2412_fa_shadow_rect[ci];\n    uv = _2765.xy;\n    z = 0.0f.xxxx;\n    float _2773 = _2765.x;\n    bool _2776 = _2773 < rect.x;\n    bool _2785;\n    if (!_2776)\n    {\n        _2785 = _2773 > rect.z;\n    }\n    else\n    {\n        _2785 = _2776;\n    }\n    bool _2794;\n    if (!_2785)\n    {\n        _2794 = _2765.y < rect.y;\n    }\n    else\n    {\n        _2794 = _2785;\n    }\n    bool _2803;\n    if (!_2794)\n    {\n        _2803 = _2765.y > rect.w;\n    }\n    else\n    {\n        _2803 = _2794;\n    }\n    bool _2810;\n    if (!_2803)\n    {\n        _2810 = _2765.z > 1.0f;\n    }\n    else\n    {\n        _2810 = _2803;\n    }\n    if (_2810)\n    {\n        return false;\n    }\n    float _2819;\n    if (_2412_fa_shadow_bias.x > 0.0f)\n    {\n        _2819 = _2412_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2819 = 1.5f * _2412_fa_shadow_info[ci].x;\n    }\n    z = float4(_2765.z - ((_2819 * (1.0f + (0.5f * _2735))) / _2716), _2412_fa_shadow_info[ci].x, _2716, ((_2412_fa_shadow_info[ci].x * min(_2735, 3.0f)) * 0.5f) / _2716);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2412_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2869 = fa_vsm_texel(param);\n    int _2872 = entry & 3;\n    float _2875;\n    if (_2872 == 0)\n    {\n        _2875 = _2869.x;\n    }\n    else\n    {\n        float _2883;\n        if (_2872 == 1)\n        {\n            _2883 = _2869.y;\n        }\n        else\n        {\n            float _2891;\n            if (_2872 == 2)\n            {\n                _2891 = _2869.z;\n            }\n            else\n            {\n                _2891 = _2869.w;\n            }\n            _2883 = _2891;\n        }\n        _2875 = _2883;\n    }\n    return _2875;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2918 = 0.125f * exp2(float(level));\n    float _2924 = exp2(float(got - level));\n    float _2947 = _2918 * _2924;\n    return float4(_2412_fa_vsm_win[got].xy + (floor((page + floor(((_2412_fa_vsm_win[level].xy - _2412_fa_vsm_win[got].xy) / _2918.xx) + 0.5f.xx)) / _2924.xx) * _2947), _2947, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2966 = 0.125f * exp2(float(level));\n    float2 _2975 = floor((at - _2412_fa_vsm_win[level].xy) / _2966.xx);\n    float _2977 = _2975.x;\n    bool _2978 = _2977 < 0.0f;\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2975.y < 0.0f;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    bool _2992;\n    if (!_2985)\n    {\n        _2992 = _2977 >= 64.0f;\n    }\n    else\n    {\n        _2992 = _2985;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2975.y >= 64.0f;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    if (_2999)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3015 = (int2(_2412_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2975)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3015.y * 64) + _3015.x;\n    float _3027 = fa_vsm_entry(param, param_1);\n    if (_3027 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3039 = (int(_3027 + 0.5f) >> 14) & 15;\n    if (_3039 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3039;\n        float2 param_4 = _2975;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3027);\n    }\n    return float4(_2412_fa_vsm_win[level].xy + (_2975 * _2966), _2966, _3027);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3076 = int(found.w + 0.5f);\n    int _3084 = (_3076 & 16383) - 1;\n    int _3090 = int(_2412_fa_vsm_az.w + 0.5f);\n    float _3094 = found.z * 0.0078125f;\n    float _3099;\n    if (_2412_fa_shadow_bias.y > 0.0f)\n    {\n        _3099 = _2412_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3099 = found.z * 0.01171875f;\n    }\n    float _3112 = _3099 * b.z;\n    int _3138 = _3084 / _3090;\n    float2 _3149 = float2(float(_3084 - (_3138 * _3090)), float(_3138)) * 136.0f;\n    uv = ((_3149 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3112)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2412_fa_vsm_atlas.xy;\n    rect = float4((_3149 + 0.5f.xx) / _2412_fa_vsm_atlas.xy, (_3149 + 135.5f.xx) / _2412_fa_vsm_atlas.xy);\n    float _3183 = max(_2412_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3188;\n    if (_2412_fa_shadow_bias.x > 0.0f)\n    {\n        _3188 = _2412_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3188 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3112)) - _2412_fa_vsm_ax.w) * _2412_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3188 * (1.0f + (0.5f * b.w))) / _3183), _3094, _3183, ((_3094 * min(b.w, 3.0f)) * 0.5f) / _3183);\n    fa_vsm_fresh = float(_3076 >> 18);\n    return (_3076 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_737_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4172 = int(_2412_fa_shadow_cfg.x + 0.5f);\n    if (_4172 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4181 = _2412_fa_shadow_lcfg.y > 0.5f;\n    float _4191 = dot(world - _2412_fa_shadow_eye.xyz, _2412_fa_shadow_fwd.xyz);\n    float _4194;\n    if (_4181)\n    {\n        _4194 = _2412_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4172 - 1;\n        _4194 = fa_shadow_split_at(param);\n    }\n    if (_4191 > _4194)\n    {\n        return 1.0f;\n    }\n    int _4216 = int(_2412_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4181)\n    {\n        int _4233 = int(_2412_fa_vsm_sel.w + 0.5f);\n        float _4248 = log2(max(((_2412_fa_vsm_sel.x * _4191) + _2412_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2412_fa_vsm_sel.z;\n        int _4253 = clamp(int(floor(_4248)), 0, _4233);\n        own = _4253;\n        if (((_2412_fa_shadow_cfg.y > 0.0f) && (_4248 > 0.0f)) && (_4253 < _4233))\n        {\n            t = clamp((frac(_4248) - (1.0f - _2412_fa_shadow_cfg.y)) / _2412_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4278 = (_4216 == 2) && (own < _4233);\n        wide = _4278;\n        int _4280;\n        if (_4278)\n        {\n            _4280 = min((own + 2), _4233);\n        }\n        else\n        {\n            _4280 = own;\n        }\n        m = _4280;\n        end = _4233 + 1;\n        tries = _4233 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4296 = _4172 > 1;\n        bool _4303;\n        if (_4296)\n        {\n            _4303 = _4191 > _2412_fa_shadow_split.x;\n        }\n        else\n        {\n            _4303 = _4296;\n        }\n        if (_4303)\n        {\n            m = 1;\n        }\n        bool _4307 = _4172 > 2;\n        bool _4314;\n        if (_4307)\n        {\n            _4314 = _4191 > _2412_fa_shadow_split.y;\n        }\n        else\n        {\n            _4314 = _4307;\n        }\n        if (_4314)\n        {\n            m = 2;\n        }\n        bool _4318 = _4172 > 3;\n        bool _4325;\n        if (_4318)\n        {\n            _4325 = _4191 > _2412_fa_shadow_split.z;\n        }\n        else\n        {\n            _4325 = _4318;\n        }\n        if (_4325)\n        {\n            m = 3;\n        }\n        int _4329 = min(_4172, 4);\n        end = _4329;\n        tries = _4329;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4181)\n    {\n        pa = float4(dot(world, _2412_fa_vsm_ax.xyz), dot(world, _2412_fa_vsm_ay.xyz), dot(n, _2412_fa_vsm_ax.xyz), dot(n, _2412_fa_vsm_ay.xyz));\n        float _4365 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4371 = sqrt(1.0f - (_4365 * _4365));\n        pb = float4(dot(world, _2412_fa_vsm_az.xyz), dot(n, _2412_fa_vsm_az.xyz), _4371, min(_4371 / max(_4365, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4464;\n    int _4535;\n    float _4563;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4181)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4418 = fa_vsm_page_at(param_1, param_2);\n            float _4420 = _4418.w;\n            bool _4421 = _4420 >= 0.0f;\n            has = _4421;\n            none = (_4420 > (-1.5f)) && (!_4421);\n            if (_4421)\n            {\n                float4 param_3 = _4418;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4441 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4441;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4457 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4457;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4464 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4464 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4216;\n            float param_25 = _2412_fa_shadow_cfg.w;\n            float param_26 = _4464;\n            float _4506 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4506;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4535 = end;\n            }\n            else\n            {\n                _4535 = m + 1;\n            }\n            m = _4535;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4181)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2412_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4563 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4563 = _2412_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4582 = _2412_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4563, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4191 - (fa_shadow_split_at(param_29) - _4582)) / _4582, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4181)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4181)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4631 = max(_2412_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2412_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4191 - (_2412_fa_shadow_split.x - _4631)) / _4631, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4652;\n        if ((found + 1) < _4172)\n        {\n            _4652 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4652 = 1.0f;\n        }\n        s = lerp(s, _4652, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4842 = _737_fa_ct_b.y > 0.5f;\n    bool _4848;\n    if (_4842)\n    {\n        _4848 = _737_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4848 = _4842;\n    }\n    if (_4848)\n    {\n        float _4862 = dot(_737_fa_ct_fwd.xyz, fa_world_pos) + _737_fa_ct_fwd.w;\n        float4 _4870 = float4(fa_world_pos, 1.0f);\n        float _4876 = dot(_737_fa_ct_vpw, _4870);\n        if (_4876 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4895 = float2(dot(_737_fa_ct_vpx, _4870), dot(_737_fa_ct_vpy, _4870)) / _4876.xx;\n            float _4900 = (_4895.x * 0.5f) + 0.5f;\n            float _4904;\n            if (_737_fa_ct_a.y > 0.5f)\n            {\n                _4904 = (_4895.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4904 = 0.5f - (_4895.y * 0.5f);\n            }\n            bool _4920 = _4900 >= 0.0f;\n            bool _4926;\n            if (_4920)\n            {\n                _4926 = _4900 < 1.0f;\n            }\n            else\n            {\n                _4926 = _4920;\n            }\n            bool _4932;\n            if (_4926)\n            {\n                _4932 = _4904 >= 0.0f;\n            }\n            else\n            {\n                _4932 = _4926;\n            }\n            bool _4938;\n            if (_4932)\n            {\n                _4938 = _4904 < 1.0f;\n            }\n            else\n            {\n                _4938 = _4932;\n            }\n            if (_4938)\n            {\n                int2 _4954 = clamp(int2(float2(_4900, _4904) * _737_fa_ct_a.zw), int2(0, 0), int2(_737_fa_ct_a.zw) - int2(1, 1));\n                float4 _4962 = fa_screen_tex.Load(int3(_4954, 0));\n                bool _4965 = _4962.w > 0.5f;\n                bool _4981;\n                if (_4965)\n                {\n                    _4981 = abs(_4862 - _4962.x) <= (((0.00200000009499490261077880859375f * _4862) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4981 = _4965;\n                }\n                if (_4981)\n                {\n                    rt_hit = true;\n                    rt_vis = _4962.y;\n                    if (_737_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5001 = fa_screen_tex.Load(int3(_4954 + int2(int(_737_fa_ct_a.z), 0), 0));\n                        float _5002 = _5001.x;\n                        if (_5002 < 16777214.0f)\n                        {\n                            float param = _5002;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5015 = _737_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5015)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5028 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5028;\n    }\n    if (rt_hit)\n    {\n        float _5033;\n        if (_5015)\n        {\n            _5033 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5033 = rt_vis;\n        }\n        return _5033;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7154 = _737_fa_ct_a.x < 0.5f;\n    bool _7161;\n    if (!_7154)\n    {\n        _7161 = _2412_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7161 = _7154;\n    }\n    if (_7161)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2412_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7174 = fa_light_texel(param);\n    float _7175 = _7174.y;\n    float len = _7175;\n    if (_7175 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7185 = _737_fa_stereo_px.x > 0.0f;\n    bool _7193;\n    if (_7185)\n    {\n        _7193 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n    }\n    else\n    {\n        _7193 = _7185;\n    }\n    float4 _7194;\n    if (_7193)\n    {\n        _7194 = _737_fa_camera_pos_r;\n    }\n    else\n    {\n        _7194 = _737_fa_camera_pos;\n    }\n    float _7205 = length(world - _7194.xyz);\n    float _7214 = 1.0f - smoothstep(0.5f * _737_fa_ct_b.x, _737_fa_ct_b.x, _7205);\n    if (_7214 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7220 = len;\n    float _7223 = min(_7220, 0.89999997615814208984375f * dist);\n    len = _7223;\n    float _7228 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7205);\n    float _7233 = _7228 + (0.5f * _7223);\n    float3 _7239 = world + (gn * _7228);\n    float _7241 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7302;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7256 = (float(k) + _7241) * 0.083333335816860198974609375f;\n        float3 _7264 = _7239 + (l * (_7256 * len));\n        float4 _7270 = float4(_7264, 1.0f);\n        float _7275 = dot(_737_fa_ct_vpw, _7270);\n        if (_7275 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7293 = float2(dot(_737_fa_ct_vpx, _7270), dot(_737_fa_ct_vpy, _7270)) / _7275.xx;\n        float _7297 = _7293.x * 0.5f;\n        float _7298 = _7297 + 0.5f;\n        if (_737_fa_ct_a.y > 0.5f)\n        {\n            _7302 = (_7293.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7302 = 0.5f - (_7293.y * 0.5f);\n        }\n        bool _7318 = _7298 < 0.0f;\n        bool _7325;\n        if (!_7318)\n        {\n            _7325 = _7298 >= 1.0f;\n        }\n        else\n        {\n            _7325 = _7318;\n        }\n        bool _7332;\n        if (!_7325)\n        {\n            _7332 = _7302 < 0.0f;\n        }\n        else\n        {\n            _7332 = _7325;\n        }\n        bool _7339;\n        if (!_7332)\n        {\n            _7339 = _7302 >= 1.0f;\n        }\n        else\n        {\n            _7339 = _7332;\n        }\n        if (_7339)\n        {\n            break;\n        }\n        float4 _7363 = fa_screen_tex.Load(int3(clamp(int2(float2(_7298, _7302) * _737_fa_ct_a.zw), int2(0, 0), int2(_737_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7363.w < 0.5f)\n        {\n            continue;\n        }\n        float _7381 = (dot(_737_fa_ct_fwd.xyz, _7264) + _737_fa_ct_fwd.w) - _7363.x;\n        if ((_7381 > _7228) && (_7381 < _7233))\n        {\n            occ = max(occ, (1.0f - (_7256 * _7256)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7298, 0.5f - _7297), min(_7302, 1.0f - _7302))));\n        }\n    }\n    return 1.0f - (occ * _7214);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7551 = fa_baked_keep(param);\n    if (_7551 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11947 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11947;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7577 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11949 = _7577.color;\n    float _11950 = _7577.attenuation;\n    float _11951 = _7577.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7581 = shadow_always || fa_light_is_area;\n    bool _7588;\n    if (!_7581)\n    {\n        _7588 = _2412_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7588 = _7581;\n    }\n    bool _7597;\n    if (!_7588)\n    {\n        _7597 = dot(seen, _7577.direction) > 0.0f;\n    }\n    else\n    {\n        _7597 = _7588;\n    }\n    bool _7606;\n    if (!_7597)\n    {\n        _7606 = dot(coat, _7577.direction) > 0.0f;\n    }\n    else\n    {\n        _7606 = _7597;\n    }\n    bool _7613;\n    if (_7606)\n    {\n        _7613 = _7577.type == 0;\n    }\n    else\n    {\n        _7613 = _7606;\n    }\n    if (_7613 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7577.direction;\n        float _7624 = fa_shadow_factor(param_5, param_6);\n        _11951 = _7624;\n        _11949 = (_11949 * _7624) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7641;\n        if (_7606)\n        {\n            _7641 = _7577.type != 0;\n        }\n        else\n        {\n            _7641 = _7606;\n        }\n        bool _7647;\n        if (_7641)\n        {\n            _7647 = _11950 > 0.0f;\n        }\n        else\n        {\n            _7647 = _7641;\n        }\n        if (_7647)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7577.direction;\n            float _7666 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11951 = _7666;\n            _11949 = (_11949 * _7666) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7685;\n    if (_7606)\n    {\n        _7685 = _737_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7685 = _7606;\n    }\n    bool _7691;\n    if (_7685)\n    {\n        _7691 = _11950 > 0.0f;\n    }\n    else\n    {\n        _7691 = _7685;\n    }\n    if (_7691)\n    {\n        float _7698;\n        if (_7577.type == 0)\n        {\n            _7698 = 1000000000.0f;\n        }\n        else\n        {\n            _7698 = _7577._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7577.direction;\n        float param_18 = _7698;\n        float _7716 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11951 *= _7716;\n        _11949 *= _7716;\n    }\n    float _7729 = _11950;\n    float _7730 = _7729 * _7551;\n    _11950 = _7730;\n    float3 _7734 = _11949;\n    float3 _7735 = _7734 * _7551;\n    _11949 = _7735;\n    LightSample _11966 = { _7577.direction, _7735, _7730, _11951, _7577._distance, _7577.type };\n    return _11966;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2412_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2412_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4696 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4699;\n            if (_4696 == 0)\n            {\n                _4699 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4707;\n                if (_4696 == 1)\n                {\n                    _4707 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4715;\n                    if (_4696 == 2)\n                    {\n                        _4715 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4723;\n                        if (_4696 == 3)\n                        {\n                            _4723 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4733 = (_4696 == 4).xxx;\n                            _4723 = float3(_4733.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4733.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4733.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4715 = _4723;\n                    }\n                    _4707 = _4715;\n                }\n                _4699 = _4707;\n            }\n            paint = lerp(_4699, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4755 = int(_2412_fa_shadow_cfg.x + 0.5f);\n    float _4765 = dot(world - _2412_fa_shadow_eye.xyz, _2412_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4768 = _4755 > 0;\n    bool _4777;\n    if (_4768)\n    {\n        int param = _4755 - 1;\n        _4777 = _4765 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4777 = _4768;\n    }\n    if (_4777)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4781 = _4755 > 1;\n        bool _4788;\n        if (_4781)\n        {\n            _4788 = _4765 > _2412_fa_shadow_split.x;\n        }\n        else\n        {\n            _4788 = _4781;\n        }\n        if (_4788)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4792 = _4755 > 2;\n        bool _4799;\n        if (_4792)\n        {\n            _4799 = _4765 > _2412_fa_shadow_split.y;\n        }\n        else\n        {\n            _4799 = _4792;\n        }\n        if (_4799)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4803 = _4755 > 3;\n        bool _4810;\n        if (_4803)\n        {\n            _4810 = _4765 > _2412_fa_shadow_split.z;\n        }\n        else\n        {\n            _4810 = _4803;\n        }\n        if (_4810)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_737_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10754 = int(fa_pv_info.x + 0.5f);\n    float3 _10758;\n    if (_10754 == 0)\n    {\n        _10758 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10765;\n        if (_10754 == 1)\n        {\n            _10765 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10775 = (_10754 == 2).xxx;\n            _10765 = float3(_10775.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10775.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10775.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10758 = _10765;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10758 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7817 = int2(frag) & int2(3, 3);\n    int _7820 = _7817.x;\n    int _7823 = _7817.y;\n    int _7824 = _7823 & 1;\n    int _7837 = _7823 >> 1;\n    return (float((4 * ((2 * ((_7820 & 1) ^ _7824)) + _7824)) + ((2 * ((_7820 >> 1) ^ _7837)) + _7837)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7860 = _737_fa_retro.z > 0.5f;\n    if (_7860)\n    {\n        float3 param = c;\n        float3 _7865 = fa_linear_to_srgb(param);\n        c = _7865;\n    }\n    float _7870 = exp2(_737_fa_retro.x) - 1.0f;\n    float _7875;\n    if (_737_fa_retro.y > 0.5f)\n    {\n        float _7885;\n        if (gl_FragCoord.x >= _737_fa_stereo_px.x)\n        {\n            _7885 = _737_fa_stereo_px.x;\n        }\n        else\n        {\n            _7885 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7885, 0.0f);\n        _7875 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7875 = 0.5f;\n    }\n    c = floor((c * _7870) + _7875.xxx) / _7870.xxx;\n    if (_7860)\n    {\n        float3 param_2 = c;\n        float3 _7915 = fa_srgb_to_linear(param_2);\n        c = _7915;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11510 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11510 = -_11510;\n    }\n    float2 param = fa_uv;\n    float2 _11007 = fa_retro_uv(param);\n    bool _11014 = _737_fa_stereo_px.x > 0.0f;\n    bool _11022;\n    if (_11014)\n    {\n        _11022 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n    }\n    else\n    {\n        _11022 = _11014;\n    }\n    float4 _11023;\n    if (_11022)\n    {\n        _11023 = _737_fa_camera_pos_r;\n    }\n    else\n    {\n        _11023 = _737_fa_camera_pos;\n    }\n    float3 _11035 = normalize(_11023.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11523 = { fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing };\n    SurfaceInput param_2 = _11523;\n    Surface _11043 = fa_standard_surface(param_2);\n    float3 _11549 = _11043.albedo;\n    float _11550 = _11043.alpha;\n    float3 _11551 = _11043.normal;\n    float _11552 = _11043.metallic;\n    float _11553 = _11043.roughness;\n    float _11554 = _11043.occlusion;\n    float3 _11555 = _11043.emission;\n    float _11556 = _11043.clearcoat;\n    float _11557 = _11043.clearcoat_roughness;\n    float3 _11558 = _11043.sheen_color;\n    float _11559 = _11043.sheen_roughness;\n    float _11560 = _11043.anisotropy;\n    float _11561 = _11043.anisotropy_rotation;\n    float _11562 = _11043.specular;\n    float _11563 = _11043.ior;\n    float3 _11564 = _11043.specular_color;\n    float _11565 = _11043.transmission;\n    float _11566 = _11043.thickness;\n    float3 _11567 = _11043.attenuation_color;\n    float _11568 = _11043.attenuation_distance;\n    float _11569 = _11043.hair;\n    float _11570 = _11043.hair_shift;\n    float _11571 = _11043.hair_secondary_shift;\n    float3 _11572 = _11043.hair_secondary_color;\n    float _11573 = _11043.hair_wrap;\n    float2 _11574 = _11043.hair_flow;\n    SurfaceInput _11531 = { fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing };\n    SurfaceInput param_3 = _11531;\n    Surface param_4 = _11043;\n    surface(param_3, param_4);\n    _11549 = param_4.albedo;\n    _11550 = param_4.alpha;\n    _11551 = param_4.normal;\n    _11552 = param_4.metallic;\n    _11553 = param_4.roughness;\n    _11554 = param_4.occlusion;\n    _11555 = param_4.emission;\n    _11556 = param_4.clearcoat;\n    _11557 = param_4.clearcoat_roughness;\n    _11558 = param_4.sheen_color;\n    _11559 = param_4.sheen_roughness;\n    _11560 = param_4.anisotropy;\n    _11561 = param_4.anisotropy_rotation;\n    _11562 = param_4.specular;\n    _11563 = param_4.ior;\n    _11564 = param_4.specular_color;\n    _11565 = param_4.transmission;\n    _11566 = param_4.thickness;\n    _11567 = param_4.attenuation_color;\n    _11568 = param_4.attenuation_distance;\n    _11569 = param_4.hair;\n    _11570 = param_4.hair_shift;\n    _11571 = param_4.hair_secondary_shift;\n    _11572 = param_4.hair_secondary_color;\n    _11573 = param_4.hair_wrap;\n    _11574 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11510;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11549 = param_7;\n    _11551 = param_8;\n    if (_737_fa_emissive.w < 0.5f)\n    {\n        Surface _11680 = { _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574 };\n        Surface param_9 = _11680;\n        float3 param_10 = _11510;\n        fa_apply_weather(param_9, param_10);\n        _11549 = param_9.albedo;\n        _11550 = param_9.alpha;\n        _11551 = param_9.normal;\n        _11552 = param_9.metallic;\n        _11553 = param_9.roughness;\n        _11554 = param_9.occlusion;\n        _11555 = param_9.emission;\n        _11556 = param_9.clearcoat;\n        _11557 = param_9.clearcoat_roughness;\n        _11558 = param_9.sheen_color;\n        _11559 = param_9.sheen_roughness;\n        _11560 = param_9.anisotropy;\n        _11561 = param_9.anisotropy_rotation;\n        _11562 = param_9.specular;\n        _11563 = param_9.ior;\n        _11564 = param_9.specular_color;\n        _11565 = param_9.transmission;\n        _11566 = param_9.thickness;\n        _11567 = param_9.attenuation_color;\n        _11568 = param_9.attenuation_distance;\n        _11569 = param_9.hair;\n        _11570 = param_9.hair_shift;\n        _11571 = param_9.hair_secondary_shift;\n        _11572 = param_9.hair_secondary_color;\n        _11573 = param_9.hair_wrap;\n        _11574 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_737_fa_emissive.w > 0.5f)\n    {\n        result = _11549;\n    }\n    else\n    {\n        float3 _11094 = _11551;\n        float3 _11095 = normalize(_11094);\n        bool _11101 = _737_fa_pv.y > 0.5f;\n        bool _11107;\n        if (_11101)\n        {\n            _11107 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11107 = _11101;\n        }\n        if (_11107)\n        {\n            float3 param_11 = _11095;\n            float3 param_12 = _11035;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11551 = _11095;\n        float3 param_13 = _11095;\n        SurfaceInput _11539 = { fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing };\n        SurfaceInput param_14 = _11539;\n        Surface _11733 = { _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574 };\n        Surface param_15 = _11733;\n        float3 param_16 = fa_indirect_diffuse(param_13);\n        float3 lit = ambient(param_14, param_15, param_16);\n        int _11130 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11130; ln++)\n        {\n            int param_17 = ln;\n            int _11143 = fa_cl_light(param_17);\n            int param_18 = _11143;\n            if (fa_baked_keep(param_18) <= 0.0f)\n            {\n                continue;\n            }\n            int param_19 = _11143;\n            float3 param_20 = fa_world_pos;\n            float3 param_21 = _11510;\n            float3 param_22 = _11510;\n            float3 param_23 = _11510;\n            bool param_24 = true;\n            LightSample _11164 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput _11547 = { fa_world_pos, _11510, fa_world_tangent, _11007, fa_vertex_color, _11035, gl_FrontFacing };\n            SurfaceInput param_25 = _11547;\n            Surface _11760 = { _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572, _11573, _11574 };\n            Surface param_26 = _11760;\n            LightSample param_27 = _11164;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    float3 _11179 = result;\n    float3 _11180 = _11179 + _11555;\n    result = _11180;\n    float3 param_28 = _11180;\n    float3 param_29 = fa_world_pos;\n    float3 _11186 = fa_shadow_debug(param_28, param_29);\n    result = _11186;\n    float3 param_30 = _11186;\n    result = fa_pv_debug(param_30);\n    bool _11192 = _737_fa_fog.w > 0.0f;\n    bool _11199;\n    if (!_11192)\n    {\n        _11199 = _737_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11199 = _11192;\n    }\n    if (_11199)\n    {\n        bool _11215;\n        if (_11014)\n        {\n            _11215 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n        }\n        else\n        {\n            _11215 = _11014;\n        }\n        float4 _11216;\n        if (_11215)\n        {\n            _11216 = _737_fa_camera_pos_r;\n        }\n        else\n        {\n            _11216 = _737_fa_camera_pos;\n        }\n        float3 _11226 = fa_world_pos - _11216.xyz;\n        float _11232 = dot(_11226, _737_fa_fog_c.xyz);\n        bool _11236 = _737_fa_fog_c.w > 0.5f;\n        float _11237;\n        if (_11236)\n        {\n            _11237 = _11232;\n        }\n        else\n        {\n            _11237 = length(_11226);\n        }\n        float _11249 = _11237 - _737_fa_fog_b.x;\n        if (_11249 > 0.0f)\n        {\n            float _11258 = _737_fa_fog.w * _11249;\n            float tau = _11258 * _11258;\n            if (_737_fa_fog_b.y > 0.0f)\n            {\n                float _11274;\n                if (_11236)\n                {\n                    _11274 = fa_world_pos.y - (_737_fa_fog_c.y * _11232);\n                }\n                else\n                {\n                    bool _11294;\n                    if (_11014)\n                    {\n                        _11294 = gl_FragCoord.x >= _737_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11294 = _11014;\n                    }\n                    float4 _11295;\n                    if (_11294)\n                    {\n                        _11295 = _737_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11295 = _737_fa_camera_pos;\n                    }\n                    _11274 = _11295.y;\n                }\n                float _11314 = lerp(_11274, fa_world_pos.y, clamp(_737_fa_fog_b.x / _11237, 0.0f, 1.0f));\n                float _11318 = fa_world_pos.y - _11314;\n                float _11323 = _11314 - _737_fa_fog_b.z;\n                float _11328 = fa_world_pos.y - _737_fa_fog_b.z;\n                bool _11331 = _11323 <= 0.0f;\n                bool _11332 = !_11331;\n                bool _11338;\n                if (_11332)\n                {\n                    _11338 = _737_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11338 = _11331;\n                }\n                float _11339;\n                if (_11338)\n                {\n                    _11339 = _737_fa_fog_b.y;\n                }\n                else\n                {\n                    _11339 = _737_fa_fog_b.y * exp(-min(_737_fa_fog_b.w * _11323, 80.0f));\n                }\n                bool _11366;\n                if (_11332)\n                {\n                    _11366 = _737_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11366 = _11331;\n                }\n                float _11367;\n                if (_11366)\n                {\n                    _11367 = _737_fa_fog_b.y * _11323;\n                }\n                else\n                {\n                    _11367 = (_737_fa_fog_b.y * (1.0f - exp(-min(_737_fa_fog_b.w * _11323, 80.0f)))) / _737_fa_fog_b.w;\n                }\n                bool _11392 = _11328 <= 0.0f;\n                bool _11399;\n                if (!_11392)\n                {\n                    _11399 = _737_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11399 = _11392;\n                }\n                float _11400;\n                if (_11399)\n                {\n                    _11400 = _737_fa_fog_b.y * _11328;\n                }\n                else\n                {\n                    _11400 = (_737_fa_fog_b.y * (1.0f - exp(-min(_737_fa_fog_b.w * _11328, 80.0f)))) / _737_fa_fog_b.w;\n                }\n                float _11427;\n                if (abs(_11318) < 0.001000000047497451305389404296875f)\n                {\n                    _11427 = _11339;\n                }\n                else\n                {\n                    _11427 = (_11400 - _11367) / _11318;\n                }\n                tau += (_11249 * max(_11427, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_737_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11237 - _737_fa_retro_b.x) / max(_737_fa_retro_b.y - _737_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _737_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_737_fa_retro.x > 0.0f)\n    {\n        float3 param_31 = result;\n        float3 _11497 = fa_retro_depth(param_31);\n        result = _11497;\n    }\n    fa_frag_color = float4(result, _11550);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_737",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _783 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _783;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _790 = _602.world_pos;\n    fa_world_pos = _790;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_790, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _803 = clip;\n        inside = _803.w + (_649 * _803.x);\n        _803.x = (0.5f * _803.x) + ((0.5f * _649) * _803.w);\n        clip = _803;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_737",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _772 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _772;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_779, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5f * _796.x) + ((0.5f * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_737",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1052 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1052;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1059 = _861.world_pos;\n    fa_world_pos = _1059;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1059, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1084 = clip;\n        inside = _1084.w + (_908 * _1084.x);\n        _1084.x = (0.5f * _1084.x) + ((0.5f * _908) * _1084.w);\n        clip = _1084;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_737",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2412",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _632 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _632;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0f);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_639 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_pv : packoffset(c54);\n    float4 _203_fa_retro : packoffset(c55);\n    float4 _203_fa_retro_b : packoffset(c56);\n    float4 _203_fa_layers_e : packoffset(c57);\n    float4 _203_fa_layers_f : packoffset(c58);\n    float4 _203_fa_leaf_a : packoffset(c59);\n    float4 _203_fa_leaf_b : packoffset(c60);\n    float4 _203_fa_weather : packoffset(c61);\n    float4 _203_fa_weather2 : packoffset(c62);\n    float4 _203_fa_weather3 : packoffset(c63);\n    float4 _203_fa_weather4 : packoffset(c64);\n    float4 _203_fa_camera_pos_r : packoffset(c65);\n    float4 _203_fa_stereo_px : packoffset(c66);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    float4 _278 = (_1024 * _203_fa_base_color) * i.vertex_color;\n    float3 _967 = i.world_normal;\n    float2 _990 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = _203_fa_layers_a.x;\n    float _973 = _203_fa_layers_a.y;\n    float _976 = _203_fa_layers_a.z;\n    float _975 = _203_fa_layers_b.w;\n    float _978 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    Surface _1017 = { _278.xyz, _278.w, _967, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _972, _973, _203_fa_layers_b.xyz, _975, _976, _203_fa_layers_a.w, _978, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _990 };\n    return _1017;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _838 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _851 = { fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _851;\n    SurfaceInput _859 = { fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _859;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1072,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1106 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1106;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1113 = _843.world_pos;\n    float4 _853 = float4(_1113, 1.0f);\n    fa_world_pos = _1113;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1113 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1072,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1169 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1169;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0f);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1176 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1072,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1605 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1605;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1612 = _1321.world_pos;\n    float4 _1331 = float4(_1612, 1.0f);\n    fa_world_pos = _1612;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1612 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1072,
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
    }
  }
}
