{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6174[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _11416 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _708_fa_camera_pos : packoffset(c0);\n    float4 _708_fa_ambient : packoffset(c1);\n    float4 _708_fa_base_color : packoffset(c2);\n    float4 _708_fa_emissive : packoffset(c3);\n    float4 _708_fa_model_emissive : packoffset(c4);\n    float4 _708_fa_pbr : packoffset(c5);\n    float4 _708_fa_maps : packoffset(c6);\n    float4 _708_fa_fog : packoffset(c7);\n    float4 _708_fa_fog_b : packoffset(c8);\n    float4 _708_fa_fog_c : packoffset(c9);\n    float4 _708_fa_counts : packoffset(c10);\n    float4 _708_fa_env_sky : packoffset(c11);\n    float4 _708_fa_env_horizon : packoffset(c12);\n    float4 _708_fa_time : packoffset(c13);\n    float4 _708_fa_cl_vpx : packoffset(c14);\n    float4 _708_fa_cl_vpy : packoffset(c15);\n    float4 _708_fa_cl_vpw : packoffset(c16);\n    float4 _708_fa_cl_fwd : packoffset(c17);\n    float4 _708_fa_cl_grid : packoffset(c18);\n    float4 _708_fa_cl_info : packoffset(c19);\n    float4 _708_fa_layers_a : packoffset(c20);\n    float4 _708_fa_layers_b : packoffset(c21);\n    float4 _708_fa_layers_c : packoffset(c22);\n    float4 _708_fa_layers_d : packoffset(c23);\n    float4 _708_fa_ct_a : packoffset(c24);\n    float4 _708_fa_ct_b : packoffset(c25);\n    float4 _708_fa_ct_vpx : packoffset(c26);\n    float4 _708_fa_ct_vpy : packoffset(c27);\n    float4 _708_fa_ct_vpw : packoffset(c28);\n    float4 _708_fa_ct_fwd : packoffset(c29);\n    float4 _708_fa_tr_a : packoffset(c30);\n    float4 _708_fa_tr_b : packoffset(c31);\n    float4 _708_fa_probe_sh[9] : packoffset(c32);\n    float4 _708_fa_atlas : packoffset(c41);\n    float4 _708_fa_rpa_tile : packoffset(c42);\n    float4 _708_fa_rpa_pos : packoffset(c43);\n    float4 _708_fa_rpa_bx : packoffset(c44);\n    float4 _708_fa_rpa_by : packoffset(c45);\n    float4 _708_fa_rpa_bz : packoffset(c46);\n    float4 _708_fa_rpb_tile : packoffset(c47);\n    float4 _708_fa_rpb_pos : packoffset(c48);\n    float4 _708_fa_rpb_bx : packoffset(c49);\n    float4 _708_fa_rpb_by : packoffset(c50);\n    float4 _708_fa_rpb_bz : packoffset(c51);\n    float4 _708_fa_gi : packoffset(c52);\n    float4 _708_fa_gi_px : packoffset(c53);\n    float4 _708_fa_pv : packoffset(c54);\n    float4 _708_fa_retro : packoffset(c55);\n    float4 _708_fa_retro_b : packoffset(c56);\n    float4 _708_fa_layers_e : packoffset(c57);\n    float4 _708_fa_layers_f : packoffset(c58);\n    float4 _708_fa_leaf_a : packoffset(c59);\n    float4 _708_fa_leaf_b : packoffset(c60);\n    float4 _708_fa_weather : packoffset(c61);\n    float4 _708_fa_weather2 : packoffset(c62);\n    float4 _708_fa_weather3 : packoffset(c63);\n    float4 _708_fa_weather4 : packoffset(c64);\n    float4 _708_fa_camera_pos_r : packoffset(c65);\n    float4 _708_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2384_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2384_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2384_fa_shadow_info[4] : packoffset(c20);\n    float4 _2384_fa_shadow_split : packoffset(c24);\n    float4 _2384_fa_shadow_cfg : packoffset(c25);\n    float4 _2384_fa_shadow_bias : packoffset(c26);\n    float4 _2384_fa_shadow_eye : packoffset(c27);\n    float4 _2384_fa_shadow_fwd : packoffset(c28);\n    float4 _2384_fa_shadow_lcfg : packoffset(c29);\n    float4 _2384_fa_vsm_win[12] : packoffset(c30);\n    float4 _2384_fa_vsm_ax : packoffset(c42);\n    float4 _2384_fa_vsm_ay : packoffset(c43);\n    float4 _2384_fa_vsm_az : packoffset(c44);\n    float4 _2384_fa_vsm_sel : packoffset(c45);\n    float4 _2384_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7603_dark : packoffset(c0);\n    float _7603_fa_pad0 : packoffset(c0.y);\n    float _7603_fa_pad1 : packoffset(c0.z);\n    float _7603_fa_pad2 : packoffset(c0.w);\n    float _7603_skyAmount : packoffset(c1);\n    float _7603_fa_pad3 : packoffset(c1.y);\n    float _7603_fa_pad4 : packoffset(c1.z);\n    float _7603_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7680;\n    if (_708_fa_retro_b.z > 0.5f)\n    {\n        _7680 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7680 = uv;\n    }\n    return _7680;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1646 = _708_fa_cl_info.x < 0.0f;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = _708_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = _708_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _708_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = _708_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1685 = float4(world_pos, 1.0f);\n    float _1691 = dot(_708_fa_cl_vpw, _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1713 = float2(dot(_708_fa_cl_vpx, _1685), dot(_708_fa_cl_vpy, _1685)) / _1691.xx;\n    int _1717 = int(_708_fa_cl_grid.x);\n    int _1721 = int(_708_fa_cl_grid.y);\n    int param = (int(_708_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_708_fa_cl_fwd.xyz, world_pos) + _708_fa_cl_fwd.w, _708_fa_cl_grid.w) / _708_fa_cl_grid.w) * _708_fa_cl_grid.z)), 0, int(_708_fa_cl_info.y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5f) + 0.5f) * _708_fa_cl_grid.y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5f) + 0.5f) * _708_fa_cl_grid.x)), 0, _1717 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1797 = fa_cluster_texel(param);\n    return int2(int(_1797.x), int(_1797.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7205 = dot(_708_fa_ct_fwd.xyz, world_pos) + _708_fa_ct_fwd.w;\n    float _7208 = fwidth(_7205);\n    bool _7211 = _708_fa_ct_b.y > 0.5f;\n    bool _7218;\n    if (!_7211)\n    {\n        _7218 = _708_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7218 = _7211;\n    }\n    if (_7218)\n    {\n        fa_rt_slope = min(1.5f * _7208, 0.100000001490116119384765625f * _7205);\n    }\n    fa_cl_ndir = int(_708_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7233 = fa_cluster_lookup(param);\n    fa_cl_slot = _7233.x;\n    fa_cl_local = _7233.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7664 = fa_linear_to_srgb(param);\n        c = _7664;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7672 = fa_srgb_to_linear(param_1);\n            c = _7672;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _515;\n    if (i.front_facing)\n    {\n        _515 = i.world_normal;\n    }\n    else\n    {\n        _515 = -i.world_normal;\n    }\n    float3 _539 = normalize(i.world_tangent.xyz - (_515 * dot(_515, i.world_tangent.xyz)));\n    float3 _567 = normalize(((_539 * m.x) + ((cross(_515, _539) * i.world_tangent.w) * m.y)) + (_515 * m.z));\n    float3 _570;\n    if (i.front_facing)\n    {\n        _570 = _567;\n    }\n    else\n    {\n        _570 = -_567;\n    }\n    return _570;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param = _708_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7826 = fa_tex_fix(param_2, param_3);\n    float4 _11306 = base_t;\n    _11306.x = _7826.x;\n    _11306.y = _7826.y;\n    _11306.z = _7826.z;\n    base_t = _11306;\n    float4 _7840 = (_11306 * _708_fa_base_color) * i.vertex_color;\n    float3 _11008 = i.world_normal;\n    float2 _11031 = 0.0f.xx;\n    if (_708_fa_maps.z > 0.5f)\n    {\n        float param_4 = _708_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7875 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7875 * 2.0f) - 1.0f.xxx;\n        bool _7882 = _708_fa_layers_f.w > 0.5f;\n        bool _7889;\n        if (_7882)\n        {\n            _7889 = _708_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7889 = _7882;\n        }\n        if (_7889)\n        {\n            _11031 = m.xy;\n        }\n        else\n        {\n            float3 _7898 = m;\n            float2 _7900 = _7898.xy * _708_fa_maps.x;\n            float3 _11314 = _7898;\n            _11314.x = _7900.x;\n            _11314.y = _7900.y;\n            m = _11314;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11314;\n            _11008 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_10 = _708_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7930 = fa_tex_fix(param_12, param_13);\n    float4 _11317 = mrt;\n    _11317.x = _7930.x;\n    _11317.y = _7930.y;\n    _11317.z = _7930.z;\n    mrt = _11317;\n    float4 _7960 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_14 = _708_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7960.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7971 = fa_tex_fix(param_16, param_17);\n    float param_18 = _708_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8003 = fa_tex_fix(param_20, param_21);\n    float _11013 = _708_fa_layers_a.x;\n    float _11014 = _708_fa_layers_a.y;\n    float _11017 = _708_fa_layers_a.z;\n    float _11016 = _708_fa_layers_b.w;\n    float _11019 = _708_fa_layers_c.x;\n    if (_708_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_708_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11013 *= _7971.y;\n            _11014 *= _7971.z;\n            _11016 *= _7960.w;\n        }\n        if (_708_fa_layers_c.z > 1.5f)\n        {\n            _11017 *= mrt.x;\n            _11019 *= mrt.w;\n        }\n    }\n    Surface _11058 = { _7840.xyz, _7840.w, _11008, clamp(_708_fa_pbr.x * _7930.z, 0.0f, 1.0f), clamp(_708_fa_pbr.y * _7930.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_708_fa_maps.y * (_7971.x - 1.0f)), _708_fa_emissive.xyz + (_708_fa_model_emissive.xyz * _8003), _11013, _11014, _708_fa_layers_b.xyz, _11016, _11017, _708_fa_layers_a.w, _11019, _708_fa_layers_c.y, _708_fa_layers_d.xyz, _708_fa_tr_a.x, _708_fa_tr_a.y, _708_fa_tr_b.xyz, _708_fa_tr_a.z, _708_fa_layers_e.x, _708_fa_layers_e.y, _708_fa_layers_e.z, _708_fa_layers_f.xyz, _708_fa_layers_e.w, _11031 };\n    return _11058;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1877 = rect.zw - rect.xy;\n    float2 _1881 = _1877 * atlas;\n    float2 _1885 = ddx * _1881;\n    float2 _1889 = ddy * _1881;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1877), clamp(0.5f * log2(max(max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1922 = _708_fa_counts.y < 0.5f;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _708_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    float3 _1935 = ddx(world_pos);\n    float3 _1938 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1942 = fa_cluster_texel(param);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(_708_fa_counts.y + 0.5f);\n    int param_1 = _1956;\n    float4 _1960 = fa_light_texel(param_1);\n    float2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    float4 _1972 = fa_light_texel(param_2);\n    float _1973 = _1972.x;\n    int _1979 = int(_708_fa_counts.w + 0.5f) - 1;\n    int _1983 = int(_1942.z);\n    float3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        float4 _2018 = fa_light_texel(param_4);\n        if (((int(_2018.w + 0.5f) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        float4 _2033 = fa_light_texel(param_5);\n        int param_6 = _2013 + 1;\n        float4 _2038 = fa_light_texel(param_6);\n        int param_7 = _2013 + 2;\n        float4 _2043 = fa_light_texel(param_7);\n        float3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        float3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        float3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5f;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5f;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = clamp(dot(geo_normal, normalize(_2060)) * _2018.z, 0.0f, 1.0f);\n        if (_2101 <= 0.0f)\n        {\n            continue;\n        }\n        float _2121 = (clamp((0.5f - abs(_2065)) * 10.0f, 0.0f, 1.0f) * _2101) * _2018.x;\n        float2 _2129 = float2(_2051 + 0.5f, 0.5f - _2058);\n        float2 _2139 = float2(dot(_2046, _1935), dot(_2053, _1935));\n        float2 _2149 = float2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        float4 _2154 = fa_light_texel(param_8);\n        int param_9 = _2013 + 3;\n        float4 _2159 = fa_light_texel(param_9);\n        int param_10 = _2013 + 4;\n        float4 _2164 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            float4 param_11 = _2159;\n            float2 param_12 = _2129;\n            float2 param_13 = _1963;\n            float2 param_14 = _2139;\n            float2 param_15 = _2149;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1973 > 0.5f) && (_1973 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2200 = fa_dc_to_linear(param_16);\n                float4 _11109 = tx;\n                _11109.x = _2200.x;\n                _11109.y = _2200.y;\n                _11109.z = _2200.z;\n                tx = _11109;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2121 * tex_a) * _2154.w, 0.0f, 1.0f).xxx);\n        if (_2164.z > _2164.x)\n        {\n            float4 param_17 = _2164;\n            float2 param_18 = _2129;\n            float2 param_19 = _1963;\n            float2 param_20 = _2139;\n            float2 param_21 = _2149;\n            float4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1973 > 1.5f)\n            {\n                float3 param_22 = _2244.xyz;\n                float3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            float3 _2263 = (_2248 * 2.0f) - 1.0f.xxx;\n            float2 _2268 = _2263.xy * _2018.y;\n            float3 _2290 = (normalize(_2046) * _2268.x) + (normalize(_2053) * _2268.y);\n            float3 _2293 = normalize(normal);\n            normal = normalize(lerp(_2293, normalize((_2293 * max(_2263.z, 0.0500000007450580596923828125f)) + (_2290 - (_2293 * dot(_2293, _2290)))), clamp(_2121 * (_2174 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8334 = ix < org.x;\n    bool _8343;\n    if (!_8334)\n    {\n        _8343 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8343 = _8334;\n    }\n    bool _8351;\n    if (!_8343)\n    {\n        _8351 = iz < org.y;\n    }\n    else\n    {\n        _8351 = _8343;\n    }\n    bool _8360;\n    if (!_8351)\n    {\n        _8360 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8360 = _8351;\n    }\n    if (_8360)\n    {\n        return 0.0f;\n    }\n    int _8370 = ((ix & 31) * 32) + (iz & 31);\n    int _8375 = base + (_8370 >> 2);\n    float4 _8386 = fa_light_tex.Load(int3(int2(_8375 & 1023, _8375 >> 10), 0));\n    int _8389 = _8370 & 3;\n    float _8393;\n    if (_8389 == 0)\n    {\n        _8393 = _8386.x;\n    }\n    else\n    {\n        float _8401;\n        if (_8389 == 1)\n        {\n            _8401 = _8386.y;\n        }\n        else\n        {\n            float _8409;\n            if (_8389 == 2)\n            {\n                _8409 = _8386.z;\n            }\n            else\n            {\n                _8409 = _8386.w;\n            }\n            _8401 = _8409;\n        }\n        _8393 = _8401;\n    }\n    return float(y < (_8393 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_708_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8439 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8444 = _8439.xz - 0.5f.xx;\n    float2 _8447 = floor(_8444);\n    float2 _8451 = _8444 - _8447;\n    int _8455 = int(_8447.x);\n    int _8459 = int(_8447.y);\n    int _8463 = int(_708_fa_weather3.x);\n    int2 _8471 = int2(int(_708_fa_weather3.y), int(_708_fa_weather3.z));\n    int param = _8455;\n    int param_1 = _8459;\n    float _8479 = _8439.y;\n    float param_2 = _8479;\n    int param_3 = _8463;\n    int2 param_4 = _8471;\n    int _8487 = _8455 + 1;\n    int param_5 = _8487;\n    int param_6 = _8459;\n    float param_7 = _8479;\n    int param_8 = _8463;\n    int2 param_9 = _8471;\n    int _8501 = _8459 + 1;\n    int param_10 = _8455;\n    int param_11 = _8501;\n    float param_12 = _8479;\n    int param_13 = _8463;\n    int2 param_14 = _8471;\n    int param_15 = _8487;\n    int param_16 = _8501;\n    float param_17 = _8479;\n    int param_18 = _8463;\n    int2 param_19 = _8471;\n    float _8531 = _8451.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8531), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8531), _8451.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _708_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8121 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8131 = _8121 + dot(_8121, _8121.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8131.x + _8131.y) * _8131.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8145 = floor(p);\n    float2 _8148 = frac(p);\n    float2 _8156 = (_8148 * _8148) * (3.0f.xx - (_8148 * 2.0f));\n    float2 _8161 = mod(_8145, period.xx);\n    float2 _8168 = mod(_8145 + 1.0f.xx, period.xx);\n    float2 param = _8161;\n    float2 param_1 = float2(_8168.x, _8161.y);\n    float _8180 = _8156.x;\n    float2 param_2 = float2(_8161.x, _8168.y);\n    float2 param_3 = _8168;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8180), lerp(fa_hash21(param_2), fa_hash21(param_3), _8180), _8156.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8223 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8223 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8231 = xz * 3.0f;\n    float2 _8237 = mod(floor(_8231), 3840.0f.xx);\n    float2 param = _8237 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8255 = frac(_8231) - 0.5f.xx;\n    float2 param_1 = _8237 + 3.0f.xx;\n    float2 param_2 = _8237 + 29.0f.xx;\n    float2 _8273 = _8255 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8237 + 17.0f.xx;\n    float _8285 = frac((_708_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8288 = length(_8273);\n    float _8293 = _8288 - (_8285 * 0.3499999940395355224609375f);\n    return (_8273 / max(_8288, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8293 * 70.0f) * (((1.0f - _8285) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8293)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8255.x), abs(_8255.y))))) * _8223);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8547 = clamp(_708_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8547;\n    float _8551 = clamp(_708_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8551;\n    float _8555 = clamp(_708_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8555;\n    if (((_8547 <= 0.0f) && (_8551 <= 0.0f)) && (_8555 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8573 = 1.0f - fa_shelter(param);\n    float _8575 = wet;\n    float _8576 = _8575 * _8573;\n    wet = _8576;\n    float _8578 = snow;\n    float _8579 = _8578 * _8573;\n    snow = _8579;\n    float _8581 = pud;\n    float _8582 = _8581 * _8573;\n    pud = _8582;\n    if (((_8576 <= 0.0f) && (_8579 <= 0.0f)) && (_8582 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8597 = s.normal;\n    float _8601 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8597).y);\n    float _8604 = s.metallic;\n    float _8606 = 1.0f - clamp(_8604, 0.0f, 1.0f);\n    float _8610 = 1.0f - _8601;\n    float _8611 = wet * _8610;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8611) * _8606));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8611);\n    float _8634 = (0.300000011920928955078125f * _8611) * _8606;\n    if (_8634 > s.clearcoat)\n    {\n        s.clearcoat = _8634;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8647;\n    if (pud > 0.0f)\n    {\n        _8647 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8647 = 0.0f;\n    }\n    if (_8647 > 0.0f)\n    {\n        float2 _8665 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8665 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8665 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8699 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8647) * _8610;\n        if (_8699 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8699.xxx);\n            float _8714 = clamp(_708_fa_weather2.x, 0.0f, 1.0f);\n            if (_8714 > 0.0f)\n            {\n                float2 param_5 = _8665;\n                float param_6 = _8714;\n                float param_7 = fa_footprint;\n                float2 _8726 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8726.x, 0.0f, _8726.y) * _8699);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8699));\n            s.metallic *= (1.0f - _8699);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8699);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8699);\n            s.clearcoat = max(s.clearcoat, _8699);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_708_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8601 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8610;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8601);\n    s.clearcoat *= _8610;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8815 = float(3 << rootLevel);\n    float span = _8815;\n    float3 _8821 = floor(rel / _8815.xxx);\n    bool _8824 = any(bool3(_8821.x < 0.0f.xxx.x, _8821.y < 0.0f.xxx.y, _8821.z < 0.0f.xxx.z));\n    bool _8832;\n    if (!_8824)\n    {\n        _8832 = any(bool3(_8821.x >= dims.x, _8821.y >= dims.y, _8821.z >= dims.z));\n    }\n    else\n    {\n        _8832 = _8824;\n    }\n    if (_8832)\n    {\n        return 0;\n    }\n    int _8852 = int((_8821.x + (dims.x * (_8821.y + (dims.y * _8821.z)))) + 0.5f);\n    int param = base + (_8852 / 4);\n    int code = int(fa_light_texel(param)[_8852 & 3]);\n    float3 org = _8821 * span;\n    int _8870 = rootLevel + 2;\n    for (int k = 0; (k < _8870) && (code > 0); k++)\n    {\n        float _8883 = span;\n        float _8884 = _8883 * 0.5f;\n        span = _8884;\n        float3 _8886 = org;\n        float3 _8891 = step(_8886 + _8884.xxx, rel);\n        org = _8886 + (_8891 * _8884);\n        int _8909 = int(((_8891.x + (2.0f * _8891.y)) + (4.0f * _8891.z)) + 0.5f);\n        int param_1 = (base + code) + (_8909 / 4);\n        code = int(fa_light_texel(param_1)[_8909 & 3]);\n    }\n    int _8926;\n    if (code < 0)\n    {\n        _8926 = -code;\n    }\n    else\n    {\n        _8926 = 0;\n    }\n    return _8926;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5497_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5497_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5458 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5461 = _5458.x;\n    float _5463 = _5458.z;\n    float2 e = float2(_5461, _5463);\n    if (_5458.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5463)) * ((_5461 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5461)) * ((_5463 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8941 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8949 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8957 = fa_light_texel(param_2);\n    float _8961 = max(_8941.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8969 = (fa_world_pos - _8941.xyz) / _8961.xxx;\n    int _8976 = region + int(_8957.x + 0.5f);\n    int param_3 = _8976;\n    float3 param_4 = _8969;\n    float3 param_5 = _8949.xyz;\n    int param_6 = int(_8949.w + 0.5f);\n    int _8990 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8990 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9004 = _8969 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9008 = _8976 + _8990;\n    int param_7 = _9008;\n    float4 _9010 = fa_light_texel(param_7);\n    bool _9014 = _9010.x < 0.0f;\n    int _9017;\n    if (_9014)\n    {\n        _9017 = min(int(_9010.y + 0.5f), 8);\n    }\n    else\n    {\n        _9017 = 1;\n    }\n    float _9033 = 0.3257350027561187744140625f * n.y;\n    float _9037 = 0.3257350027561187744140625f * n.z;\n    float _9041 = 0.3257350027561187744140625f * n.x;\n    float _9049 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9056 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9066 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9073 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9087 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9097 = 8 + int(_8957.w);\n    int _9109;\n    float _9266;\n    float _9279;\n    float _9293;\n    for (int i = 0; i < _9017; i++)\n    {\n        if (_9014)\n        {\n            int param_8 = (_9008 + 1) + (i / 4);\n            _9109 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9109 = _8990;\n        }\n        float4 brick = _9010;\n        if (_9014)\n        {\n            int param_9 = _8976 + _9109;\n            brick = fa_light_texel(param_9);\n        }\n        int _9142 = int(brick.x + 0.5f);\n        int _9145 = _9142 & 15;\n        float _9149 = float(1 << _9145);\n        bool _9152 = !_9014;\n        bool _9158;\n        if (_9152)\n        {\n            _9158 = (_9142 & 16) != 0;\n        }\n        else\n        {\n            _9158 = _9152;\n        }\n        bool _9162 = (_9142 & 32) != 0;\n        float3 spot = _8969;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9014)\n        {\n            float3 _9171 = spot;\n            float3 _9180 = clamp(_9171, brick.yzw, brick.yzw + (3.0f * _9149).xxx);\n            float _9187 = 1.0f - (length(_9171 - _9180) / _9149);\n            within = _9187;\n            spot = _9180;\n            if (!(_9187 > 0.0f))\n            {\n                continue;\n            }\n            float _9197 = 1.0f - within;\n            pull = within / max(_9197 * _9197, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8961 * _9149;\n            info.x = float(_9145);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9224 = (spot - brick.yzw) / _9149.xxx;\n        float3 _9227 = floor(_9224);\n        float3 _9229 = clamp(_9227, 0.0f.xxx, 2.0f.xxx);\n        float3 _9234 = clamp(_9224 - _9229, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9097; k++)\n        {\n            float _9252 = float(k & 1);\n            float _9256 = float((k >> 1) & 1);\n            float _9260 = float((k >> 2) & 1);\n            if (_9252 > 0.5f)\n            {\n                _9266 = _9234.x;\n            }\n            else\n            {\n                _9266 = 1.0f - _9234.x;\n            }\n            if (_9256 > 0.5f)\n            {\n                _9279 = _9234.y;\n            }\n            else\n            {\n                _9279 = 1.0f - _9234.y;\n            }\n            if (_9260 > 0.5f)\n            {\n                _9293 = _9234.z;\n            }\n            else\n            {\n                _9293 = 1.0f - _9234.z;\n            }\n            float w = (_9266 * _9279) * _9293;\n            float3 _9307 = _9229 + float3(_9252, _9256, _9260);\n            int _9320 = int(((_9307.x + (4.0f * _9307.y)) + (16.0f * _9307.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8976 + _9109) + 1) + (_9320 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9340 = int(blocks[_9320 & 3]);\n            if (_9340 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9340 < 0))\n            {\n                continue;\n            }\n            float2 _9368 = float2(float(_9340 % 102) * 10.0f, 1024.0f + (float(_9340 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9162)\n            {\n                float2 param_11 = _9368 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9394 = ((_9004 - (brick.yzw + (_9307 * _9149))) * _8961) - moved;\n            float _9397 = length(_9394);\n            if (_9397 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9406 = _9394 / _9397.xxx;\n                float _9413 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9406, n)) * 0.5f);\n                w *= (_9413 * _9413);\n                if (!_9158)\n                {\n                    float3 param_12 = _9406;\n                    float2 param_13 = (_9368 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9434 = fa_gi_fetch(param_13);\n                    float _9441 = min(_9397 / _8957.y, 1.0f);\n                    float _9444 = _9434.x;\n                    if (_9441 > _9444)\n                    {\n                        float _9457 = max(_9434.y - (_9444 * _9444), 0.0f);\n                        float _9462 = _9441 - _9444;\n                        float _9471 = _9457 / max(_9457 + (_9462 * _9462), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9471 * _9471) * _9471);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9368 + float2(0.5f, 10.5f);\n            float4 _9492 = fa_gi_fetch(param_14);\n            float2 param_15 = _9368 + float2(1.5f, 10.5f);\n            float4 _9498 = fa_gi_fetch(param_15);\n            float2 param_16 = _9368 + float2(2.5f, 10.5f);\n            float4 _9504 = fa_gi_fetch(param_16);\n            float2 param_17 = _9368 + float2(3.5f, 10.5f);\n            float4 _9510 = fa_gi_fetch(param_17);\n            float2 param_18 = _9368 + float2(4.5f, 10.5f);\n            float4 _9516 = fa_gi_fetch(param_18);\n            float2 param_19 = _9368 + float2(5.5f, 10.5f);\n            float4 _9522 = fa_gi_fetch(param_19);\n            float2 param_20 = _9368 + float2(6.5f, 10.5f);\n            here += ((((((((((_9492.xyz * 0.2820948064327239990234375f) + (float3(_9492.w, _9498.xy) * _9033)) + (float3(_9498.zw, _9504.x) * _9037)) + (_9504.yzw * _9041)) + (_9510.xyz * _9049)) + (float3(_9510.w, _9516.xy) * _9056)) + (float3(_9516.zw, _9522.x) * _9066)) + (_9522.yzw * _9073)) + (fa_gi_fetch(param_20).xyz * _9087)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9614 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9614 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9614 / total));\n        weights += _9614;\n        if (_9152 || (_9614 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9227, 1.0f.xxx), 2.0f);\n        }\n        if (_9014 && (_9614 > strongest))\n        {\n            strongest = _9614;\n            spacing = _8961 * _9149;\n            info.x = float(_9145);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8957.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9688 = !moving;\n    bool _9695;\n    if (_9688)\n    {\n        _9695 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9695 = _9688;\n    }\n    if (_9695)\n    {\n        return;\n    }\n    float4 _9700 = slot;\n    float _9702 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9700;\n    spacing = _9702;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9711 = left * layer.w;\n    bool _9714 = !(left > 0.001000000047497451305389404296875f);\n    bool _9721;\n    if (!_9714)\n    {\n        _9721 = !(_9711 > 0.0f);\n    }\n    else\n    {\n        _9721 = _9714;\n    }\n    if (_9721)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9711);\n    left -= _9711;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9739 = int(_708_fa_pv.x + 0.5f);\n    int _9744 = int(_708_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9744) && (i < 8); i++)\n    {\n        int param = _9739;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9786 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _9786;\n        if (!(_9786.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9744 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _11416;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_708_fa_cl_info.x) + int(_708_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_708_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7135;\n    if (fa_lm.z > 0.5f)\n    {\n        _7135 = 0.0f;\n    }\n    else\n    {\n        _7135 = (1.0f - clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7151 = _708_fa_gi_px.y > 0.5f;\n    if ((_7135 >= 1.0f) && (!_7151))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7166 = fa_light_texel(param_1);\n    bool _7181;\n    if (_7151)\n    {\n        _7181 = (int(_7166.y + 0.5f) & (int(_708_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7181 = _7151;\n    }\n    if (_7181)\n    {\n        return 0.0f;\n    }\n    bool _7186 = _7135 < 1.0f;\n    bool _7192;\n    if (_7186)\n    {\n        _7192 = _7166.w > 0.5f;\n    }\n    else\n    {\n        _7192 = _7186;\n    }\n    return _7192 ? _7135 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _875 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _888 = (c - (ru * hx)) - p;\n        float3 _894 = ru * (2.0f * hx);\n        float _900 = max(dot(_894, _894), 9.9999999392252902907785028219223e-09f);\n        float _904 = dot(_888, _894);\n        float t = clamp((-_904) / _900, 0.0f, 1.0f);\n        if (_875)\n        {\n            float _919 = dot(r, _894);\n            float _925 = _900 - (_919 * _919);\n            if (abs(_925) > (9.9999997473787516355514526367188e-06f * _900))\n            {\n                t = clamp(((dot(r, _888) * _919) - _904) / _925, 0.0f, 1.0f);\n            }\n        }\n        return (p + _888) + (_894 * t);\n    }\n    float3 q = p;\n    float _957 = dot(r, axis);\n    bool _965;\n    if (_875)\n    {\n        _965 = abs(_957) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _965 = _875;\n    }\n    if (_965)\n    {\n        float _975 = dot(c - p, axis) / _957;\n        if (_975 > 0.0f)\n        {\n            q = p + (r * _975);\n        }\n    }\n    float3 _988 = q - c;\n    float2 xy = float2(dot(_988, ru), dot(_988, uu));\n    if (shape > 0.5f)\n    {\n        float _1003 = length(xy);\n        if (_1003 > hx)\n        {\n            xy *= (hx / _1003);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _756_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _756_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _794 = dot(d, right);\n    float _798 = dot(d, up);\n    float _809;\n    if (((_794 * _794) + (_798 * _798)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _809 = atan2(_798, _794) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _809 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_809 - floor(_809)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _582 = abs(d);\n    float _584 = _582.x;\n    float _586 = _582.y;\n    bool _587 = _584 >= _586;\n    bool _595;\n    if (_587)\n    {\n        _595 = _584 >= _582.z;\n    }\n    else\n    {\n        _595 = _587;\n    }\n    int _596;\n    if (_595)\n    {\n        _596 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _609;\n        if (_586 >= _582.z)\n        {\n            _609 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _609 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _596 = _609;\n    }\n    return _596;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1041 = fa_light_base(param);\n    bool _1045 = _708_fa_ambient.w > 4.5f;\n    int param_1 = _1041;\n    float4 _1049 = fa_light_texel(param_1);\n    int param_2 = _1041 + 1;\n    float4 _1054 = fa_light_texel(param_2);\n    float _1057 = _1054.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1067 = _1045 && (_1057 > 2.5f);\n    fa_light_is_area = _1067;\n    bool _1069 = _1057 < 0.5f;\n    float3 l;\n    if (_1069)\n    {\n        l = normalize(_1049.xyz);\n        if (_1045)\n        {\n            int param_3 = _1041 + 6;\n            float4 _1083 = fa_light_texel(param_3);\n            if (_1083.z > 0.5f)\n            {\n                int param_4 = _1041 + 4;\n                float4 _1093 = fa_light_texel(param_4);\n                int param_5 = _1041 + 5;\n                float4 _1098 = fa_light_texel(param_5);\n                float2 param_6 = _1083.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1093.xyz) * _1093.w, (-dot(world_pos, _1098.xyz)) * _1098.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1128 = _1049.xyz;\n        float3 _1130 = _1128 - world_pos;\n        float3 to_light = _1130;\n        float _1133 = length(_1130);\n        float reach = _1133;\n        bool front = true;\n        if (_1067)\n        {\n            int param_8 = _1041 + 7;\n            reach = max(_1133 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1041 + 4;\n            float4 _1157 = fa_light_texel(param_9);\n            int param_10 = _1041 + 5;\n            float4 _1162 = fa_light_texel(param_10);\n            int param_11 = _1041 + 6;\n            float4 _1167 = fa_light_texel(param_11);\n            float _1168 = _1167.w;\n            int param_12 = _1041 + 2;\n            float3 _1175 = normalize(fa_light_texel(param_12).xyz);\n            bool _1177 = _1168 > 1.5f;\n            bool _1185;\n            if (!_1177)\n            {\n                _1185 = dot(_1175, to_light) < 0.0f;\n            }\n            else\n            {\n                _1185 = _1177;\n            }\n            front = _1185;\n            float3 r = 0.0f.xxx;\n            bool _1191 = _708_fa_stereo_px.x > 0.0f;\n            bool _1202;\n            if (_1191)\n            {\n                _1202 = gl_FragCoord.x >= _708_fa_stereo_px.x;\n            }\n            else\n            {\n                _1202 = _1191;\n            }\n            float4 _1203;\n            if (_1202)\n            {\n                _1203 = _708_fa_camera_pos_r;\n            }\n            else\n            {\n                _1203 = _708_fa_camera_pos;\n            }\n            float3 _1216 = _1203.xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5f;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-normalize(_1216), normalize(n));\n            }\n            float3 param_13 = _1128;\n            float3 param_14 = _1175;\n            float3 param_15 = _1157.xyz;\n            float3 param_16 = _1162.xyz;\n            float param_17 = _1157.w;\n            float param_18 = _1162.w;\n            float param_19 = _1168;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / max(_1264, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1278 = reach / max(_1049.w, 0.001000000047497451305389404296875f);\n        float _1284 = clamp(1.0f - (_1278 * _1278), 0.0f, 1.0f);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0f;\n        }\n        atten = _1286;\n        bool _1297 = _1057 < 2.5f;\n        if ((_1057 > 1.5f) && _1297)\n        {\n            int param_22 = _1041 + 2;\n            float4 _1305 = fa_light_texel(param_22);\n            float _1315 = _1305.w;\n            int param_23 = _1041 + 3;\n            float4 _1320 = fa_light_texel(param_23);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5f)\n            {\n                cos_inner = lerp(_1315, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, normalize(_1305.xyz)));\n        }\n        if (_1045 && (_1057 < 1.5f))\n        {\n            int param_24 = _1041 + 6;\n            float4 _1345 = fa_light_texel(param_24);\n            if (_1345.z > 0.5f)\n            {\n                float3 _1353 = -to_light;\n                int param_25 = _1041 + 4;\n                int param_26 = _1041 + 5;\n                float3 _1367 = fa_light_texel(param_25).xyz;\n                float3 _1371 = fa_light_texel(param_26).xyz;\n                float3 _1380 = float3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                float3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1411 = float2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1415 = _1384 / 3;\n                float2 param_31 = _1345.xy + (float2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1411.x), 0.5f - (0.5f * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1041 + 7;\n            float4 _1445 = fa_light_texel(param_33);\n            if (_1445.z > 0.5f)\n            {\n                int param_34 = _1041 + 2;\n                int param_35 = _1041 + 4;\n                int param_36 = _1041 + 5;\n                float2 param_37 = _1445.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1045 && _1297)\n            {\n                int param_42 = _1041 + 6;\n                float4 _1492 = fa_light_texel(param_42);\n                int param_43 = _1041 + 7;\n                float4 _1497 = fa_light_texel(param_43);\n                bool _1500 = _1492.z > 0.5f;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5f;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1041 + 2;\n                    float4 _1514 = fa_light_texel(param_44);\n                    float3 _1518 = normalize(_1514.xyz);\n                    int param_45 = _1041 + 4;\n                    float4 _1523 = fa_light_texel(param_45);\n                    int param_46 = _1041 + 5;\n                    float4 _1528 = fa_light_texel(param_46);\n                    if (_1500)\n                    {\n                        float3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5f / max(dot(_1536, _1518) * (sqrt(max(1.0f - (_1543 * _1543), 0.0f)) / max(_1543, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1492.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1536, _1523.xyz) * _1559), 0.5f - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1497.z > 0.5f)\n                    {\n                        float2 param_49 = _1497.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1518;\n                        float3 param_52 = _1523.xyz;\n                        float3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10779 = _1054.xyz * atten;\n    if (_1045)\n    {\n        _10779 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1069)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1057 > 1.5f) && (_1057 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10790 = { l, _10779, atten, 1.0f, dist, _1628 };\n    return _10790;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7487 = n < 0;\n    bool _7494;\n    if (!_7487)\n    {\n        _7494 = n >= fa_light_count();\n    }\n    else\n    {\n        _7494 = _7487;\n    }\n    if (_7494)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7502 = fa_cl_light(param);\n    int param_1 = _7502;\n    float _7506 = fa_baked_keep(param_1);\n    if (_7506 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7502;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7522 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _10996 = { _7522.direction, _7522.color * _7506, _7522.attenuation * _7506, _7522.shadow, _7522._distance, _7522.type };\n    return _10996;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5023 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5030 = fa_screen_tex.Load(int3(_5023, 0));\n    bool _5033 = _5030.w > 0.5f;\n    bool _5043;\n    if (_5033)\n    {\n        _5043 = abs(d - _5030.x) <= tol;\n    }\n    else\n    {\n        _5043 = _5033;\n    }\n    if (_5043)\n    {\n        best = min(best, mod(floor(_5030.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5023;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3219 = int(face.y + 0.5f);\n    int _3230 = 32 >> _3219;\n    int _3233 = 32 >> ((want < _3219) ? _3219 : want);\n    int n = _3233;\n    float2 _3245 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3257 = int2(clamp(floor(_3245 * float(_3233)), 0.0f.xx, float(_3233 - 1).xx));\n    int2 page = _3257;\n    int _3275 = (((((_3230 * _3230) - (_3233 * _3233)) * 4) / 3) + (_3257.y * _3233)) + _3257.x;\n    int param = int(face.x + 0.5f) + (_3275 >> 2);\n    float4 _3285 = fa_light_texel(param);\n    int _3288 = _3275 & 3;\n    float _3292;\n    if (_3288 == 0)\n    {\n        _3292 = _3285.x;\n    }\n    else\n    {\n        float _3300;\n        if (_3288 == 1)\n        {\n            _3300 = _3285.y;\n        }\n        else\n        {\n            float _3308;\n            if (_3288 == 2)\n            {\n                _3308 = _3285.z;\n            }\n            else\n            {\n                _3308 = _3285.w;\n            }\n            _3300 = _3308;\n        }\n        _3292 = _3300;\n    }\n    if (_3292 < 0.5f)\n    {\n        return -1;\n    }\n    int _3327 = int(_3292 + 0.5f);\n    int _3331 = (_3327 >> 14) & 15;\n    int _3333 = 32 >> _3331;\n    n = _3333;\n    float _3336 = float(_3333);\n    page = int2(clamp(floor(_3245 * _3336), 0.0f.xx, float(_3333 - 1).xx));\n    int _3348 = (_3327 & 16383) - 1;\n    int _3353 = int(_2384_fa_vsm_az.w + 0.5f);\n    float _3364 = ((2.0f * face.z) * q.z) / (_3336 * 128.0f);\n    float _3369;\n    if (biases.y > 0.0f)\n    {\n        _3369 = biases.y;\n    }\n    else\n    {\n        _3369 = 1.5f * _3364;\n    }\n    float3 _3383 = q + (dq * _3369);\n    float _3391 = _3383.z;\n    int _3411 = _3348 / _3353;\n    float2 _3421 = float2(float(_3348 - (_3411 * _3353)), float(_3411)) * 136.0f;\n    uv = ((_3421 + 4.0f.xx) + clamp(((((_3383.xy / ((2.0f * face.z) * max(_3391, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2384_fa_vsm_atlas.xy;\n    rect = float4((_3421 + 0.5f.xx) / _2384_fa_vsm_atlas.xy, (_3421 + 135.5f.xx) / _2384_fa_vsm_atlas.xy);\n    float _3451;\n    if (biases.x > 0.0f)\n    {\n        _3451 = biases.x;\n    }\n    else\n    {\n        _3451 = 1.5f * _3364;\n    }\n    z = float4(_3391 - (_3451 * (1.0f + (0.5f * biases.z))), _3364, (_3364 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3327 >> 18);\n    return _3331;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2431 = fa_shadow_depth(param, param_1);\n    float _2435;\n    if (conv.x < 0.5f)\n    {\n        _2435 = _2431;\n    }\n    else\n    {\n        _2435 = (conv.y * conv.z) / (conv.z - (_2431 * (conv.z - conv.y)));\n    }\n    return _2435;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2333;\n    if (gl_FragCoord.x >= _708_fa_stereo_px.x)\n    {\n        _2333 = _708_fa_stereo_px.x;\n    }\n    else\n    {\n        _2333 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2333, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2481 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2487 = float2(cos(_2481), sin(_2481));\n    float2 dir = _2487;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2496;\n        if (k < 0.0f)\n        {\n            _2496 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2496 = k;\n        }\n        float _2519 = clamp((_2496 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2537 = sqrt((float(i) + 0.5f) * 0.0625f) * _2519;\n            float2 param_3 = uv + (dir * (_2384_fa_shadow_bias.zw * _2537));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2551 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2551 < (zr - (_2537 * plane)))\n            {\n                sum += _2551;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2579 = sum / cnt;\n        float _2589;\n        if (k < 0.0f)\n        {\n            _2589 = (-k) / max(_2579, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2589 = k;\n        }\n        fa_shadow_want = ((max(zr - _2579, 0.0f) * unit) * _2589) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2487;\n    }\n    float lit = 0.0f;\n    int _2623 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2623; i_1++)\n    {\n        float _2642 = sqrt((float(i_1) + 0.5f) / float(_2623)) * radius;\n        float2 param_7 = uv + (dir * (_2384_fa_shadow_bias.zw * _2642));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2642 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2623);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3485 = _708_fa_pbr.z < 0.5f;\n    bool _3492;\n    if (!_3485)\n    {\n        _3492 = _2384_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3492 = _3485;\n    }\n    if (_3492)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2384_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3505 = fa_light_texel(param);\n    float _3506 = _3505.x;\n    if (_3506 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3515 = int(_3506 + 0.5f);\n    int param_1 = _3515;\n    float4 _3519 = fa_light_texel(param_1);\n    int param_2 = _3515 + 1;\n    float4 _3524 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3527 = _3519.y;\n    if (_3527 > 0.0f)\n    {\n        float _3544 = 1.0f - smoothstep(0.75f * _3527, _3527, length(world - _2384_fa_shadow_eye.xyz));\n        fade = _3544;\n        if (_3544 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3552 = _3519.x;\n    bool _3553 = _3552 > 2.5f;\n    int face = 0;\n    bool _3557 = _3552 > 3.5f;\n    bool _3569;\n    if (!_3557)\n    {\n        bool _3562 = !_3553;\n        bool _3568;\n        if (_3562)\n        {\n            _3568 = _3552 > 1.5f;\n        }\n        else\n        {\n            _3568 = _3562;\n        }\n        _3569 = _3568;\n    }\n    else\n    {\n        _3569 = _3557;\n    }\n    if (_3569)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3583 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3589 = sqrt(1.0f - (_3583 * _3583));\n    int _3594 = int(_3519.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3553)\n    {\n        int param_4 = _3515 + 2;\n        float4 _3613 = fa_light_texel(param_4);\n        int param_5 = (_3515 + 3) + face;\n        float4 _3620 = fa_light_texel(param_5);\n        if (_3620.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3631 = world - lpos;\n        float3 axis;\n        if (_3557)\n        {\n            int param_6 = face;\n            float3 param_7 = _3631;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3589;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3515 + 4;\n            float3 _3661 = fa_light_texel(param_12).xyz;\n            int param_13 = _3515 + 5;\n            float3 _3667 = fa_light_texel(param_13).xyz;\n            int param_14 = _3515 + 6;\n            float3 _3673 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3631, _3661), dot(_3631, _3667), dot(_3631, _3673));\n            float3 _3693 = float3(dot(n, _3661), dot(n, _3667), dot(n, _3673));\n            axis = _3693;\n            dq = _3693 * _3589;\n        }\n        planes = _3613.xy;\n        bool _3703 = q.z < _3613.x;\n        bool _3712;\n        if (!_3703)\n        {\n            _3712 = q.z > planes.y;\n        }\n        else\n        {\n            _3712 = _3703;\n        }\n        bool _3725;\n        if (!_3712)\n        {\n            _3725 = abs(q.x) > (_3613.w * q.z);\n        }\n        else\n        {\n            _3725 = _3712;\n        }\n        bool _3738;\n        if (!_3725)\n        {\n            _3738 = abs(q.y) > (_3613.w * q.z);\n        }\n        else\n        {\n            _3738 = _3725;\n        }\n        if (_3738)\n        {\n            return 1.0f;\n        }\n        float _3745 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3524.xy, min(sqrt(1.0f - (_3745 * _3745)) / max(abs(dot(n, _3631)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3620.xy, _3613.w, 0.0f);\n        int _3818 = clamp(int(floor(log2(max(max((_2384_fa_vsm_sel.x * dot(world - _2384_fa_shadow_eye.xyz, _2384_fa_shadow_fwd.xyz)) + _2384_fa_vsm_sel.y, 0.0f) / max(_3613.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3524.z)), int(_3620.z + 0.5f), 5);\n        own = _3818;\n        bool _3823 = (_3594 == 2) && (_3818 < 5);\n        wide = _3823;\n        tries = _3823 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3832 = (_3515 + 2) + (face * 6);\n        int param_15 = _3832;\n        int param_16 = _3832 + 1;\n        int param_17 = _3832 + 3;\n        float4 _3846 = fa_light_texel(param_17);\n        int param_18 = _3832 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3832 + 5;\n        float4 _3855 = fa_light_texel(param_19);\n        float _3867 = _3855.x * max(dot(_3846, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3884 = clamp(dot(n, _3846.xyz), -1.0f, 1.0f);\n        float _3903 = min(sqrt(1.0f - (_3884 * _3884)) / max(abs(dot(n, world - lpos)) / max(dot(_3846, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3906 = _3524.y;\n        float _3908;\n        if (_3906 > 0.0f)\n        {\n            _3908 = _3906;\n        }\n        else\n        {\n            _3908 = 1.5f * _3867;\n        }\n        float4 _3928 = float4(world + (n * (_3908 * _3589)), 1.0f);\n        float _3932 = dot(_3846, _3928);\n        if (_3932 < _3855.y)\n        {\n            return 1.0f;\n        }\n        float2 _3949 = float2(dot(fa_light_texel(param_15), _3928), dot(fa_light_texel(param_16), _3928)) / _3932.xx;\n        uv = _3949;\n        bool _3954 = _3949.x < rect.x;\n        bool _3963;\n        if (!_3954)\n        {\n            _3963 = uv.x > rect.z;\n        }\n        else\n        {\n            _3963 = _3954;\n        }\n        bool _3972;\n        if (!_3963)\n        {\n            _3972 = uv.y < rect.y;\n        }\n        else\n        {\n            _3972 = _3963;\n        }\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = uv.y > rect.w;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        if (_3981)\n        {\n            return 1.0f;\n        }\n        float _3987 = _3524.x;\n        float _3989;\n        if (_3987 > 0.0f)\n        {\n            _3989 = _3987;\n        }\n        else\n        {\n            _3989 = 1.5f * _3867;\n        }\n        z = float4(_3932 - (_3989 * (1.0f + (0.5f * _3903))), _3867, (_3867 * min(_3903, 3.0f)) * 0.5f, 0.0f);\n        planes = _3855.yz;\n    }\n    float s = -1.0f;\n    int _4029;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4061;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3553)\n        {\n            if (wide)\n            {\n                _4029 = min((own + 2), 5);\n            }\n            else\n            {\n                _4029 = own;\n            }\n            int param_20 = _4029;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4050 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4050;\n            if (_4050 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4061 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4061 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3594;\n        float param_37 = _3519.w;\n        float param_38 = _4061;\n        float _4104 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4104 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4104;\n        if (_3553)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4124;\n    if (s < 0.0f)\n    {\n        _4124 = 1.0f;\n    }\n    else\n    {\n        _4124 = lerp(1.0f, s, fade);\n    }\n    return _4124;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5063 = _708_fa_ct_b.w > 0.5f;\n    bool _5069;\n    if (_5063)\n    {\n        _5069 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5069 = _5063;\n    }\n    bool _5075;\n    if (_5069)\n    {\n        _5075 = _2384_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5075 = _5069;\n    }\n    if (_5075)\n    {\n        int param = (int(_2384_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5087 = fa_light_texel(param);\n        float _5088 = _5087.z;\n        if (_5088 > 0.5f)\n        {\n            traced = true;\n            float _5101 = dot(_708_fa_ct_fwd.xyz, world) + _708_fa_ct_fwd.w;\n            float _5106 = fa_rt_slope;\n            float _5107 = ((0.00200000009499490261077880859375f * _5101) + 0.00999999977648258209228515625f) + _5106;\n            float4 _5113 = float4(world, 1.0f);\n            float _5118 = dot(_708_fa_ct_vpw, _5113);\n            if (_5118 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5135 = float2(dot(_708_fa_ct_vpx, _5113), dot(_708_fa_ct_vpy, _5113)) / _5118.xx;\n                float _5140 = (_5135.x * 0.5f) + 0.5f;\n                float _5144;\n                if (_708_fa_ct_a.y > 0.5f)\n                {\n                    _5144 = (_5135.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5144 = 0.5f - (_5135.y * 0.5f);\n                }\n                bool _5160 = _5140 >= 0.0f;\n                bool _5166;\n                if (_5160)\n                {\n                    _5166 = _5140 < 1.0f;\n                }\n                else\n                {\n                    _5166 = _5160;\n                }\n                bool _5172;\n                if (_5166)\n                {\n                    _5172 = _5144 >= 0.0f;\n                }\n                else\n                {\n                    _5172 = _5166;\n                }\n                bool _5178;\n                if (_5172)\n                {\n                    _5178 = _5144 < 1.0f;\n                }\n                else\n                {\n                    _5178 = _5172;\n                }\n                if (_5178)\n                {\n                    int2 _5185 = int2(_708_fa_ct_a.zw);\n                    int2 _5196 = clamp(int2(float2(_5140, _5144) * _708_fa_ct_a.zw), int2(0, 0), _5185 - int2(1, 1));\n                    bool _5199 = _5088 < 1.5f;\n                    float _5200;\n                    if (_5199)\n                    {\n                        _5200 = 1.0f;\n                    }\n                    else\n                    {\n                        _5200 = (_5088 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5214 = fa_screen_tex.Load(int3(_5196, 0));\n                    bool _5217 = _5214.w > 0.5f;\n                    bool _5227;\n                    if (_5217)\n                    {\n                        _5227 = abs(_5101 - _5214.x) <= _5107;\n                    }\n                    else\n                    {\n                        _5227 = _5217;\n                    }\n                    if (_5227)\n                    {\n                        best = mod(floor(_5214.z / _5200), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5196;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5196 + int2(-1, -1);\n                        int2 param_2 = _5185;\n                        float param_3 = _5101;\n                        float param_4 = _5107;\n                        float param_5 = _5200;\n                        float param_6 = best;\n                        float _5252 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5252;\n                        int2 param_7 = _5196 + int2(0, -1);\n                        int2 param_8 = _5185;\n                        float param_9 = _5101;\n                        float param_10 = _5107;\n                        float param_11 = _5200;\n                        float param_12 = _5252;\n                        float _5267 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5267;\n                        int2 param_13 = _5196 + int2(1, -1);\n                        int2 param_14 = _5185;\n                        float param_15 = _5101;\n                        float param_16 = _5107;\n                        float param_17 = _5200;\n                        float param_18 = _5267;\n                        float _5282 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5282;\n                        int2 param_19 = _5196 + int2(-1, 0);\n                        int2 param_20 = _5185;\n                        float param_21 = _5101;\n                        float param_22 = _5107;\n                        float param_23 = _5200;\n                        float param_24 = _5282;\n                        float _5297 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5297;\n                        int2 param_25 = _5196 + int2(1, 0);\n                        int2 param_26 = _5185;\n                        float param_27 = _5101;\n                        float param_28 = _5107;\n                        float param_29 = _5200;\n                        float param_30 = _5297;\n                        float _5312 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5312;\n                        int2 param_31 = _5196 + int2(-1, 1);\n                        int2 param_32 = _5185;\n                        float param_33 = _5101;\n                        float param_34 = _5107;\n                        float param_35 = _5200;\n                        float param_36 = _5312;\n                        float _5327 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5327;\n                        int2 param_37 = _5196 + int2(0, 1);\n                        int2 param_38 = _5185;\n                        float param_39 = _5101;\n                        float param_40 = _5107;\n                        float param_41 = _5200;\n                        float param_42 = _5327;\n                        float _5342 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5342;\n                        int2 param_43 = _5196 + int2(1, 1);\n                        int2 param_44 = _5185;\n                        float param_45 = _5101;\n                        float param_46 = _5107;\n                        float param_47 = _5200;\n                        float param_48 = _5342;\n                        float _5357 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5357;\n                    }\n                    if ((_708_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5376 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5185.x, 0), 0));\n                        float _5380;\n                        if (_5199)\n                        {\n                            _5380 = _5376.y;\n                        }\n                        else\n                        {\n                            float _5388;\n                            if (_5088 < 2.5f)\n                            {\n                                _5388 = _5376.z;\n                            }\n                            else\n                            {\n                                _5388 = _5376.w;\n                            }\n                            _5380 = _5388;\n                        }\n                        if (_5380 < 16777214.0f)\n                        {\n                            float param_49 = _5380;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5407 = !traced;\n    bool _5414;\n    if (!_5407)\n    {\n        _5414 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5414 = _5407;\n    }\n    if (_5414)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5427 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5427;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2372;\n    if (i == 0)\n    {\n        _2372 = _2384_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2390;\n        if (i == 1)\n        {\n            _2390 = _2384_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2398;\n            if (i == 2)\n            {\n                _2398 = _2384_fa_shadow_split.z;\n            }\n            else\n            {\n                _2398 = _2384_fa_shadow_split.w;\n            }\n            _2390 = _2398;\n        }\n        _2372 = _2390;\n    }\n    return _2372;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2688 = max(_2384_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2693 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2699 = sqrt(1.0f - (_2693 * _2693));\n    float _2707 = min(_2699 / max(_2693, 0.20000000298023223876953125f), 4.0f);\n    float _2712;\n    if (_2384_fa_shadow_bias.y > 0.0f)\n    {\n        _2712 = _2384_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2712 = 1.5f * _2384_fa_shadow_info[ci].x;\n    }\n    float4 _2737 = mul(float4(world + (n * (_2712 * _2699)), 1.0f), _2384_fa_shadow_mat[ci]);\n    rect = _2384_fa_shadow_rect[ci];\n    uv = _2737.xy;\n    z = 0.0f.xxxx;\n    float _2745 = _2737.x;\n    bool _2748 = _2745 < rect.x;\n    bool _2757;\n    if (!_2748)\n    {\n        _2757 = _2745 > rect.z;\n    }\n    else\n    {\n        _2757 = _2748;\n    }\n    bool _2766;\n    if (!_2757)\n    {\n        _2766 = _2737.y < rect.y;\n    }\n    else\n    {\n        _2766 = _2757;\n    }\n    bool _2775;\n    if (!_2766)\n    {\n        _2775 = _2737.y > rect.w;\n    }\n    else\n    {\n        _2775 = _2766;\n    }\n    bool _2782;\n    if (!_2775)\n    {\n        _2782 = _2737.z > 1.0f;\n    }\n    else\n    {\n        _2782 = _2775;\n    }\n    if (_2782)\n    {\n        return false;\n    }\n    float _2791;\n    if (_2384_fa_shadow_bias.x > 0.0f)\n    {\n        _2791 = _2384_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2791 = 1.5f * _2384_fa_shadow_info[ci].x;\n    }\n    z = float4(_2737.z - ((_2791 * (1.0f + (0.5f * _2707))) / _2688), _2384_fa_shadow_info[ci].x, _2688, ((_2384_fa_shadow_info[ci].x * min(_2707, 3.0f)) * 0.5f) / _2688);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2384_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2841 = fa_vsm_texel(param);\n    int _2844 = entry & 3;\n    float _2847;\n    if (_2844 == 0)\n    {\n        _2847 = _2841.x;\n    }\n    else\n    {\n        float _2855;\n        if (_2844 == 1)\n        {\n            _2855 = _2841.y;\n        }\n        else\n        {\n            float _2863;\n            if (_2844 == 2)\n            {\n                _2863 = _2841.z;\n            }\n            else\n            {\n                _2863 = _2841.w;\n            }\n            _2855 = _2863;\n        }\n        _2847 = _2855;\n    }\n    return _2847;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2890 = 0.125f * exp2(float(level));\n    float _2896 = exp2(float(got - level));\n    float _2919 = _2890 * _2896;\n    return float4(_2384_fa_vsm_win[got].xy + (floor((page + floor(((_2384_fa_vsm_win[level].xy - _2384_fa_vsm_win[got].xy) / _2890.xx) + 0.5f.xx)) / _2896.xx) * _2919), _2919, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2938 = 0.125f * exp2(float(level));\n    float2 _2947 = floor((at - _2384_fa_vsm_win[level].xy) / _2938.xx);\n    float _2949 = _2947.x;\n    bool _2950 = _2949 < 0.0f;\n    bool _2957;\n    if (!_2950)\n    {\n        _2957 = _2947.y < 0.0f;\n    }\n    else\n    {\n        _2957 = _2950;\n    }\n    bool _2964;\n    if (!_2957)\n    {\n        _2964 = _2949 >= 64.0f;\n    }\n    else\n    {\n        _2964 = _2957;\n    }\n    bool _2971;\n    if (!_2964)\n    {\n        _2971 = _2947.y >= 64.0f;\n    }\n    else\n    {\n        _2971 = _2964;\n    }\n    if (_2971)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2987 = (int2(_2384_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2947)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2987.y * 64) + _2987.x;\n    float _2999 = fa_vsm_entry(param, param_1);\n    if (_2999 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3011 = (int(_2999 + 0.5f) >> 14) & 15;\n    if (_3011 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3011;\n        float2 param_4 = _2947;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2999);\n    }\n    return float4(_2384_fa_vsm_win[level].xy + (_2947 * _2938), _2938, _2999);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3048 = int(found.w + 0.5f);\n    int _3056 = (_3048 & 16383) - 1;\n    int _3062 = int(_2384_fa_vsm_az.w + 0.5f);\n    float _3066 = found.z * 0.0078125f;\n    float _3071;\n    if (_2384_fa_shadow_bias.y > 0.0f)\n    {\n        _3071 = _2384_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3071 = found.z * 0.01171875f;\n    }\n    float _3084 = _3071 * b.z;\n    int _3110 = _3056 / _3062;\n    float2 _3121 = float2(float(_3056 - (_3110 * _3062)), float(_3110)) * 136.0f;\n    uv = ((_3121 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3084)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2384_fa_vsm_atlas.xy;\n    rect = float4((_3121 + 0.5f.xx) / _2384_fa_vsm_atlas.xy, (_3121 + 135.5f.xx) / _2384_fa_vsm_atlas.xy);\n    float _3155 = max(_2384_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3160;\n    if (_2384_fa_shadow_bias.x > 0.0f)\n    {\n        _3160 = _2384_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3160 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3084)) - _2384_fa_vsm_ax.w) * _2384_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3160 * (1.0f + (0.5f * b.w))) / _3155), _3066, _3155, ((_3066 * min(b.w, 3.0f)) * 0.5f) / _3155);\n    fa_vsm_fresh = float(_3048 >> 18);\n    return (_3048 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_708_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4144 = int(_2384_fa_shadow_cfg.x + 0.5f);\n    if (_4144 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4153 = _2384_fa_shadow_lcfg.y > 0.5f;\n    float _4163 = dot(world - _2384_fa_shadow_eye.xyz, _2384_fa_shadow_fwd.xyz);\n    float _4166;\n    if (_4153)\n    {\n        _4166 = _2384_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4144 - 1;\n        _4166 = fa_shadow_split_at(param);\n    }\n    if (_4163 > _4166)\n    {\n        return 1.0f;\n    }\n    int _4188 = int(_2384_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4153)\n    {\n        int _4205 = int(_2384_fa_vsm_sel.w + 0.5f);\n        float _4220 = log2(max(((_2384_fa_vsm_sel.x * _4163) + _2384_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2384_fa_vsm_sel.z;\n        int _4225 = clamp(int(floor(_4220)), 0, _4205);\n        own = _4225;\n        if (((_2384_fa_shadow_cfg.y > 0.0f) && (_4220 > 0.0f)) && (_4225 < _4205))\n        {\n            t = clamp((frac(_4220) - (1.0f - _2384_fa_shadow_cfg.y)) / _2384_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4250 = (_4188 == 2) && (own < _4205);\n        wide = _4250;\n        int _4252;\n        if (_4250)\n        {\n            _4252 = min((own + 2), _4205);\n        }\n        else\n        {\n            _4252 = own;\n        }\n        m = _4252;\n        end = _4205 + 1;\n        tries = _4205 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4268 = _4144 > 1;\n        bool _4275;\n        if (_4268)\n        {\n            _4275 = _4163 > _2384_fa_shadow_split.x;\n        }\n        else\n        {\n            _4275 = _4268;\n        }\n        if (_4275)\n        {\n            m = 1;\n        }\n        bool _4279 = _4144 > 2;\n        bool _4286;\n        if (_4279)\n        {\n            _4286 = _4163 > _2384_fa_shadow_split.y;\n        }\n        else\n        {\n            _4286 = _4279;\n        }\n        if (_4286)\n        {\n            m = 2;\n        }\n        bool _4290 = _4144 > 3;\n        bool _4297;\n        if (_4290)\n        {\n            _4297 = _4163 > _2384_fa_shadow_split.z;\n        }\n        else\n        {\n            _4297 = _4290;\n        }\n        if (_4297)\n        {\n            m = 3;\n        }\n        int _4301 = min(_4144, 4);\n        end = _4301;\n        tries = _4301;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4153)\n    {\n        pa = float4(dot(world, _2384_fa_vsm_ax.xyz), dot(world, _2384_fa_vsm_ay.xyz), dot(n, _2384_fa_vsm_ax.xyz), dot(n, _2384_fa_vsm_ay.xyz));\n        float _4337 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4343 = sqrt(1.0f - (_4337 * _4337));\n        pb = float4(dot(world, _2384_fa_vsm_az.xyz), dot(n, _2384_fa_vsm_az.xyz), _4343, min(_4343 / max(_4337, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4436;\n    int _4507;\n    float _4535;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4153)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4390 = fa_vsm_page_at(param_1, param_2);\n            float _4392 = _4390.w;\n            bool _4393 = _4392 >= 0.0f;\n            has = _4393;\n            none = (_4392 > (-1.5f)) && (!_4393);\n            if (_4393)\n            {\n                float4 param_3 = _4390;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4413 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4413;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4429 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4429;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4436 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4436 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4188;\n            float param_25 = _2384_fa_shadow_cfg.w;\n            float param_26 = _4436;\n            float _4478 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4478;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4507 = end;\n            }\n            else\n            {\n                _4507 = m + 1;\n            }\n            m = _4507;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4153)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2384_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4535 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4535 = _2384_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4554 = _2384_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4535, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4163 - (fa_shadow_split_at(param_29) - _4554)) / _4554, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4153)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4153)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4603 = max(_2384_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2384_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4163 - (_2384_fa_shadow_split.x - _4603)) / _4603, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4624;\n        if ((found + 1) < _4144)\n        {\n            _4624 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4624 = 1.0f;\n        }\n        s = lerp(s, _4624, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4814 = _708_fa_ct_b.y > 0.5f;\n    bool _4820;\n    if (_4814)\n    {\n        _4820 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4820 = _4814;\n    }\n    if (_4820)\n    {\n        float _4834 = dot(_708_fa_ct_fwd.xyz, fa_world_pos) + _708_fa_ct_fwd.w;\n        float4 _4842 = float4(fa_world_pos, 1.0f);\n        float _4848 = dot(_708_fa_ct_vpw, _4842);\n        if (_4848 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4867 = float2(dot(_708_fa_ct_vpx, _4842), dot(_708_fa_ct_vpy, _4842)) / _4848.xx;\n            float _4872 = (_4867.x * 0.5f) + 0.5f;\n            float _4876;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _4876 = (_4867.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4876 = 0.5f - (_4867.y * 0.5f);\n            }\n            bool _4892 = _4872 >= 0.0f;\n            bool _4898;\n            if (_4892)\n            {\n                _4898 = _4872 < 1.0f;\n            }\n            else\n            {\n                _4898 = _4892;\n            }\n            bool _4904;\n            if (_4898)\n            {\n                _4904 = _4876 >= 0.0f;\n            }\n            else\n            {\n                _4904 = _4898;\n            }\n            bool _4910;\n            if (_4904)\n            {\n                _4910 = _4876 < 1.0f;\n            }\n            else\n            {\n                _4910 = _4904;\n            }\n            if (_4910)\n            {\n                int2 _4926 = clamp(int2(float2(_4872, _4876) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1));\n                float4 _4934 = fa_screen_tex.Load(int3(_4926, 0));\n                bool _4937 = _4934.w > 0.5f;\n                bool _4953;\n                if (_4937)\n                {\n                    _4953 = abs(_4834 - _4934.x) <= (((0.00200000009499490261077880859375f * _4834) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4953 = _4937;\n                }\n                if (_4953)\n                {\n                    rt_hit = true;\n                    rt_vis = _4934.y;\n                    if (_708_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4973 = fa_screen_tex.Load(int3(_4926 + int2(int(_708_fa_ct_a.z), 0), 0));\n                        float _4974 = _4973.x;\n                        if (_4974 < 16777214.0f)\n                        {\n                            float param = _4974;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4987 = _708_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4987)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5000 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5000;\n    }\n    if (rt_hit)\n    {\n        float _5005;\n        if (_4987)\n        {\n            _5005 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5005 = rt_vis;\n        }\n        return _5005;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6862 = _708_fa_ct_a.x < 0.5f;\n    bool _6869;\n    if (!_6862)\n    {\n        _6869 = _2384_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6869 = _6862;\n    }\n    if (_6869)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2384_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6882 = fa_light_texel(param);\n    float _6883 = _6882.y;\n    float len = _6883;\n    if (_6883 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6893 = _708_fa_stereo_px.x > 0.0f;\n    bool _6901;\n    if (_6893)\n    {\n        _6901 = gl_FragCoord.x >= _708_fa_stereo_px.x;\n    }\n    else\n    {\n        _6901 = _6893;\n    }\n    float4 _6902;\n    if (_6901)\n    {\n        _6902 = _708_fa_camera_pos_r;\n    }\n    else\n    {\n        _6902 = _708_fa_camera_pos;\n    }\n    float _6913 = length(world - _6902.xyz);\n    float _6922 = 1.0f - smoothstep(0.5f * _708_fa_ct_b.x, _708_fa_ct_b.x, _6913);\n    if (_6922 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6928 = len;\n    float _6931 = min(_6928, 0.89999997615814208984375f * dist);\n    len = _6931;\n    float _6936 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6913);\n    float _6941 = _6936 + (0.5f * _6931);\n    float3 _6947 = world + (gn * _6936);\n    float _6949 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7010;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6964 = (float(k) + _6949) * 0.083333335816860198974609375f;\n        float3 _6972 = _6947 + (l * (_6964 * len));\n        float4 _6978 = float4(_6972, 1.0f);\n        float _6983 = dot(_708_fa_ct_vpw, _6978);\n        if (_6983 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7001 = float2(dot(_708_fa_ct_vpx, _6978), dot(_708_fa_ct_vpy, _6978)) / _6983.xx;\n        float _7005 = _7001.x * 0.5f;\n        float _7006 = _7005 + 0.5f;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _7010 = (_7001.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7010 = 0.5f - (_7001.y * 0.5f);\n        }\n        bool _7026 = _7006 < 0.0f;\n        bool _7033;\n        if (!_7026)\n        {\n            _7033 = _7006 >= 1.0f;\n        }\n        else\n        {\n            _7033 = _7026;\n        }\n        bool _7040;\n        if (!_7033)\n        {\n            _7040 = _7010 < 0.0f;\n        }\n        else\n        {\n            _7040 = _7033;\n        }\n        bool _7047;\n        if (!_7040)\n        {\n            _7047 = _7010 >= 1.0f;\n        }\n        else\n        {\n            _7047 = _7040;\n        }\n        if (_7047)\n        {\n            break;\n        }\n        float4 _7071 = fa_screen_tex.Load(int3(clamp(int2(float2(_7006, _7010) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7071.w < 0.5f)\n        {\n            continue;\n        }\n        float _7089 = (dot(_708_fa_ct_fwd.xyz, _6972) + _708_fa_ct_fwd.w) - _7071.x;\n        if ((_7089 > _6936) && (_7089 < _6941))\n        {\n            occ = max(occ, (1.0f - (_6964 * _6964)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7006, 0.5f - _7005), min(_7010, 1.0f - _7010))));\n        }\n    }\n    return 1.0f - (occ * _6922);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7259 = fa_baked_keep(param);\n    if (_7259 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10958 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10958;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7285 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10960 = _7285.color;\n    float _10961 = _7285.attenuation;\n    float _10962 = _7285.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7289 = shadow_always || fa_light_is_area;\n    bool _7296;\n    if (!_7289)\n    {\n        _7296 = _2384_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7296 = _7289;\n    }\n    bool _7305;\n    if (!_7296)\n    {\n        _7305 = dot(seen, _7285.direction) > 0.0f;\n    }\n    else\n    {\n        _7305 = _7296;\n    }\n    bool _7314;\n    if (!_7305)\n    {\n        _7314 = dot(coat, _7285.direction) > 0.0f;\n    }\n    else\n    {\n        _7314 = _7305;\n    }\n    bool _7321;\n    if (_7314)\n    {\n        _7321 = _7285.type == 0;\n    }\n    else\n    {\n        _7321 = _7314;\n    }\n    if (_7321 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7285.direction;\n        float _7332 = fa_shadow_factor(param_5, param_6);\n        _10962 = _7332;\n        _10960 = (_10960 * _7332) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7349;\n        if (_7314)\n        {\n            _7349 = _7285.type != 0;\n        }\n        else\n        {\n            _7349 = _7314;\n        }\n        bool _7355;\n        if (_7349)\n        {\n            _7355 = _10961 > 0.0f;\n        }\n        else\n        {\n            _7355 = _7349;\n        }\n        if (_7355)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7285.direction;\n            float _7374 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10962 = _7374;\n            _10960 = (_10960 * _7374) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7393;\n    if (_7314)\n    {\n        _7393 = _708_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7393 = _7314;\n    }\n    bool _7399;\n    if (_7393)\n    {\n        _7399 = _10961 > 0.0f;\n    }\n    else\n    {\n        _7399 = _7393;\n    }\n    if (_7399)\n    {\n        float _7406;\n        if (_7285.type == 0)\n        {\n            _7406 = 1000000000.0f;\n        }\n        else\n        {\n            _7406 = _7285._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7285.direction;\n        float param_18 = _7406;\n        float _7424 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10962 *= _7424;\n        _10960 *= _7424;\n    }\n    float _7437 = _10961;\n    float _7438 = _7437 * _7259;\n    _10961 = _7438;\n    float3 _7442 = _10960;\n    float3 _7443 = _7442 * _7259;\n    _10960 = _7443;\n    LightSample _10977 = { _7285.direction, _7443, _7438, _10962, _7285._distance, _7285.type };\n    return _10977;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7454 = n < 0;\n    bool _7461;\n    if (!_7454)\n    {\n        _7461 = n >= fa_light_count();\n    }\n    else\n    {\n        _7461 = _7454;\n    }\n    if (_7461)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7483 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7483;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6099 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6107 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6110 = int(_6099);\n    int _6113 = int(_6107);\n    float _6123 = _6107 - float(_6113);\n    int _6178 = (_6110 * 9) + _6113;\n    int _6198 = ((_6110 + 1) * 9) + _6113;\n    return lerp(lerp(_6174[_6178], _6174[_6178 + 1], _6123), lerp(_6174[_6198], _6174[_6198 + 1], _6123), _6099 - float(_6110));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10791 = false;\n    float _10792 = 1.0f;\n    float _10793 = 1.0f;\n    float _10794 = 1.0f;\n    float _10795 = 0.0f;\n    float _10796 = 0.0f;\n    float _10797 = 0.0f;\n    float _10798 = 0.0f;\n    float _10800 = 1.0f;\n    bool _10801 = false;\n    float3 _10802 = 0.0f.xxx;\n    float _10803 = 1.0f;\n    float _10804 = 1.0f;\n    float _10805 = 1.0f;\n    float _10806 = 0.0f;\n    float _10807 = 0.0f;\n    float3 _10808 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10809 = float3(0.0f, 0.0f, 1.0f);\n    float _10810 = 1.0f;\n    float _10811 = 1.0f;\n    bool _10812 = false;\n    float _10813 = 0.0f;\n    float3 _10814 = float3(1.0f, 0.0f, 0.0f);\n    float _10815 = 0.0f;\n    float _10816 = 0.0f;\n    float3 _10817 = 1.0f.xxx;\n    float _10818 = 0.0f;\n    float _6257 = clamp(s.specular, 0.0f, 1.0f);\n    float _6261 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6266 = (_6257 != 1.0f) || (_6261 != 1.5f);\n    bool _6274;\n    if (!_6266)\n    {\n        _6274 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6274 = _6266;\n    }\n    if (_6274)\n    {\n        float _6282 = (_6261 - 1.0f) / (_6261 + 1.0f);\n        f0 = lerp(min((_6282 * _6282).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6257, s.albedo, metallic.xxx);\n        _10792 = lerp(_6257, 1.0f, metallic);\n        _10791 = true;\n    }\n    float _6309 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6309 > 0.0f)\n    {\n        float _6317 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10795 = _6309;\n        _10796 = _6317;\n        float _6324 = _6317 * _6317;\n        _10797 = _6324;\n        _10798 = _6324 * _6324;\n        float _6336 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10800 = _6336;\n        _10793 = 1.0f - (_6309 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6336, 0.0f, 1.0f), 5.0f))));\n        _10791 = true;\n    }\n    float3 _6355 = max(s.sheen_color, 0.0f.xxx);\n    float _6364 = max(_6355.x, max(_6355.y, _6355.z));\n    if (_6364 > 0.0f)\n    {\n        float _6372 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10801 = true;\n        _10802 = _6355;\n        _10803 = _6372;\n        _10804 = _6372 * _6372;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6372;\n        float _6389 = fa_sheen_albedo(param, param_1);\n        _10806 = _6389;\n        _10805 = 1.0f - min(_6364 * _6389, 1.0f);\n        _10791 = true;\n    }\n    _10794 = _10793 * _10805;\n    float _6408 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6408 != 0.0f)\n    {\n        float3 _6423 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6423;\n        if (dot(_6423, _6423) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6435 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6435.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6435.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6435.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6439 = t;\n        float3 _6440 = normalize(_6439);\n        t = _6440;\n        float3 _6465 = normalize((_6440 * cos(s.anisotropy_rotation)) + ((cross(n, _6440) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10808 = _6465;\n        _10809 = cross(n, _6465);\n        float _6475 = roughness * roughness;\n        float _6481 = lerp(_6475, 1.0f, _6408 * _6408);\n        bool _6483 = _6408 > 0.0f;\n        _10810 = _6483 ? _6481 : _6475;\n        _10811 = _6483 ? _6475 : _6481;\n        _10807 = _6408;\n        _10791 = true;\n    }\n    float _6500 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6500 > 0.0f)\n    {\n        float3 _6515 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6515;\n        if (dot(_6515, _6515) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6526 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6526.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6526.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6526.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6530 = t_1;\n        float3 _6531 = normalize(_6530);\n        t_1 = _6531;\n        float3 _6540 = cross(n, _6531) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10814 = normalize((t_1 * s.hair_flow.x) + (_6540 * s.hair_flow.y));\n        }\n        else\n        {\n            _10814 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6540 * sin(s.anisotropy_rotation)));\n        }\n        _10812 = true;\n        _10813 = _6500;\n        _10815 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10816 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10817 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10818 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6500;\n        _10791 = true;\n    }\n    FaLayers _10847 = { _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, i.world_normal, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818 };\n    return _10847;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6063 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6066 = _6063.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6066 * _6066, exp2((-9.27999973297119140625f) * ndv)) * _6066) + _6063.y)) + _6063.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5644 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5651 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5658 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5664 = dot(bx.xyz, d);\n    float _5668 = dot(by.xyz, d);\n    float _5672 = dot(bz.xyz, d);\n    float _5678;\n    if (_5664 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5678 = (1.0f - _5644) / _5664;\n    }\n    else\n    {\n        float _5692;\n        if (_5664 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5692 = ((-1.0f) - _5644) / _5664;\n        }\n        else\n        {\n            _5692 = 1000000015047466219876688855040.0f;\n        }\n        _5678 = _5692;\n    }\n    float tx = _5678;\n    float _5709;\n    if (_5668 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5709 = (1.0f - _5651) / _5668;\n    }\n    else\n    {\n        float _5722;\n        if (_5668 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5722 = ((-1.0f) - _5651) / _5668;\n        }\n        else\n        {\n            _5722 = 1000000015047466219876688855040.0f;\n        }\n        _5709 = _5722;\n    }\n    float ty = _5709;\n    float _5738;\n    if (_5672 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5738 = (1.0f - _5658) / _5672;\n    }\n    else\n    {\n        float _5751;\n        if (_5672 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5751 = ((-1.0f) - _5658) / _5672;\n        }\n        else\n        {\n            _5751 = 1000000015047466219876688855040.0f;\n        }\n        _5738 = _5751;\n    }\n    float _5763 = tx;\n    float _5766 = (_5763 > 0.0f) ? _5763 : 1000000015047466219876688855040.0f;\n    tx = _5766;\n    float _5767 = ty;\n    float _5770 = (_5767 > 0.0f) ? _5767 : 1000000015047466219876688855040.0f;\n    ty = _5770;\n    float _5780 = min(_5766, min(_5770, (_5738 > 0.0f) ? _5738 : 1000000015047466219876688855040.0f));\n    if (_5780 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5796 = (fa_world_pos + (d * _5780)) - posw.xyz;\n    float3 _5801;\n    if (dot(_5796, _5796) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5801 = normalize(_5796);\n    }\n    else\n    {\n        _5801 = d;\n    }\n    return _5801;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5510;\n    if (lv == 0)\n    {\n        _5510 = 0.0f;\n    }\n    else\n    {\n        _5510 = res + 2.0f;\n    }\n    float _5520;\n    if (lv == 0)\n    {\n        _5520 = 0.0f;\n    }\n    else\n    {\n        _5520 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5510, _5520)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5566;\n    if (res > 64.5f)\n    {\n        _5566 = 5.0f;\n    }\n    else\n    {\n        _5566 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5581 = clamp(rough, 0.0f, 1.0f) * (_5566 - 1.0f);\n    int _5588 = int(min(floor(_5581), _5566 - 2.0f));\n    float _5593 = _5581 - float(_5588);\n    float3 param = d;\n    float2 _5597 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5588;\n    float2 param_4 = _5597;\n    float3 _5607 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5593 < 0.00200000009499490261077880859375f)\n    {\n        return _5607;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5588 + 1;\n    float2 param_8 = _5597;\n    return lerp(_5607, fa_probe_level(param_5, param_6, param_7, param_8), _5593.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_708_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5827 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5831 = _5827 > 0.0005000000237487256526947021484375f;\n    bool _5837;\n    if (_5831)\n    {\n        _5837 = _708_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5837 = _5831;\n    }\n    if (_5837)\n    {\n        float _5843 = rough * rough;\n        float _5872 = 0.60000002384185791015625f * _5843;\n        outc = lerp(lerp(_708_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_708_fa_env_horizon.xyz, _708_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5843)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5872, 0.0500000007450580596923828125f + _5872, d.y).xxx), ((_708_fa_env_sky.xyz + _708_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5843 * 0.60000002384185791015625f).xxx) * _5827;\n    }\n    float4 _5937;\n    float4 _5958;\n    float4 _5972;\n    float4 _5986;\n    float4 _6000;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _708_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5827;\n        bool _5927;\n        if (_5831)\n        {\n            _5927 = _708_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5927 = _5831;\n        }\n        bool run = _5927;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5937 = _708_fa_rpa_tile;\n            }\n            else\n            {\n                _5937 = _708_fa_rpb_tile;\n            }\n            origin = _5937.xy;\n            res = _5937.z;\n            wgt = _5937.w;\n            run = _5937.w > 0.0f;\n            if (t == 1)\n            {\n                _5958 = _708_fa_rpa_pos;\n            }\n            else\n            {\n                _5958 = _708_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5972 = _708_fa_rpa_bx;\n            }\n            else\n            {\n                _5972 = _708_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5986 = _708_fa_rpa_by;\n            }\n            else\n            {\n                _5986 = _708_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6000 = _708_fa_rpa_bz;\n            }\n            else\n            {\n                _6000 = _708_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5958;\n                float4 param_2 = _5972;\n                float4 param_3 = _5986;\n                float4 param_4 = _6000;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6619 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6619, _6619) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6619), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6647;\n            if (L.aniso >= 0.0f)\n            {\n                _6647 = L.b;\n            }\n            else\n            {\n                _6647 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6647, v), _6647), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6678 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6678.x) + (L.f90.xxx * _6678.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6748 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6748.x) + _6748.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6809 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6813 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6824 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6824;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6809;\n    float param_5 = _6813;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6809.xxx);\n    FaLayers _6841 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6841;\n    float3 param_8 = _6824;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6813;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7552 = fa_light_unshadowed(param, param_1);\n        float _7560 = dot(_7552.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7560 > bestPower)\n        {\n            bestPower = _7560;\n            best = n;\n        }\n    }\n    float3 lit = (_708_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7589 = fa_light(param_2, param_3);\n        float _7597;\n        if (dot(s.normal, _7589.direction) > 0.5f)\n        {\n            _7597 = 1.0f;\n        }\n        else\n        {\n            _7597 = _7603_dark;\n        }\n        lit += ((s.albedo * _7589.color) * _7597);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7603_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2384_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2384_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4668 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4671;\n            if (_4668 == 0)\n            {\n                _4671 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4679;\n                if (_4668 == 1)\n                {\n                    _4679 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4687;\n                    if (_4668 == 2)\n                    {\n                        _4687 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4695;\n                        if (_4668 == 3)\n                        {\n                            _4695 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4705 = (_4668 == 4).xxx;\n                            _4695 = float3(_4705.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4705.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4705.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4687 = _4695;\n                    }\n                    _4679 = _4687;\n                }\n                _4671 = _4679;\n            }\n            paint = lerp(_4671, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4727 = int(_2384_fa_shadow_cfg.x + 0.5f);\n    float _4737 = dot(world - _2384_fa_shadow_eye.xyz, _2384_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4740 = _4727 > 0;\n    bool _4749;\n    if (_4740)\n    {\n        int param = _4727 - 1;\n        _4749 = _4737 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4749 = _4740;\n    }\n    if (_4749)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4753 = _4727 > 1;\n        bool _4760;\n        if (_4753)\n        {\n            _4760 = _4737 > _2384_fa_shadow_split.x;\n        }\n        else\n        {\n            _4760 = _4753;\n        }\n        if (_4760)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4764 = _4727 > 2;\n        bool _4771;\n        if (_4764)\n        {\n            _4771 = _4737 > _2384_fa_shadow_split.y;\n        }\n        else\n        {\n            _4771 = _4764;\n        }\n        if (_4771)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4775 = _4727 > 3;\n        bool _4782;\n        if (_4775)\n        {\n            _4782 = _4737 > _2384_fa_shadow_split.z;\n        }\n        else\n        {\n            _4782 = _4775;\n        }\n        if (_4782)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_708_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10035 = int(fa_pv_info.x + 0.5f);\n    float3 _10039;\n    if (_10035 == 0)\n    {\n        _10039 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10046;\n        if (_10035 == 1)\n        {\n            _10046 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10056 = (_10035 == 2).xxx;\n            _10046 = float3(_10056.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10056.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10056.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10039 = _10046;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10039 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7696 = int2(frag) & int2(3, 3);\n    int _7699 = _7696.x;\n    int _7702 = _7696.y;\n    int _7703 = _7702 & 1;\n    int _7716 = _7702 >> 1;\n    return (float((4 * ((2 * ((_7699 & 1) ^ _7703)) + _7703)) + ((2 * ((_7699 >> 1) ^ _7716)) + _7716)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7739 = _708_fa_retro.z > 0.5f;\n    if (_7739)\n    {\n        float3 param = c;\n        float3 _7744 = fa_linear_to_srgb(param);\n        c = _7744;\n    }\n    float _7749 = exp2(_708_fa_retro.x) - 1.0f;\n    float _7754;\n    if (_708_fa_retro.y > 0.5f)\n    {\n        float _7764;\n        if (gl_FragCoord.x >= _708_fa_stereo_px.x)\n        {\n            _7764 = _708_fa_stereo_px.x;\n        }\n        else\n        {\n            _7764 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7764, 0.0f);\n        _7754 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7754 = 0.5f;\n    }\n    c = floor((c * _7749) + _7754.xxx) / _7749.xxx;\n    if (_7739)\n    {\n        float3 param_2 = c;\n        float3 _7794 = fa_srgb_to_linear(param_2);\n        c = _7794;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10562 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10562 = -_10562;\n    }\n    float2 param = fa_uv;\n    float2 _10111 = fa_retro_uv(param);\n    bool _10118 = _708_fa_stereo_px.x > 0.0f;\n    bool _10126;\n    if (_10118)\n    {\n        _10126 = gl_FragCoord.x >= _708_fa_stereo_px.x;\n    }\n    else\n    {\n        _10126 = _10118;\n    }\n    float4 _10127;\n    if (_10126)\n    {\n        _10127 = _708_fa_camera_pos_r;\n    }\n    else\n    {\n        _10127 = _708_fa_camera_pos;\n    }\n    float3 _10139 = normalize(_10127.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10575 = { fa_world_pos, _10562, fa_world_tangent, _10111, fa_vertex_color, _10139, gl_FrontFacing };\n    SurfaceInput param_2 = _10575;\n    Surface _10147 = fa_standard_surface(param_2);\n    float3 _10593 = _10147.albedo;\n    float _10594 = _10147.alpha;\n    float3 _10595 = _10147.normal;\n    float _10596 = _10147.metallic;\n    float _10597 = _10147.roughness;\n    float _10598 = _10147.occlusion;\n    float3 _10599 = _10147.emission;\n    float _10600 = _10147.clearcoat;\n    float _10601 = _10147.clearcoat_roughness;\n    float3 _10602 = _10147.sheen_color;\n    float _10603 = _10147.sheen_roughness;\n    float _10604 = _10147.anisotropy;\n    float _10605 = _10147.anisotropy_rotation;\n    float _10606 = _10147.specular;\n    float _10607 = _10147.ior;\n    float3 _10608 = _10147.specular_color;\n    float _10609 = _10147.transmission;\n    float _10610 = _10147.thickness;\n    float3 _10611 = _10147.attenuation_color;\n    float _10612 = _10147.attenuation_distance;\n    float _10613 = _10147.hair;\n    float _10614 = _10147.hair_shift;\n    float _10615 = _10147.hair_secondary_shift;\n    float3 _10616 = _10147.hair_secondary_color;\n    float _10617 = _10147.hair_wrap;\n    float2 _10618 = _10147.hair_flow;\n    SurfaceInput _10583 = { fa_world_pos, _10562, fa_world_tangent, _10111, fa_vertex_color, _10139, gl_FrontFacing };\n    SurfaceInput param_3 = _10583;\n    Surface param_4 = _10147;\n    surface(param_3, param_4);\n    _10593 = param_4.albedo;\n    _10594 = param_4.alpha;\n    _10595 = param_4.normal;\n    _10596 = param_4.metallic;\n    _10597 = param_4.roughness;\n    _10598 = param_4.occlusion;\n    _10599 = param_4.emission;\n    _10600 = param_4.clearcoat;\n    _10601 = param_4.clearcoat_roughness;\n    _10602 = param_4.sheen_color;\n    _10603 = param_4.sheen_roughness;\n    _10604 = param_4.anisotropy;\n    _10605 = param_4.anisotropy_rotation;\n    _10606 = param_4.specular;\n    _10607 = param_4.ior;\n    _10608 = param_4.specular_color;\n    _10609 = param_4.transmission;\n    _10610 = param_4.thickness;\n    _10611 = param_4.attenuation_color;\n    _10612 = param_4.attenuation_distance;\n    _10613 = param_4.hair;\n    _10614 = param_4.hair_shift;\n    _10615 = param_4.hair_secondary_shift;\n    _10616 = param_4.hair_secondary_color;\n    _10617 = param_4.hair_wrap;\n    _10618 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10562;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10593 = param_7;\n    _10595 = param_8;\n    if (_708_fa_emissive.w < 0.5f)\n    {\n        Surface _10724 = { _10593, _10594, _10595, _10596, _10597, _10598, _10599, _10600, _10601, _10602, _10603, _10604, _10605, _10606, _10607, _10608, _10609, _10610, _10611, _10612, _10613, _10614, _10615, _10616, _10617, _10618 };\n        Surface param_9 = _10724;\n        float3 param_10 = _10562;\n        fa_apply_weather(param_9, param_10);\n        _10593 = param_9.albedo;\n        _10594 = param_9.alpha;\n        _10595 = param_9.normal;\n        _10596 = param_9.metallic;\n        _10597 = param_9.roughness;\n        _10598 = param_9.occlusion;\n        _10599 = param_9.emission;\n        _10600 = param_9.clearcoat;\n        _10601 = param_9.clearcoat_roughness;\n        _10602 = param_9.sheen_color;\n        _10603 = param_9.sheen_roughness;\n        _10604 = param_9.anisotropy;\n        _10605 = param_9.anisotropy_rotation;\n        _10606 = param_9.specular;\n        _10607 = param_9.ior;\n        _10608 = param_9.specular_color;\n        _10609 = param_9.transmission;\n        _10610 = param_9.thickness;\n        _10611 = param_9.attenuation_color;\n        _10612 = param_9.attenuation_distance;\n        _10613 = param_9.hair;\n        _10614 = param_9.hair_shift;\n        _10615 = param_9.hair_secondary_shift;\n        _10616 = param_9.hair_secondary_color;\n        _10617 = param_9.hair_wrap;\n        _10618 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_708_fa_emissive.w > 0.5f)\n    {\n        result = _10593;\n    }\n    else\n    {\n        float3 _10198 = _10595;\n        float3 _10199 = normalize(_10198);\n        bool _10205 = _708_fa_pv.y > 0.5f;\n        bool _10211;\n        if (_10205)\n        {\n            _10211 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _10211 = _10205;\n        }\n        if (_10211)\n        {\n            float3 param_11 = _10199;\n            float3 param_12 = _10139;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10595 = _10199;\n        SurfaceInput _10591 = { fa_world_pos, _10562, fa_world_tangent, _10111, fa_vertex_color, _10139, gl_FrontFacing };\n        SurfaceInput param_13 = _10591;\n        Surface _10777 = { _10593, _10594, _10199, _10596, _10597, _10598, _10599, _10600, _10601, _10602, _10603, _10604, _10605, _10606, _10607, _10608, _10609, _10610, _10611, _10612, _10613, _10614, _10615, _10616, _10617, _10618 };\n        Surface param_14 = _10777;\n        float3 _10226 = lighting(param_13, param_14);\n        result = _10226;\n    }\n    float3 _10230 = result;\n    float3 _10231 = _10230 + _10599;\n    result = _10231;\n    float3 param_15 = _10231;\n    float3 param_16 = fa_world_pos;\n    float3 _10237 = fa_shadow_debug(param_15, param_16);\n    result = _10237;\n    float3 param_17 = _10237;\n    result = fa_pv_debug(param_17);\n    bool _10243 = _708_fa_fog.w > 0.0f;\n    bool _10250;\n    if (!_10243)\n    {\n        _10250 = _708_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10250 = _10243;\n    }\n    if (_10250)\n    {\n        bool _10266;\n        if (_10118)\n        {\n            _10266 = gl_FragCoord.x >= _708_fa_stereo_px.x;\n        }\n        else\n        {\n            _10266 = _10118;\n        }\n        float4 _10267;\n        if (_10266)\n        {\n            _10267 = _708_fa_camera_pos_r;\n        }\n        else\n        {\n            _10267 = _708_fa_camera_pos;\n        }\n        float3 _10277 = fa_world_pos - _10267.xyz;\n        float _10283 = dot(_10277, _708_fa_fog_c.xyz);\n        bool _10287 = _708_fa_fog_c.w > 0.5f;\n        float _10288;\n        if (_10287)\n        {\n            _10288 = _10283;\n        }\n        else\n        {\n            _10288 = length(_10277);\n        }\n        float _10300 = _10288 - _708_fa_fog_b.x;\n        if (_10300 > 0.0f)\n        {\n            float _10309 = _708_fa_fog.w * _10300;\n            float tau = _10309 * _10309;\n            if (_708_fa_fog_b.y > 0.0f)\n            {\n                float _10325;\n                if (_10287)\n                {\n                    _10325 = fa_world_pos.y - (_708_fa_fog_c.y * _10283);\n                }\n                else\n                {\n                    bool _10345;\n                    if (_10118)\n                    {\n                        _10345 = gl_FragCoord.x >= _708_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10345 = _10118;\n                    }\n                    float4 _10346;\n                    if (_10345)\n                    {\n                        _10346 = _708_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10346 = _708_fa_camera_pos;\n                    }\n                    _10325 = _10346.y;\n                }\n                float _10365 = lerp(_10325, fa_world_pos.y, clamp(_708_fa_fog_b.x / _10288, 0.0f, 1.0f));\n                float _10369 = fa_world_pos.y - _10365;\n                float _10374 = _10365 - _708_fa_fog_b.z;\n                float _10379 = fa_world_pos.y - _708_fa_fog_b.z;\n                bool _10382 = _10374 <= 0.0f;\n                bool _10383 = !_10382;\n                bool _10389;\n                if (_10383)\n                {\n                    _10389 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10389 = _10382;\n                }\n                float _10390;\n                if (_10389)\n                {\n                    _10390 = _708_fa_fog_b.y;\n                }\n                else\n                {\n                    _10390 = _708_fa_fog_b.y * exp(-min(_708_fa_fog_b.w * _10374, 80.0f));\n                }\n                bool _10417;\n                if (_10383)\n                {\n                    _10417 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10417 = _10382;\n                }\n                float _10418;\n                if (_10417)\n                {\n                    _10418 = _708_fa_fog_b.y * _10374;\n                }\n                else\n                {\n                    _10418 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10374, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                bool _10443 = _10379 <= 0.0f;\n                bool _10450;\n                if (!_10443)\n                {\n                    _10450 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10450 = _10443;\n                }\n                float _10451;\n                if (_10450)\n                {\n                    _10451 = _708_fa_fog_b.y * _10379;\n                }\n                else\n                {\n                    _10451 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10379, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                float _10478;\n                if (abs(_10369) < 0.001000000047497451305389404296875f)\n                {\n                    _10478 = _10390;\n                }\n                else\n                {\n                    _10478 = (_10451 - _10418) / _10369;\n                }\n                tau += (_10300 * max(_10478, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_708_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10288 - _708_fa_retro_b.x) / max(_708_fa_retro_b.y - _708_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _708_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_708_fa_retro.x > 0.0f)\n    {\n        float3 param_18 = result;\n        float3 _10548 = fa_retro_depth(param_18);\n        result = _10548;\n    }\n    fa_frag_color = float4(result, _10594);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2384",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7603",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _786 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _786;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_793, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5f * _806.x) + ((0.5f * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2384",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7603",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2384",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7603",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1055 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1055;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1062, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5f * _1087.x) + ((0.5f * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2384",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7603",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_pv : packoffset(c54);\n    float4 _203_fa_retro : packoffset(c55);\n    float4 _203_fa_retro_b : packoffset(c56);\n    float4 _203_fa_layers_e : packoffset(c57);\n    float4 _203_fa_layers_f : packoffset(c58);\n    float4 _203_fa_leaf_a : packoffset(c59);\n    float4 _203_fa_leaf_b : packoffset(c60);\n    float4 _203_fa_weather : packoffset(c61);\n    float4 _203_fa_weather2 : packoffset(c62);\n    float4 _203_fa_weather3 : packoffset(c63);\n    float4 _203_fa_weather4 : packoffset(c64);\n    float4 _203_fa_camera_pos_r : packoffset(c65);\n    float4 _203_fa_stereo_px : packoffset(c66);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    float4 _278 = (_1027 * _203_fa_base_color) * i.vertex_color;\n    float3 _970 = i.world_normal;\n    float2 _993 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = _203_fa_layers_a.x;\n    float _976 = _203_fa_layers_a.y;\n    float _979 = _203_fa_layers_a.z;\n    float _978 = _203_fa_layers_b.w;\n    float _981 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    Surface _1020 = { _278.xyz, _278.w, _970, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _975, _976, _203_fa_layers_b.xyz, _978, _979, _203_fa_layers_a.w, _981, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _993 };\n    return _1020;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _854 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _854;\n    SurfaceInput _862 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _862;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1109 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1109;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0f);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1116 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1608 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1608;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0f);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1615 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
