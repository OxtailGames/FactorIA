{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6641[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _13625 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1062_fa_camera_pos : packoffset(c0);\n    float4 _1062_fa_ambient : packoffset(c1);\n    float4 _1062_fa_base_color : packoffset(c2);\n    float4 _1062_fa_emissive : packoffset(c3);\n    float4 _1062_fa_model_emissive : packoffset(c4);\n    float4 _1062_fa_pbr : packoffset(c5);\n    float4 _1062_fa_maps : packoffset(c6);\n    float4 _1062_fa_fog : packoffset(c7);\n    float4 _1062_fa_fog_b : packoffset(c8);\n    float4 _1062_fa_fog_c : packoffset(c9);\n    float4 _1062_fa_counts : packoffset(c10);\n    float4 _1062_fa_env_sky : packoffset(c11);\n    float4 _1062_fa_env_horizon : packoffset(c12);\n    float4 _1062_fa_time : packoffset(c13);\n    float4 _1062_fa_cl_vpx : packoffset(c14);\n    float4 _1062_fa_cl_vpy : packoffset(c15);\n    float4 _1062_fa_cl_vpw : packoffset(c16);\n    float4 _1062_fa_cl_fwd : packoffset(c17);\n    float4 _1062_fa_cl_grid : packoffset(c18);\n    float4 _1062_fa_cl_info : packoffset(c19);\n    float4 _1062_fa_layers_a : packoffset(c20);\n    float4 _1062_fa_layers_b : packoffset(c21);\n    float4 _1062_fa_layers_c : packoffset(c22);\n    float4 _1062_fa_layers_d : packoffset(c23);\n    float4 _1062_fa_ct_a : packoffset(c24);\n    float4 _1062_fa_ct_b : packoffset(c25);\n    float4 _1062_fa_ct_vpx : packoffset(c26);\n    float4 _1062_fa_ct_vpy : packoffset(c27);\n    float4 _1062_fa_ct_vpw : packoffset(c28);\n    float4 _1062_fa_ct_fwd : packoffset(c29);\n    float4 _1062_fa_tr_a : packoffset(c30);\n    float4 _1062_fa_tr_b : packoffset(c31);\n    float4 _1062_fa_probe_sh[9] : packoffset(c32);\n    float4 _1062_fa_atlas : packoffset(c41);\n    float4 _1062_fa_rpa_tile : packoffset(c42);\n    float4 _1062_fa_rpa_pos : packoffset(c43);\n    float4 _1062_fa_rpa_bx : packoffset(c44);\n    float4 _1062_fa_rpa_by : packoffset(c45);\n    float4 _1062_fa_rpa_bz : packoffset(c46);\n    float4 _1062_fa_rpb_tile : packoffset(c47);\n    float4 _1062_fa_rpb_pos : packoffset(c48);\n    float4 _1062_fa_rpb_bx : packoffset(c49);\n    float4 _1062_fa_rpb_by : packoffset(c50);\n    float4 _1062_fa_rpb_bz : packoffset(c51);\n    float4 _1062_fa_gi : packoffset(c52);\n    float4 _1062_fa_gi_px : packoffset(c53);\n    float4 _1062_fa_pv : packoffset(c54);\n    float4 _1062_fa_retro : packoffset(c55);\n    float4 _1062_fa_retro_b : packoffset(c56);\n    float4 _1062_fa_layers_e : packoffset(c57);\n    float4 _1062_fa_layers_f : packoffset(c58);\n    float4 _1062_fa_leaf_a : packoffset(c59);\n    float4 _1062_fa_leaf_b : packoffset(c60);\n    float4 _1062_fa_weather : packoffset(c61);\n    float4 _1062_fa_weather2 : packoffset(c62);\n    float4 _1062_fa_vt[5] : packoffset(c63);\n    float4 _1062_fa_weather3 : packoffset(c68);\n    float4 _1062_fa_weather4 : packoffset(c69);\n    float4 _1062_fa_camera_pos_r : packoffset(c70);\n    float4 _1062_fa_stereo_px : packoffset(c71);\n    float4 _1062_fa_fg0 : packoffset(c72);\n    float4 _1062_fa_fg1 : packoffset(c73);\n    float4 _1062_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2853_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2853_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2853_fa_shadow_info[4] : packoffset(c20);\n    float4 _2853_fa_shadow_split : packoffset(c24);\n    float4 _2853_fa_shadow_cfg : packoffset(c25);\n    float4 _2853_fa_shadow_bias : packoffset(c26);\n    float4 _2853_fa_shadow_eye : packoffset(c27);\n    float4 _2853_fa_shadow_fwd : packoffset(c28);\n    float4 _2853_fa_shadow_lcfg : packoffset(c29);\n    float4 _2853_fa_vsm_win[12] : packoffset(c30);\n    float4 _2853_fa_vsm_ax : packoffset(c42);\n    float4 _2853_fa_vsm_ay : packoffset(c43);\n    float4 _2853_fa_vsm_az : packoffset(c44);\n    float4 _2853_fa_vsm_sel : packoffset(c45);\n    float4 _2853_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8070_dark : packoffset(c0);\n    float _8070_fa_pad0 : packoffset(c0.y);\n    float _8070_fa_pad1 : packoffset(c0.z);\n    float _8070_fa_pad2 : packoffset(c0.w);\n    float _8070_skyAmount : packoffset(c1);\n    float _8070_fa_pad3 : packoffset(c1.y);\n    float _8070_fa_pad4 : packoffset(c1.z);\n    float _8070_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_screen_tex : register(t10);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t7);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8532;\n    if (_1062_fa_retro_b.z > 0.5f)\n    {\n        _8532 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8532 = uv;\n    }\n    return _8532;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2116 = _1062_fa_cl_info.x < 0.0f;\n    bool _2123;\n    if (!_2116)\n    {\n        _2123 = _1062_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2123 = _2116;\n    }\n    bool _2131;\n    if (!_2123)\n    {\n        _2131 = _1062_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2131 = _2123;\n    }\n    bool _2138;\n    if (!_2131)\n    {\n        _2138 = _1062_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2138 = _2131;\n    }\n    bool _2145;\n    if (!_2138)\n    {\n        _2145 = _1062_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2145 = _2138;\n    }\n    if (_2145)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2154 = float4(world_pos, 1.0f);\n    float _2160 = dot(_1062_fa_cl_vpw, _2154);\n    if (!(_2160 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2182 = float2(dot(_1062_fa_cl_vpx, _2154), dot(_1062_fa_cl_vpy, _2154)) / _2160.xx;\n    int _2186 = int(_1062_fa_cl_grid.x);\n    int _2190 = int(_1062_fa_cl_grid.y);\n    int param = (int(_1062_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1062_fa_cl_fwd.xyz, world_pos) + _1062_fa_cl_fwd.w, _1062_fa_cl_grid.w) / _1062_fa_cl_grid.w) * _1062_fa_cl_grid.z)), 0, int(_1062_fa_cl_info.y) - 1) * _2190) + clamp(int(floor(((_2182.y * 0.5f) + 0.5f) * _1062_fa_cl_grid.y)), 0, _2190 - 1)) * _2186)) + clamp(int(floor(((_2182.x * 0.5f) + 0.5f) * _1062_fa_cl_grid.x)), 0, _2186 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2266 = fa_cluster_texel(param);\n    return int2(int(_2266.x), int(_2266.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7672 = dot(_1062_fa_ct_fwd.xyz, world_pos) + _1062_fa_ct_fwd.w;\n    float _7675 = fwidth(_7672);\n    bool _7678 = _1062_fa_ct_b.y > 0.5f;\n    bool _7685;\n    if (!_7678)\n    {\n        _7685 = _1062_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7685 = _7678;\n    }\n    if (_7685)\n    {\n        fa_rt_slope = min(1.5f * _7675, 0.100000001490116119384765625f * _7672);\n    }\n    fa_cl_ndir = int(_1062_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7700 = fa_cluster_lookup(param);\n    fa_cl_slot = _7700.x;\n    fa_cl_local = _7700.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _8111;\n    if (info.x < 0.0f)\n    {\n        _8111 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _8111 = info.x;\n    }\n    int _8122 = int(_8111);\n    int param = _8122 + (level >> 1);\n    float4 _8129 = fa_vt_texel(param);\n    float2 _8134;\n    if ((level & 1) == 0)\n    {\n        _8134 = _8129.xy;\n    }\n    else\n    {\n        _8134 = _8129.zw;\n    }\n    float2 _8152 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _8155 = frac(uv);\n    float2 _8169 = min(floor((_8155 * _8152) * 0.0078125f.xx), ceil(_8152 * 0.0078125f.xx) - 1.0f.xx);\n    int _8185 = (int(_8134.x) + (int(_8169.y) * int(_8134.y))) + int(_8169.x);\n    int param_1 = (_8122 + 8) + (_8185 >> 2);\n    float4 _8193 = fa_vt_texel(param_1);\n    int _8196 = _8185 & 3;\n    float _8200;\n    if (_8196 == 0)\n    {\n        _8200 = _8193.x;\n    }\n    else\n    {\n        float _8208;\n        if (_8196 == 1)\n        {\n            _8208 = _8193.y;\n        }\n        else\n        {\n            float _8216;\n            if (_8196 == 2)\n            {\n                _8216 = _8193.z;\n            }\n            else\n            {\n                _8216 = _8193.w;\n            }\n            _8208 = _8216;\n        }\n        _8200 = _8208;\n    }\n    float _8230 = max(_8200 - 1.0f, 0.0f);\n    float _8234 = floor(_8230 * 0.000244140625f);\n    float _8239 = _8230 - (_8234 * 4096.0f);\n    float _8243 = floor(_8239 * 0.015625f);\n    float2 _8259 = max(floor(info.yz * exp2(-_8234)), 1.0f.xx);\n    return float4((((float2(_8239 - (_8243 * 64.0f), _8243) * 136.0f) + 4.0f.xx) + clamp((_8155 * _8259) - (min(floor(_8169 * exp2(float(level) - _8234)), ceil(_8259 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _8259 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _8312 = dx * info.yz;\n    float2 _8317 = dy * info.yz;\n    float _8321 = dot(_8312, _8312);\n    float _8325 = dot(_8317, _8317);\n    float _8346 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _8355 = clamp((0.5f * log2(max(max(min(_8321, _8325), max(_8321, _8325) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _8346);\n    float _8358 = floor(_8355);\n    weight = _8355 - _8358;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8358);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_8358 + 1.0f, _8346));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _8385 = dx * tap.zw;\n    float2 _8390 = dy * tap.zw;\n    float _8398 = max(length(_8385), length(_8390)) * side;\n    float _8402;\n    if (_8398 > 4.0f)\n    {\n        _8402 = 4.0f / _8398;\n    }\n    else\n    {\n        _8402 = 1.0f;\n    }\n    return float4(_8385 * _8402, _8390 * _8402);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8444 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8450 = min(_8444, 128.0f.xx - _8444);\n    float3 _8463 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8471 = (min(_8450.x, _8450.y) < 2.0f).xxx;\n    return float4(float3(_8471.x ? 0.0f.xxx.x : _8463.x, _8471.y ? 0.0f.xxx.y : _8463.y, _8471.z ? 0.0f.xxx.z : _8463.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8516 = fa_linear_to_srgb(param);\n        c = _8516;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8524 = fa_srgb_to_linear(param_1);\n            c = _8524;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _873;\n    if (i.front_facing)\n    {\n        _873 = i.world_normal;\n    }\n    else\n    {\n        _873 = -i.world_normal;\n    }\n    float3 _896 = normalize(i.world_tangent.xyz - (_873 * dot(_873, i.world_tangent.xyz)));\n    float3 _919 = normalize(((_896 * m.x) + ((cross(_873, _896) * i.world_tangent.w) * m.y)) + (_873 * m.z));\n    float3 _922;\n    if (i.front_facing)\n    {\n        _922 = _919;\n    }\n    else\n    {\n        _922 = -_919;\n    }\n    return _922;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8661 = ddx(i.uv);\n    float2 _8665 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1062_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1062_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8661;\n        float2 param_3 = _8665;\n        float param_4 = _1062_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8661;\n        float2 param_9 = _8665;\n        float4 param_10 = param_5;\n        float param_11 = _1062_fa_vt[0].w;\n        float4 _8705 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8661;\n        float2 param_13 = _8665;\n        float4 param_14 = param_6;\n        float param_15 = _1062_fa_vt[0].w;\n        float4 _8716 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8705.xy, _8705.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8716.xy, _8716.zw), param_7.xxxx);\n        if (_1062_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1062_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1062_fa_env_horizon.w);\n    }\n    float param_19 = _1062_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8775 = fa_tex_fix(param_21, param_22);\n    float4 _13464 = base_t;\n    _13464.x = _8775.x;\n    _13464.y = _8775.y;\n    _13464.z = _8775.z;\n    base_t = _13464;\n    float4 _8789 = (_13464 * _1062_fa_base_color) * i.vertex_color;\n    float3 _13137 = i.world_normal;\n    float2 _13160 = 0.0f.xx;\n    if (_1062_fa_maps.z > 0.5f)\n    {\n        float2 _8809 = ddx(i.uv);\n        float2 _8813 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1062_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1062_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8809;\n            float2 param_26 = _8813;\n            float param_27 = _1062_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8809;\n            float2 param_32 = _8813;\n            float4 param_33 = param_28;\n            float param_34 = _1062_fa_vt[1].w;\n            float4 _8852 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8809;\n            float2 param_36 = _8813;\n            float4 param_37 = param_29;\n            float param_38 = _1062_fa_vt[1].w;\n            float4 _8863 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8852.xy, _8852.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8863.xy, _8863.zw), param_30.xxxx);\n            if (_1062_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1062_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1062_fa_env_horizon.w);\n        }\n        float param_42 = _1062_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8922 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8922 * 2.0f) - 1.0f.xxx;\n        bool _8929 = _1062_fa_layers_f.w > 0.5f;\n        bool _8936;\n        if (_8929)\n        {\n            _8936 = _1062_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8936 = _8929;\n        }\n        if (_8936)\n        {\n            _13160 = m.xy;\n        }\n        else\n        {\n            float3 _8945 = m;\n            float2 _8947 = _8945.xy * _1062_fa_maps.x;\n            float3 _13473 = _8945;\n            _13473.x = _8947.x;\n            _13473.y = _8947.y;\n            m = _13473;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _13473;\n            _13137 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8961 = ddx(i.uv);\n    float2 _8965 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1062_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1062_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8961;\n        float2 param_51 = _8965;\n        float param_52 = _1062_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8961;\n        float2 param_57 = _8965;\n        float4 param_58 = param_53;\n        float param_59 = _1062_fa_vt[2].w;\n        float4 _9004 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8961;\n        float2 param_61 = _8965;\n        float4 param_62 = param_54;\n        float param_63 = _1062_fa_vt[2].w;\n        float4 _9015 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _9004.xy, _9004.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _9015.xy, _9015.zw), param_55.xxxx);\n        if (_1062_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1062_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1062_fa_env_horizon.w);\n    }\n    float param_67 = _1062_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _9073 = fa_tex_fix(param_69, param_70);\n    float4 _13477 = mrt;\n    _13477.x = _9073.x;\n    _13477.y = _9073.y;\n    _13477.z = _9073.z;\n    mrt = _13477;\n    float2 _9097 = ddx(i.uv);\n    float2 _9101 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1062_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1062_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _9097;\n        float2 param_74 = _9101;\n        float param_75 = _1062_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _9097;\n        float2 param_80 = _9101;\n        float4 param_81 = param_76;\n        float param_82 = _1062_fa_vt[3].w;\n        float4 _9140 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _9097;\n        float2 param_84 = _9101;\n        float4 param_85 = param_77;\n        float param_86 = _1062_fa_vt[3].w;\n        float4 _9151 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _9140.xy, _9140.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _9151.xy, _9151.zw), param_78.xxxx);\n        if (_1062_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1062_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1062_fa_env_horizon.w);\n    }\n    float param_90 = _1062_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _9210 = fa_tex_fix(param_92, param_93);\n    float2 _9222 = ddx(i.uv);\n    float2 _9226 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1062_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1062_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _9222;\n        float2 param_97 = _9226;\n        float param_98 = _1062_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _9222;\n        float2 param_103 = _9226;\n        float4 param_104 = param_99;\n        float param_105 = _1062_fa_vt[4].w;\n        float4 _9265 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _9222;\n        float2 param_107 = _9226;\n        float4 param_108 = param_100;\n        float param_109 = _1062_fa_vt[4].w;\n        float4 _9276 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _9265.xy, _9265.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _9276.xy, _9276.zw), param_101.xxxx);\n        if (_1062_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1062_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1062_fa_env_horizon.w);\n    }\n    if (_1062_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1062_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9346 = fa_tex_fix(param_115, param_116);\n    float _13142 = _1062_fa_layers_a.x;\n    float _13143 = _1062_fa_layers_a.y;\n    float _13146 = _1062_fa_layers_a.z;\n    float _13145 = _1062_fa_layers_b.w;\n    float _13148 = _1062_fa_layers_c.x;\n    if (_1062_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1062_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13142 *= _9210.y;\n            _13143 *= _9210.z;\n            _13145 *= occ_t.w;\n        }\n        if (_1062_fa_layers_c.z > 1.5f)\n        {\n            _13146 *= mrt.x;\n            _13148 *= mrt.w;\n        }\n    }\n    Surface _13187 = { _8789.xyz, _8789.w, _13137, clamp(_1062_fa_pbr.x * _9073.z, 0.0f, 1.0f), clamp(_1062_fa_pbr.y * _9073.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1062_fa_maps.y * (_9210.x - 1.0f)), _1062_fa_emissive.xyz + (_1062_fa_model_emissive.xyz * _9346), _13142, _13143, _1062_fa_layers_b.xyz, _13145, _13146, _1062_fa_layers_a.w, _13148, _1062_fa_layers_c.y, _1062_fa_layers_d.xyz, _1062_fa_tr_a.x, _1062_fa_tr_a.y, _1062_fa_tr_b.xyz, _1062_fa_tr_a.z, _1062_fa_layers_e.x, _1062_fa_layers_e.y, _1062_fa_layers_e.z, _1062_fa_layers_f.xyz, _1062_fa_layers_e.w, _13160 };\n    return _13187;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _11432 = fa_light_texel(param);\n    float2 _11437;\n    if ((level & 1) == 0)\n    {\n        _11437 = _11432.xy;\n    }\n    else\n    {\n        _11437 = _11432.zw;\n    }\n    float2 _11455 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _11469 = min(floor((uv * _11455) * 0.0078125f.xx), ceil(_11455 * 0.0078125f.xx) - 1.0f.xx);\n    int _11485 = (int(_11437.x) + (int(_11469.y) * int(_11437.y))) + int(_11469.x);\n    int param_1 = (base_levels + 8) + (_11485 >> 2);\n    float4 _11493 = fa_light_texel(param_1);\n    int _11496 = _11485 & 3;\n    float _11500;\n    if (_11496 == 0)\n    {\n        _11500 = _11493.x;\n    }\n    else\n    {\n        float _11508;\n        if (_11496 == 1)\n        {\n            _11508 = _11493.y;\n        }\n        else\n        {\n            float _11516;\n            if (_11496 == 2)\n            {\n                _11516 = _11493.z;\n            }\n            else\n            {\n                _11516 = _11493.w;\n            }\n            _11508 = _11516;\n        }\n        _11500 = _11508;\n    }\n    float _11530 = max(_11500 - 1.0f, 0.0f);\n    float _11534 = floor(_11530 * 0.000244140625f);\n    float _11539 = _11530 - (_11534 * 4096.0f);\n    float _11543 = floor(_11539 * 0.015625f);\n    float2 _11559 = max(floor(g0.yz * exp2(-_11534)), 1.0f.xx);\n    return float4(((float2(_11539 - (_11543 * 64.0f), _11543) * 136.0f) + 4.0f.xx) + clamp((uv * _11559) - (min(floor(_11469 * exp2(float(level) - _11534)), ceil(_11559 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _11559);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _11606 = int(_1062_fa_retro_b.w + 0.5f);\n    int param = _11606 - 1;\n    float4 _11611 = fa_light_texel(param);\n    int param_1 = _11606;\n    float4 _11616 = fa_light_texel(param_1);\n    int param_2 = _11606 + 1;\n    float4 _11621 = fa_light_texel(param_2);\n    int param_3 = _11606 + 2;\n    float4 _11626 = fa_light_texel(param_3);\n    int param_4 = _11606 + 3;\n    float4 _11631 = fa_light_texel(param_4);\n    int param_5 = _11606 + 4;\n    float4 _11636 = fa_light_texel(param_5);\n    float4 _11642 = float4(world, 1.0f);\n    float _11649 = dot(_11616, _11642);\n    float3 _11656 = ddx(world);\n    float3 _11659 = ddy(world);\n    float2 _11664 = _11631.xy;\n    float2 _11667 = (float3(dot(_11611, _11642), _11649, dot(_11621, _11642)).xz * _11664) + 0.5f.xx;\n    bool _11671 = any(bool2(_11667.x < 0.0f.xx.x, _11667.y < 0.0f.xx.y));\n    bool _11678;\n    if (!_11671)\n    {\n        _11678 = any(bool2(_11667.x > 1.0f.xx.x, _11667.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _11678 = _11671;\n    }\n    if (_11678)\n    {\n        return;\n    }\n    float3 _11684 = _11611.xyz;\n    float3 _11688 = _11621.xyz;\n    float2 _11696 = _11626.yz;\n    float2 _11697 = (float2(dot(_11684, _11656), dot(_11688, _11656)) * _11664) * _11696;\n    float2 _11713 = (float2(dot(_11684, _11659), dot(_11688, _11659)) * _11664) * _11696;\n    float _11717 = dot(_11697, _11697);\n    float _11721 = dot(_11713, _11713);\n    float4 param_6 = _11626;\n    int param_7 = int(_11626.x + 0.5f);\n    float2 param_8 = _11667;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_11717, _11721), max(_11717, _11721) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _11631.z - 1.0f));\n    float4 _11754 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _11759 = _11754.xy - 0.5f.xx;\n    float2 _11762 = floor(_11759);\n    int2 _11763 = int2(_11762);\n    float2 _11774 = _11759 - _11762;\n    float4 _11781 = fa_emissive_tex.Load(int3(_11763, 0));\n    float4 _11789 = fa_emissive_tex.Load(int3(_11763 + int2(1, 0), 0));\n    float4 _11797 = fa_emissive_tex.Load(int3(_11763 + int2(0, 1), 0));\n    float4 _11805 = fa_emissive_tex.Load(int3(_11763 + int2(1, 1), 0));\n    int2 _11812 = _11763 + int2(int(_11626.w + 0.5f), 0);\n    float4 _11814 = fa_emissive_tex.Load(int3(_11812, 0));\n    float4 _11824 = fa_emissive_tex.Load(int3(_11812 + int2(1, 0), 0));\n    float4 _11834 = fa_emissive_tex.Load(int3(_11812 + int2(0, 1), 0));\n    float4 _11844 = fa_emissive_tex.Load(int3(_11812 + int2(1, 1), 0));\n    float _11855 = ((_11781.w * 65280.0f) + (_11814.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11864 = ((_11789.w * 65280.0f) + (_11824.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11873 = ((_11797.w * 65280.0f) + (_11834.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11882 = ((_11805.w * 65280.0f) + (_11844.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11889 = _11774.x;\n    float _11897 = _11774.y;\n    float _11900 = _11636.y;\n    float _11915 = 1.0f - smoothstep(0.0f, _1062_fa_leaf_b.w, (_11649 - (_11636.x + (lerp(lerp(_11855, _11864, _11889), lerp(_11873, _11882, _11889), _11897) * _11900))) * _11636.z);\n    if (_11915 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11926 = _11889.xxxx;\n    float4 _11936 = _11897.xxxx;\n    float4 _11937 = lerp(lerp(_11781, _11789, _11926), lerp(_11797, _11805, _11926), _11936);\n    float4 _11954 = lerp(lerp(_11814, _11824, _11926), lerp(_11834, _11844, _11926), _11936);\n    float2 _11964 = 1.0f.xx / max(_11664 * _11754.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _12002 = (_11954.xy * 2.0f) - 1.0f.xx;\n    float3 _12022 = (normalize(float3(-((lerp(_11864 - _11855, _11882 - _11873, _11897) * _11900) / _11964.x), 1.0f, -((lerp(_11873 - _11855, _11882 - _11864, _11889) * _11900) / _11964.y))) * sqrt(max(1.0f - dot(_12002, _12002), 0.0f))) + float3(_12002.x, 0.0f, _12002.y);\n    float3 _12047;\n    if (_11631.w > 0.5f)\n    {\n        float3 param_10 = _11937.xyz;\n        float param_11 = 1.0f;\n        float3 _12054 = fa_tex_fix(param_10, param_11);\n        _12047 = _12054;\n    }\n    else\n    {\n        _12047 = _11937.xyz;\n    }\n    float3 _12060 = _11915.xxx;\n    s.albedo = lerp(s.albedo, _12047, _12060);\n    s.normal = normalize(lerp(s.normal, normalize(((_11684 * _12022.x) + (_11616.xyz * _12022.y)) + (_11688 * _12022.z)), _12060));\n    s.roughness = lerp(s.roughness, _11954.z, _11915);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2346 = rect.zw - rect.xy;\n    float2 _2350 = _2346 * atlas;\n    float2 _2354 = ddx * _2350;\n    float2 _2358 = ddy * _2350;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2346), clamp(0.5f * log2(max(max(dot(_2354, _2354), dot(_2358, _2358)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2391 = _1062_fa_counts.y < 0.5f;\n    bool _2398;\n    if (!_2391)\n    {\n        _2398 = _1062_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2398 = _2391;\n    }\n    if (_2398)\n    {\n        return;\n    }\n    float3 _2404 = ddx(world_pos);\n    float3 _2407 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2411 = fa_cluster_texel(param);\n    int _2415 = int(_2411.w);\n    if (_2415 < 1)\n    {\n        return;\n    }\n    int _2425 = int(_1062_fa_counts.y + 0.5f);\n    int param_1 = _2425;\n    float4 _2429 = fa_light_texel(param_1);\n    float2 _2432 = _2429.yz;\n    int _2436 = int(_2429.w);\n    int param_2 = _2425 + 1;\n    float4 _2441 = fa_light_texel(param_2);\n    float _2442 = _2441.x;\n    int _2448 = int(_1062_fa_counts.w + 0.5f) - 1;\n    int _2452 = int(_2411.z);\n    float3 _2717;\n    for (int k = 0; k < _2415; k++)\n    {\n        int _2465 = _2452 + k;\n        int param_3 = _2436 + (_2465 >> 2);\n        int _2482 = (_2425 + 2) + (int(fa_light_texel(param_3)[_2465 & 3]) * 7);\n        int param_4 = _2482 + 6;\n        float4 _2487 = fa_light_texel(param_4);\n        if (((int(_2487.w + 0.5f) >> _2448) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2482;\n        float4 _2502 = fa_light_texel(param_5);\n        int param_6 = _2482 + 1;\n        float4 _2507 = fa_light_texel(param_6);\n        int param_7 = _2482 + 2;\n        float4 _2512 = fa_light_texel(param_7);\n        float3 _2515 = _2502.xyz;\n        float _2520 = dot(_2515, world_pos) + _2502.w;\n        float3 _2522 = _2507.xyz;\n        float _2527 = dot(_2522, world_pos) + _2507.w;\n        float3 _2529 = _2512.xyz;\n        float _2534 = dot(_2529, world_pos) + _2512.w;\n        bool _2539 = abs(_2520) > 0.5f;\n        bool _2547;\n        if (!_2539)\n        {\n            _2547 = abs(_2527) > 0.5f;\n        }\n        else\n        {\n            _2547 = _2539;\n        }\n        bool _2555;\n        if (!_2547)\n        {\n            _2555 = abs(_2534) > 0.5f;\n        }\n        else\n        {\n            _2555 = _2547;\n        }\n        if (_2555)\n        {\n            continue;\n        }\n        float _2570 = clamp(dot(geo_normal, normalize(_2529)) * _2487.z, 0.0f, 1.0f);\n        if (_2570 <= 0.0f)\n        {\n            continue;\n        }\n        float _2590 = (clamp((0.5f - abs(_2534)) * 10.0f, 0.0f, 1.0f) * _2570) * _2487.x;\n        float2 _2598 = float2(_2520 + 0.5f, 0.5f - _2527);\n        float2 _2608 = float2(dot(_2515, _2404), dot(_2522, _2404));\n        float2 _2618 = float2(dot(_2515, _2407), dot(_2522, _2407));\n        int param_8 = _2482 + 5;\n        float4 _2623 = fa_light_texel(param_8);\n        int param_9 = _2482 + 3;\n        float4 _2628 = fa_light_texel(param_9);\n        int param_10 = _2482 + 4;\n        float4 _2633 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2623.xyz;\n        bool _2643 = _2628.z > _2628.x;\n        if (_2643)\n        {\n            float4 param_11 = _2628;\n            float2 param_12 = _2598;\n            float2 param_13 = _2432;\n            float2 param_14 = _2608;\n            float2 param_15 = _2618;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2442 > 0.5f) && (_2442 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2669 = fa_dc_to_linear(param_16);\n                float4 _13256 = tx;\n                _13256.x = _2669.x;\n                _13256.y = _2669.y;\n                _13256.z = _2669.z;\n                tx = _13256;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2590 * tex_a) * _2623.w, 0.0f, 1.0f).xxx);\n        if (_2633.z > _2633.x)\n        {\n            float4 param_17 = _2633;\n            float2 param_18 = _2598;\n            float2 param_19 = _2432;\n            float2 param_20 = _2608;\n            float2 param_21 = _2618;\n            float4 _2713 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2442 > 1.5f)\n            {\n                float3 param_22 = _2713.xyz;\n                float3 _2723 = fa_dc_to_srgb(param_22);\n                _2717 = _2723;\n            }\n            else\n            {\n                _2717 = _2713.xyz;\n            }\n            float3 _2732 = (_2717 * 2.0f) - 1.0f.xxx;\n            float2 _2737 = _2732.xy * _2487.y;\n            float3 _2759 = (normalize(_2515) * _2737.x) + (normalize(_2522) * _2737.y);\n            float3 _2762 = normalize(normal);\n            normal = normalize(lerp(_2762, normalize((_2762 * max(_2732.z, 0.0500000007450580596923828125f)) + (_2759 - (_2762 * dot(_2762, _2759)))), clamp(_2590 * (_2643 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9677 = ix < org.x;\n    bool _9686;\n    if (!_9677)\n    {\n        _9686 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9686 = _9677;\n    }\n    bool _9694;\n    if (!_9686)\n    {\n        _9694 = iz < org.y;\n    }\n    else\n    {\n        _9694 = _9686;\n    }\n    bool _9703;\n    if (!_9694)\n    {\n        _9703 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9703 = _9694;\n    }\n    if (_9703)\n    {\n        return 0.0f;\n    }\n    int _9713 = ((ix & 31) * 32) + (iz & 31);\n    int _9718 = base + (_9713 >> 2);\n    float4 _9729 = fa_light_tex.Load(int3(int2(_9718 & 1023, _9718 >> 10), 0));\n    int _9732 = _9713 & 3;\n    float _9736;\n    if (_9732 == 0)\n    {\n        _9736 = _9729.x;\n    }\n    else\n    {\n        float _9744;\n        if (_9732 == 1)\n        {\n            _9744 = _9729.y;\n        }\n        else\n        {\n            float _9752;\n            if (_9732 == 2)\n            {\n                _9752 = _9729.z;\n            }\n            else\n            {\n                _9752 = _9729.w;\n            }\n            _9744 = _9752;\n        }\n        _9736 = _9744;\n    }\n    return float(y < (_9736 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1062_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9782 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9787 = _9782.xz - 0.5f.xx;\n    float2 _9790 = floor(_9787);\n    float2 _9794 = _9787 - _9790;\n    int _9798 = int(_9790.x);\n    int _9802 = int(_9790.y);\n    int _9806 = int(_1062_fa_weather3.x);\n    int2 _9814 = int2(int(_1062_fa_weather3.y), int(_1062_fa_weather3.z));\n    int param = _9798;\n    int param_1 = _9802;\n    float _9822 = _9782.y;\n    float param_2 = _9822;\n    int param_3 = _9806;\n    int2 param_4 = _9814;\n    int _9830 = _9798 + 1;\n    int param_5 = _9830;\n    int param_6 = _9802;\n    float param_7 = _9822;\n    int param_8 = _9806;\n    int2 param_9 = _9814;\n    int _9844 = _9802 + 1;\n    int param_10 = _9798;\n    int param_11 = _9844;\n    float param_12 = _9822;\n    int param_13 = _9806;\n    int2 param_14 = _9814;\n    int param_15 = _9830;\n    int param_16 = _9844;\n    float param_17 = _9822;\n    int param_18 = _9806;\n    int2 param_19 = _9814;\n    float _9874 = _9794.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9874), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9874), _9794.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1062_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9464 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9474 = _9464 + dot(_9464, _9464.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9474.x + _9474.y) * _9474.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9488 = floor(p);\n    float2 _9491 = frac(p);\n    float2 _9499 = (_9491 * _9491) * (3.0f.xx - (_9491 * 2.0f));\n    float2 _9504 = mod(_9488, period.xx);\n    float2 _9511 = mod(_9488 + 1.0f.xx, period.xx);\n    float2 param = _9504;\n    float2 param_1 = float2(_9511.x, _9504.y);\n    float _9523 = _9499.x;\n    float2 param_2 = float2(_9504.x, _9511.y);\n    float2 param_3 = _9511;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9523), lerp(fa_hash21(param_2), fa_hash21(param_3), _9523), _9499.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9566 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9566 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9574 = xz * 3.0f;\n    float2 _9580 = mod(floor(_9574), 3840.0f.xx);\n    float2 param = _9580 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9598 = frac(_9574) - 0.5f.xx;\n    float2 param_1 = _9580 + 3.0f.xx;\n    float2 param_2 = _9580 + 29.0f.xx;\n    float2 _9616 = _9598 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9580 + 17.0f.xx;\n    float _9628 = frac((_1062_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9631 = length(_9616);\n    float _9636 = _9631 - (_9628 * 0.3499999940395355224609375f);\n    return (_9616 / max(_9631, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9636 * 70.0f) * (((1.0f - _9628) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9636)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9598.x), abs(_9598.y))))) * _9566);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9890 = clamp(_1062_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9890;\n    float _9894 = clamp(_1062_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9894;\n    float _9898 = clamp(_1062_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9898;\n    if (((_9890 <= 0.0f) && (_9894 <= 0.0f)) && (_9898 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9916 = 1.0f - fa_shelter(param);\n    float _9918 = wet;\n    float _9919 = _9918 * _9916;\n    wet = _9919;\n    float _9921 = snow;\n    float _9922 = _9921 * _9916;\n    snow = _9922;\n    float _9924 = pud;\n    float _9925 = _9924 * _9916;\n    pud = _9925;\n    if (((_9919 <= 0.0f) && (_9922 <= 0.0f)) && (_9925 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9940 = s.normal;\n    float _9944 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9940).y);\n    float _9947 = s.metallic;\n    float _9949 = 1.0f - clamp(_9947, 0.0f, 1.0f);\n    float _9953 = 1.0f - _9944;\n    float _9954 = wet * _9953;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9954) * _9949));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9954);\n    float _9977 = (0.300000011920928955078125f * _9954) * _9949;\n    if (_9977 > s.clearcoat)\n    {\n        s.clearcoat = _9977;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9990;\n    if (pud > 0.0f)\n    {\n        _9990 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9990 = 0.0f;\n    }\n    if (_9990 > 0.0f)\n    {\n        float2 _10008 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10008 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10008 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10041 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9990) * _9953;\n        if (_10041 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10041.xxx);\n            float _10056 = clamp(_1062_fa_weather2.x, 0.0f, 1.0f);\n            if (_10056 > 0.0f)\n            {\n                float2 param_5 = _10008;\n                float param_6 = _10056;\n                float param_7 = fa_footprint;\n                float2 _10068 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10068.x, 0.0f, _10068.y) * _10041);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10041));\n            s.metallic *= (1.0f - _10041);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10041);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10041);\n            s.clearcoat = max(s.clearcoat, _10041);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1062_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9944 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9953;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9944);\n    s.clearcoat *= _9953;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _10157 = float(3 << rootLevel);\n    float span = _10157;\n    float3 _10163 = floor(rel / _10157.xxx);\n    bool _10166 = any(bool3(_10163.x < 0.0f.xxx.x, _10163.y < 0.0f.xxx.y, _10163.z < 0.0f.xxx.z));\n    bool _10174;\n    if (!_10166)\n    {\n        _10174 = any(bool3(_10163.x >= dims.x, _10163.y >= dims.y, _10163.z >= dims.z));\n    }\n    else\n    {\n        _10174 = _10166;\n    }\n    if (_10174)\n    {\n        return 0;\n    }\n    int _10194 = int((_10163.x + (dims.x * (_10163.y + (dims.y * _10163.z)))) + 0.5f);\n    int param = base + (_10194 / 4);\n    int code = int(fa_light_texel(param)[_10194 & 3]);\n    float3 org = _10163 * span;\n    int _10212 = rootLevel + 2;\n    for (int k = 0; (k < _10212) && (code > 0); k++)\n    {\n        float _10225 = span;\n        float _10226 = _10225 * 0.5f;\n        span = _10226;\n        float3 _10228 = org;\n        float3 _10233 = step(_10228 + _10226.xxx, rel);\n        org = _10228 + (_10233 * _10226);\n        int _10251 = int(((_10233.x + (2.0f * _10233.y)) + (4.0f * _10233.z)) + 0.5f);\n        int param_1 = (base + code) + (_10251 / 4);\n        code = int(fa_light_texel(param_1)[_10251 & 3]);\n    }\n    int _10268;\n    if (code < 0)\n    {\n        _10268 = -code;\n    }\n    else\n    {\n        _10268 = 0;\n    }\n    return _10268;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5964_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5964_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5925 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5928 = _5925.x;\n    float _5930 = _5925.z;\n    float2 e = float2(_5928, _5930);\n    if (_5925.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5930)) * ((_5928 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5928)) * ((_5930 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _10283 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _10291 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _10299 = fa_light_texel(param_2);\n    float _10303 = max(_10283.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10311 = (fa_world_pos - _10283.xyz) / _10303.xxx;\n    int _10318 = region + int(_10299.x + 0.5f);\n    int param_3 = _10318;\n    float3 param_4 = _10311;\n    float3 param_5 = _10291.xyz;\n    int param_6 = int(_10291.w + 0.5f);\n    int _10332 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10332 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _10346 = _10311 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _10350 = _10318 + _10332;\n    int param_7 = _10350;\n    float4 _10352 = fa_light_texel(param_7);\n    bool _10356 = _10352.x < 0.0f;\n    int _10359;\n    if (_10356)\n    {\n        _10359 = min(int(_10352.y + 0.5f), 8);\n    }\n    else\n    {\n        _10359 = 1;\n    }\n    float _10375 = 0.3257350027561187744140625f * n.y;\n    float _10379 = 0.3257350027561187744140625f * n.z;\n    float _10383 = 0.3257350027561187744140625f * n.x;\n    float _10391 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10398 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10408 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10415 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10429 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10439 = 8 + int(_10299.w);\n    int _10451;\n    float _10608;\n    float _10621;\n    float _10635;\n    for (int i = 0; i < _10359; i++)\n    {\n        if (_10356)\n        {\n            int param_8 = (_10350 + 1) + (i / 4);\n            _10451 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10451 = _10332;\n        }\n        float4 brick = _10352;\n        if (_10356)\n        {\n            int param_9 = _10318 + _10451;\n            brick = fa_light_texel(param_9);\n        }\n        int _10484 = int(brick.x + 0.5f);\n        int _10487 = _10484 & 15;\n        float _10491 = float(1 << _10487);\n        bool _10494 = !_10356;\n        bool _10500;\n        if (_10494)\n        {\n            _10500 = (_10484 & 16) != 0;\n        }\n        else\n        {\n            _10500 = _10494;\n        }\n        bool _10504 = (_10484 & 32) != 0;\n        float3 spot = _10311;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_10356)\n        {\n            float3 _10513 = spot;\n            float3 _10522 = clamp(_10513, brick.yzw, brick.yzw + (3.0f * _10491).xxx);\n            float _10529 = 1.0f - (length(_10513 - _10522) / _10491);\n            within = _10529;\n            spot = _10522;\n            if (!(_10529 > 0.0f))\n            {\n                continue;\n            }\n            float _10539 = 1.0f - within;\n            pull = within / max(_10539 * _10539, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10566 = (spot - brick.yzw) / _10491.xxx;\n        float3 _10569 = floor(_10566);\n        float3 _10571 = clamp(_10569, 0.0f.xxx, 2.0f.xxx);\n        float3 _10576 = clamp(_10566 - _10571, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10439; k++)\n        {\n            float _10594 = float(k & 1);\n            float _10598 = float((k >> 1) & 1);\n            float _10602 = float((k >> 2) & 1);\n            if (_10594 > 0.5f)\n            {\n                _10608 = _10576.x;\n            }\n            else\n            {\n                _10608 = 1.0f - _10576.x;\n            }\n            if (_10598 > 0.5f)\n            {\n                _10621 = _10576.y;\n            }\n            else\n            {\n                _10621 = 1.0f - _10576.y;\n            }\n            if (_10602 > 0.5f)\n            {\n                _10635 = _10576.z;\n            }\n            else\n            {\n                _10635 = 1.0f - _10576.z;\n            }\n            float w = (_10608 * _10621) * _10635;\n            float3 _10649 = _10571 + float3(_10594, _10598, _10602);\n            int _10662 = int(((_10649.x + (4.0f * _10649.y)) + (16.0f * _10649.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10318 + _10451) + 1) + (_10662 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10682 = int(blocks[_10662 & 3]);\n            if (_10682 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10682 < 0))\n            {\n                continue;\n            }\n            float2 _10710 = float2(float(_10682 % 102) * 10.0f, 1024.0f + (float(_10682 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10504)\n            {\n                float2 param_11 = _10710 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10736 = ((_10346 - (brick.yzw + (_10649 * _10491))) * _10303) - moved;\n            float _10739 = length(_10736);\n            if (_10739 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10748 = _10736 / _10739.xxx;\n                float _10755 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10748, n)) * 0.5f);\n                w *= (_10755 * _10755);\n                if (!_10500)\n                {\n                    float3 param_12 = _10748;\n                    float2 param_13 = (_10710 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10776 = fa_gi_fetch(param_13);\n                    float _10783 = min(_10739 / _10299.y, 1.0f);\n                    float _10786 = _10776.x;\n                    if (_10783 > _10786)\n                    {\n                        float _10799 = max(_10776.y - (_10786 * _10786), 0.0f);\n                        float _10804 = _10783 - _10786;\n                        float _10813 = _10799 / max(_10799 + (_10804 * _10804), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10813 * _10813) * _10813);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10710 + float2(0.5f, 10.5f);\n            float4 _10834 = fa_gi_fetch(param_14);\n            float2 param_15 = _10710 + float2(1.5f, 10.5f);\n            float4 _10840 = fa_gi_fetch(param_15);\n            float2 param_16 = _10710 + float2(2.5f, 10.5f);\n            float4 _10846 = fa_gi_fetch(param_16);\n            float2 param_17 = _10710 + float2(3.5f, 10.5f);\n            float4 _10852 = fa_gi_fetch(param_17);\n            float2 param_18 = _10710 + float2(4.5f, 10.5f);\n            float4 _10858 = fa_gi_fetch(param_18);\n            float2 param_19 = _10710 + float2(5.5f, 10.5f);\n            float4 _10864 = fa_gi_fetch(param_19);\n            float2 param_20 = _10710 + float2(6.5f, 10.5f);\n            here += ((((((((((_10834.xyz * 0.2820948064327239990234375f) + (float3(_10834.w, _10840.xy) * _10375)) + (float3(_10840.zw, _10846.x) * _10379)) + (_10846.yzw * _10383)) + (_10852.xyz * _10391)) + (float3(_10852.w, _10858.xy) * _10398)) + (float3(_10858.zw, _10864.x) * _10408)) + (_10864.yzw * _10415)) + (fa_gi_fetch(param_20).xyz * _10429)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10956 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10956 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10956 / total));\n        weights += _10956;\n        if (_10494 || (_10956 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10569, 1.0f.xxx), 2.0f);\n        }\n        if (_10356 && (_10956 > strongest))\n        {\n            strongest = _10956;\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _10299.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _11030 = !moving;\n    bool _11037;\n    if (_11030)\n    {\n        _11037 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11037 = _11030;\n    }\n    if (_11037)\n    {\n        return;\n    }\n    float4 _11042 = slot;\n    float _11044 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11042;\n    spacing = _11044;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _11053 = left * layer.w;\n    bool _11056 = !(left > 0.001000000047497451305389404296875f);\n    bool _11063;\n    if (!_11056)\n    {\n        _11063 = !(_11053 > 0.0f);\n    }\n    else\n    {\n        _11063 = _11056;\n    }\n    if (_11063)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11053);\n    left -= _11053;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _11081 = int(_1062_fa_pv.x + 0.5f);\n    int _11086 = int(_1062_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11086) && (i < 8); i++)\n    {\n        int param = _11081;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11128 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _11128;\n        if (!(_11128.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11086 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _13625;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1062_fa_cl_info.x) + int(_1062_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1062_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7602;\n    if (fa_lm.z > 0.5f)\n    {\n        _7602 = 0.0f;\n    }\n    else\n    {\n        _7602 = (1.0f - clamp(_1062_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7618 = _1062_fa_gi_px.y > 0.5f;\n    if ((_7602 >= 1.0f) && (!_7618))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7633 = fa_light_texel(param_1);\n    bool _7648;\n    if (_7618)\n    {\n        _7648 = (int(_7633.y + 0.5f) & (int(_1062_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7648 = _7618;\n    }\n    if (_7648)\n    {\n        return 0.0f;\n    }\n    bool _7653 = _7602 < 1.0f;\n    bool _7659;\n    if (_7653)\n    {\n        _7659 = _7633.w > 0.5f;\n    }\n    else\n    {\n        _7659 = _7653;\n    }\n    return _7659 ? _7602 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1309 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1322 = (c - (ru * hx)) - p;\n        float3 _1328 = ru * (2.0f * hx);\n        float _1334 = max(dot(_1328, _1328), 9.9999999392252902907785028219223e-09f);\n        float _1338 = dot(_1322, _1328);\n        float t = clamp((-_1338) / _1334, 0.0f, 1.0f);\n        if (_1309)\n        {\n            float _1353 = dot(r, _1328);\n            float _1359 = _1334 - (_1353 * _1353);\n            if (abs(_1359) > (9.9999997473787516355514526367188e-06f * _1334))\n            {\n                t = clamp(((dot(r, _1322) * _1353) - _1338) / _1359, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1322) + (_1328 * t);\n    }\n    float3 q = p;\n    float _1391 = dot(r, axis);\n    bool _1398;\n    if (_1309)\n    {\n        _1398 = abs(_1391) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1398 = _1309;\n    }\n    if (_1398)\n    {\n        float _1408 = dot(c - p, axis) / _1391;\n        if (_1408 > 0.0f)\n        {\n            q = p + (r * _1408);\n        }\n    }\n    float3 _1421 = q - c;\n    float2 xy = float2(dot(_1421, ru), dot(_1421, uu));\n    if (shape > 0.5f)\n    {\n        float _1436 = length(xy);\n        if (_1436 > hx)\n        {\n            xy *= (hx / _1436);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1104_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1104_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1229 = dot(d, right);\n    float _1233 = dot(d, up);\n    float _1244;\n    if (((_1229 * _1229) + (_1233 * _1233)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1244 = atan2(_1233, _1229) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1244 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1244 - floor(_1244)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _934 = abs(d);\n    float _936 = _934.x;\n    float _938 = _934.y;\n    bool _939 = _936 >= _938;\n    bool _947;\n    if (_939)\n    {\n        _947 = _936 >= _934.z;\n    }\n    else\n    {\n        _947 = _939;\n    }\n    int _948;\n    if (_947)\n    {\n        _948 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _961;\n        if (_938 >= _934.z)\n        {\n            _961 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _961 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _948 = _961;\n    }\n    return _948;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1155 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1168 = abs(_1155 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1174 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1174 * 4096.0f), _1174);\n    float2 param_1 = frac(_1155);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1168.x, _1168.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1474 = fa_light_base(param);\n    bool _1478 = _1062_fa_ambient.w > 4.5f;\n    int param_1 = _1474;\n    float4 _1482 = fa_light_texel(param_1);\n    int param_2 = _1474 + 1;\n    float4 _1487 = fa_light_texel(param_2);\n    float _1490 = _1487.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1500 = _1478 && (_1490 > 2.5f);\n    fa_light_is_area = _1500;\n    bool _1502 = _1490 < 0.5f;\n    float3 l;\n    if (_1502)\n    {\n        l = normalize(_1482.xyz);\n        if (_1478)\n        {\n            int param_3 = _1474 + 6;\n            float4 _1516 = fa_light_texel(param_3);\n            float _1518 = _1516.z;\n            if (_1518 > 0.5f)\n            {\n                int param_4 = _1474 + 4;\n                float4 _1526 = fa_light_texel(param_4);\n                int param_5 = _1474 + 5;\n                float4 _1531 = fa_light_texel(param_5);\n                bool _1552 = _1518 < 1.5f;\n                bool _1559;\n                if (!_1552)\n                {\n                    _1559 = _1518 > 2.5f;\n                }\n                else\n                {\n                    _1559 = _1552;\n                }\n                if (_1559)\n                {\n                    float2 param_6 = _1516.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1526.xyz) * _1526.w, (-dot(world_pos, _1531.xyz)) * _1531.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1518 > 1.5f)\n                {\n                    int param_8 = _1474 + 7;\n                    int param_9 = _1474 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1516.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1599 = _1482.xyz;\n        float3 _1601 = _1599 - world_pos;\n        float3 to_light = _1601;\n        float _1604 = length(_1601);\n        float reach = _1604;\n        bool front = true;\n        if (_1500)\n        {\n            int param_14 = _1474 + 7;\n            reach = max(_1604 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1474 + 4;\n            float4 _1627 = fa_light_texel(param_15);\n            int param_16 = _1474 + 5;\n            float4 _1632 = fa_light_texel(param_16);\n            int param_17 = _1474 + 6;\n            float4 _1637 = fa_light_texel(param_17);\n            float _1638 = _1637.w;\n            int param_18 = _1474 + 2;\n            float3 _1645 = normalize(fa_light_texel(param_18).xyz);\n            bool _1647 = _1638 > 1.5f;\n            bool _1655;\n            if (!_1647)\n            {\n                _1655 = dot(_1645, to_light) < 0.0f;\n            }\n            else\n            {\n                _1655 = _1647;\n            }\n            front = _1655;\n            float3 r = 0.0f.xxx;\n            bool _1661 = _1062_fa_stereo_px.x > 0.0f;\n            bool _1672;\n            if (_1661)\n            {\n                _1672 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n            }\n            else\n            {\n                _1672 = _1661;\n            }\n            float4 _1673;\n            if (_1672)\n            {\n                _1673 = _1062_fa_camera_pos_r;\n            }\n            else\n            {\n                _1673 = _1062_fa_camera_pos;\n            }\n            float3 _1686 = _1673.xyz - world_pos;\n            bool _1690 = dot(n, n) > 0.5f;\n            bool _1698;\n            if (_1690)\n            {\n                _1698 = dot(_1686, _1686) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1698 = _1690;\n            }\n            if (_1698)\n            {\n                r = reflect(-normalize(_1686), normalize(n));\n            }\n            float3 param_19 = _1599;\n            float3 param_20 = _1645;\n            float3 param_21 = _1627.xyz;\n            float3 param_22 = _1632.xyz;\n            float param_23 = _1627.w;\n            float param_24 = _1632.w;\n            float param_25 = _1638;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1734 = length(to_light);\n        dist = _1734;\n        l = to_light / max(_1734, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1748 = reach / max(_1482.w, 0.001000000047497451305389404296875f);\n        float _1754 = clamp(1.0f - (_1748 * _1748), 0.0f, 1.0f);\n        float _1756;\n        if (front)\n        {\n            _1756 = _1754 * _1754;\n        }\n        else\n        {\n            _1756 = 0.0f;\n        }\n        atten = _1756;\n        bool _1767 = _1490 < 2.5f;\n        if ((_1490 > 1.5f) && _1767)\n        {\n            int param_28 = _1474 + 2;\n            float4 _1775 = fa_light_texel(param_28);\n            float _1785 = _1775.w;\n            int param_29 = _1474 + 3;\n            float4 _1790 = fa_light_texel(param_29);\n            float _1791 = _1790.x;\n            float cos_inner = _1791;\n            if (_1791 > 1.5f)\n            {\n                cos_inner = lerp(_1785, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1785, cos_inner, dot(-l, normalize(_1775.xyz)));\n        }\n        if (_1478 && (_1490 < 1.5f))\n        {\n            int param_30 = _1474 + 6;\n            float4 _1815 = fa_light_texel(param_30);\n            if (_1815.z > 0.5f)\n            {\n                float3 _1823 = -to_light;\n                int param_31 = _1474 + 4;\n                int param_32 = _1474 + 5;\n                float3 _1837 = fa_light_texel(param_31).xyz;\n                float3 _1841 = fa_light_texel(param_32).xyz;\n                float3 _1850 = float3(dot(_1823, _1837), dot(_1823, _1841), dot(_1823, cross(_1837, _1841)));\n                float3 param_33 = _1850;\n                int _1854 = fa_cube_face(param_33);\n                int param_34 = _1854;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1881 = float2(dot(_1850, cross(param_35, param_36)), dot(_1850, param_36)) / max(dot(_1850, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _1885 = _1854 / 3;\n                float2 param_37 = _1815.xy + (float2(float(_1854 - (_1885 * 3)), float(_1885)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _1881.x), 0.5f - (0.5f * _1881.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1474 + 7;\n            float4 _1915 = fa_light_texel(param_39);\n            if (_1915.z > 0.5f)\n            {\n                int param_40 = _1474 + 2;\n                int param_41 = _1474 + 4;\n                int param_42 = _1474 + 5;\n                float2 param_43 = _1915.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1478 && _1767)\n            {\n                int param_48 = _1474 + 6;\n                float4 _1962 = fa_light_texel(param_48);\n                int param_49 = _1474 + 7;\n                float4 _1967 = fa_light_texel(param_49);\n                bool _1970 = _1962.z > 0.5f;\n                bool _1977;\n                if (!_1970)\n                {\n                    _1977 = _1967.z > 0.5f;\n                }\n                else\n                {\n                    _1977 = _1970;\n                }\n                if (_1977)\n                {\n                    int param_50 = _1474 + 2;\n                    float4 _1984 = fa_light_texel(param_50);\n                    float3 _1988 = normalize(_1984.xyz);\n                    int param_51 = _1474 + 4;\n                    float4 _1993 = fa_light_texel(param_51);\n                    int param_52 = _1474 + 5;\n                    float4 _1998 = fa_light_texel(param_52);\n                    if (_1970)\n                    {\n                        float3 _2006 = -to_light;\n                        float _2013 = _1984.w;\n                        float _2029 = 0.5f / max(dot(_2006, _1988) * (sqrt(max(1.0f - (_2013 * _2013), 0.0f)) / max(_2013, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _1962.xy;\n                        float2 param_54 = float2(0.5f + (dot(_2006, _1993.xyz) * _2029), 0.5f - (dot(_2006, _1998.xyz) * _2029));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1967.z > 0.5f)\n                    {\n                        float2 param_55 = _1967.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1988;\n                        float3 param_58 = _1993.xyz;\n                        float3 param_59 = _1998.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12908 = _1487.xyz * atten;\n    if (_1478)\n    {\n        _12908 *= fa_light_tint;\n    }\n    int _2098;\n    if (_1502)\n    {\n        _2098 = 0;\n    }\n    else\n    {\n        _2098 = ((_1490 > 1.5f) && (_1490 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12919 = { l, _12908, atten, 1.0f, dist, _2098 };\n    return _12919;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7954 = n < 0;\n    bool _7961;\n    if (!_7954)\n    {\n        _7961 = n >= fa_light_count();\n    }\n    else\n    {\n        _7961 = _7954;\n    }\n    if (_7961)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7969 = fa_cl_light(param);\n    int param_1 = _7969;\n    float _7973 = fa_baked_keep(param_1);\n    if (_7973 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7969;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7989 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _13125 = { _7989.direction, _7989.color * _7973, _7989.attenuation * _7973, _7989.shadow, _7989._distance, _7989.type };\n    return _13125;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5490 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5497 = fa_screen_tex.Load(int3(_5490, 0));\n    bool _5500 = _5497.w > 0.5f;\n    bool _5510;\n    if (_5500)\n    {\n        _5510 = abs(d - _5497.x) <= tol;\n    }\n    else\n    {\n        _5510 = _5500;\n    }\n    if (_5510)\n    {\n        best = min(best, mod(floor(_5497.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5490;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3687 = int(face.y + 0.5f);\n    int _3698 = 32 >> _3687;\n    int _3701 = 32 >> ((want < _3687) ? _3687 : want);\n    int n = _3701;\n    float2 _3713 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3725 = int2(clamp(floor(_3713 * float(_3701)), 0.0f.xx, float(_3701 - 1).xx));\n    int2 page = _3725;\n    int _3743 = (((((_3698 * _3698) - (_3701 * _3701)) * 4) / 3) + (_3725.y * _3701)) + _3725.x;\n    int param = int(face.x + 0.5f) + (_3743 >> 2);\n    float4 _3753 = fa_light_texel(param);\n    int _3756 = _3743 & 3;\n    float _3760;\n    if (_3756 == 0)\n    {\n        _3760 = _3753.x;\n    }\n    else\n    {\n        float _3768;\n        if (_3756 == 1)\n        {\n            _3768 = _3753.y;\n        }\n        else\n        {\n            float _3776;\n            if (_3756 == 2)\n            {\n                _3776 = _3753.z;\n            }\n            else\n            {\n                _3776 = _3753.w;\n            }\n            _3768 = _3776;\n        }\n        _3760 = _3768;\n    }\n    if (_3760 < 0.5f)\n    {\n        return -1;\n    }\n    int _3795 = int(_3760 + 0.5f);\n    int _3799 = (_3795 >> 14) & 15;\n    int _3801 = 32 >> _3799;\n    n = _3801;\n    float _3804 = float(_3801);\n    page = int2(clamp(floor(_3713 * _3804), 0.0f.xx, float(_3801 - 1).xx));\n    int _3816 = (_3795 & 16383) - 1;\n    int _3821 = int(_2853_fa_vsm_az.w + 0.5f);\n    float _3832 = ((2.0f * face.z) * q.z) / (_3804 * 128.0f);\n    float _3837;\n    if (biases.y > 0.0f)\n    {\n        _3837 = biases.y;\n    }\n    else\n    {\n        _3837 = 1.5f * _3832;\n    }\n    float3 _3851 = q + (dq * _3837);\n    float _3859 = _3851.z;\n    int _3879 = _3816 / _3821;\n    float2 _3889 = float2(float(_3816 - (_3879 * _3821)), float(_3879)) * 136.0f;\n    uv = ((_3889 + 4.0f.xx) + clamp(((((_3851.xy / ((2.0f * face.z) * max(_3859, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2853_fa_vsm_atlas.xy;\n    rect = float4((_3889 + 0.5f.xx) / _2853_fa_vsm_atlas.xy, (_3889 + 135.5f.xx) / _2853_fa_vsm_atlas.xy);\n    float _3919;\n    if (biases.x > 0.0f)\n    {\n        _3919 = biases.x;\n    }\n    else\n    {\n        _3919 = 1.5f * _3832;\n    }\n    z = float4(_3859 - (_3919 * (1.0f + (0.5f * biases.z))), _3832, (_3832 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3795 >> 18);\n    return _3799;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2900 = fa_shadow_depth(param, param_1);\n    float _2904;\n    if (conv.x < 0.5f)\n    {\n        _2904 = _2900;\n    }\n    else\n    {\n        _2904 = (conv.y * conv.z) / (conv.z - (_2900 * (conv.z - conv.y)));\n    }\n    return _2904;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2802;\n    if (gl_FragCoord.x >= _1062_fa_stereo_px.x)\n    {\n        _2802 = _1062_fa_stereo_px.x;\n    }\n    else\n    {\n        _2802 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2802, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2950 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2956 = float2(cos(_2950), sin(_2950));\n    float2 dir = _2956;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2965;\n        if (k < 0.0f)\n        {\n            _2965 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2965 = k;\n        }\n        float _2988 = clamp((_2965 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3006 = sqrt((float(i) + 0.5f) * 0.0625f) * _2988;\n            float2 param_3 = uv + (dir * (_2853_fa_shadow_bias.zw * _3006));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3020 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3020 < (zr - (_3006 * plane)))\n            {\n                sum += _3020;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3048 = sum / cnt;\n        float _3058;\n        if (k < 0.0f)\n        {\n            _3058 = (-k) / max(_3048, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3058 = k;\n        }\n        fa_shadow_want = ((max(zr - _3048, 0.0f) * unit) * _3058) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2956;\n    }\n    float lit = 0.0f;\n    int _3092 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3092; i_1++)\n    {\n        float _3111 = sqrt((float(i_1) + 0.5f) / float(_3092)) * radius;\n        float2 param_7 = uv + (dir * (_2853_fa_shadow_bias.zw * _3111));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3111 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3092);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3953 = _1062_fa_pbr.z < 0.5f;\n    bool _3960;\n    if (!_3953)\n    {\n        _3960 = _2853_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3960 = _3953;\n    }\n    if (_3960)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2853_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3973 = fa_light_texel(param);\n    float _3974 = _3973.x;\n    if (_3974 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3983 = int(_3974 + 0.5f);\n    int param_1 = _3983;\n    float4 _3987 = fa_light_texel(param_1);\n    int param_2 = _3983 + 1;\n    float4 _3992 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3995 = _3987.y;\n    if (_3995 > 0.0f)\n    {\n        float _4012 = 1.0f - smoothstep(0.75f * _3995, _3995, length(world - _2853_fa_shadow_eye.xyz));\n        fade = _4012;\n        if (_4012 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _4020 = _3987.x;\n    bool _4021 = _4020 > 2.5f;\n    int face = 0;\n    bool _4025 = _4020 > 3.5f;\n    bool _4037;\n    if (!_4025)\n    {\n        bool _4030 = !_4021;\n        bool _4036;\n        if (_4030)\n        {\n            _4036 = _4020 > 1.5f;\n        }\n        else\n        {\n            _4036 = _4030;\n        }\n        _4037 = _4036;\n    }\n    else\n    {\n        _4037 = _4025;\n    }\n    if (_4037)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4051 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4057 = sqrt(1.0f - (_4051 * _4051));\n    int _4062 = int(_3987.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4021)\n    {\n        int param_4 = _3983 + 2;\n        float4 _4081 = fa_light_texel(param_4);\n        int param_5 = (_3983 + 3) + face;\n        float4 _4088 = fa_light_texel(param_5);\n        if (_4088.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4099 = world - lpos;\n        float3 axis;\n        if (_4025)\n        {\n            int param_6 = face;\n            float3 param_7 = _4099;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4057;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3983 + 4;\n            float3 _4129 = fa_light_texel(param_12).xyz;\n            int param_13 = _3983 + 5;\n            float3 _4135 = fa_light_texel(param_13).xyz;\n            int param_14 = _3983 + 6;\n            float3 _4141 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4099, _4129), dot(_4099, _4135), dot(_4099, _4141));\n            float3 _4161 = float3(dot(n, _4129), dot(n, _4135), dot(n, _4141));\n            axis = _4161;\n            dq = _4161 * _4057;\n        }\n        planes = _4081.xy;\n        bool _4171 = q.z < _4081.x;\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = q.z > planes.y;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4193;\n        if (!_4180)\n        {\n            _4193 = abs(q.x) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4193 = _4180;\n        }\n        bool _4206;\n        if (!_4193)\n        {\n            _4206 = abs(q.y) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4206 = _4193;\n        }\n        if (_4206)\n        {\n            return 1.0f;\n        }\n        float _4213 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3992.xy, min(sqrt(1.0f - (_4213 * _4213)) / max(abs(dot(n, _4099)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4088.xy, _4081.w, 0.0f);\n        int _4286 = clamp(int(floor(log2(max(max((_2853_fa_vsm_sel.x * dot(world - _2853_fa_shadow_eye.xyz, _2853_fa_shadow_fwd.xyz)) + _2853_fa_vsm_sel.y, 0.0f) / max(_4081.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3992.z)), int(_4088.z + 0.5f), 5);\n        own = _4286;\n        bool _4291 = (_4062 == 2) && (_4286 < 5);\n        wide = _4291;\n        tries = _4291 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4300 = (_3983 + 2) + (face * 6);\n        int param_15 = _4300;\n        int param_16 = _4300 + 1;\n        int param_17 = _4300 + 3;\n        float4 _4314 = fa_light_texel(param_17);\n        int param_18 = _4300 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4300 + 5;\n        float4 _4323 = fa_light_texel(param_19);\n        float _4335 = _4323.x * max(dot(_4314, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4352 = clamp(dot(n, _4314.xyz), -1.0f, 1.0f);\n        float _4371 = min(sqrt(1.0f - (_4352 * _4352)) / max(abs(dot(n, world - lpos)) / max(dot(_4314, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4374 = _3992.y;\n        float _4376;\n        if (_4374 > 0.0f)\n        {\n            _4376 = _4374;\n        }\n        else\n        {\n            _4376 = 1.5f * _4335;\n        }\n        float4 _4396 = float4(world + (n * (_4376 * _4057)), 1.0f);\n        float _4400 = dot(_4314, _4396);\n        if (_4400 < _4323.y)\n        {\n            return 1.0f;\n        }\n        float2 _4417 = float2(dot(fa_light_texel(param_15), _4396), dot(fa_light_texel(param_16), _4396)) / _4400.xx;\n        uv = _4417;\n        bool _4422 = _4417.x < rect.x;\n        bool _4431;\n        if (!_4422)\n        {\n            _4431 = uv.x > rect.z;\n        }\n        else\n        {\n            _4431 = _4422;\n        }\n        bool _4440;\n        if (!_4431)\n        {\n            _4440 = uv.y < rect.y;\n        }\n        else\n        {\n            _4440 = _4431;\n        }\n        bool _4449;\n        if (!_4440)\n        {\n            _4449 = uv.y > rect.w;\n        }\n        else\n        {\n            _4449 = _4440;\n        }\n        if (_4449)\n        {\n            return 1.0f;\n        }\n        float _4455 = _3992.x;\n        float _4457;\n        if (_4455 > 0.0f)\n        {\n            _4457 = _4455;\n        }\n        else\n        {\n            _4457 = 1.5f * _4335;\n        }\n        z = float4(_4400 - (_4457 * (1.0f + (0.5f * _4371))), _4335, (_4335 * min(_4371, 3.0f)) * 0.5f, 0.0f);\n        planes = _4323.yz;\n    }\n    float s = -1.0f;\n    int _4497;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4529;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4021)\n        {\n            if (wide)\n            {\n                _4497 = min((own + 2), 5);\n            }\n            else\n            {\n                _4497 = own;\n            }\n            int param_20 = _4497;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4518 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4518;\n            if (_4518 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4529 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4529 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4062;\n        float param_37 = _3987.w;\n        float param_38 = _4529;\n        float _4572 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4572 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4572;\n        if (_4021)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4592;\n    if (s < 0.0f)\n    {\n        _4592 = 1.0f;\n    }\n    else\n    {\n        _4592 = lerp(1.0f, s, fade);\n    }\n    return _4592;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5530 = _1062_fa_ct_b.w > 0.5f;\n    bool _5536;\n    if (_5530)\n    {\n        _5536 = _1062_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5536 = _5530;\n    }\n    bool _5542;\n    if (_5536)\n    {\n        _5542 = _2853_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5542 = _5536;\n    }\n    if (_5542)\n    {\n        int param = (int(_2853_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5554 = fa_light_texel(param);\n        float _5555 = _5554.z;\n        if (_5555 > 0.5f)\n        {\n            traced = true;\n            float _5568 = dot(_1062_fa_ct_fwd.xyz, world) + _1062_fa_ct_fwd.w;\n            float _5573 = fa_rt_slope;\n            float _5574 = ((0.00200000009499490261077880859375f * _5568) + 0.00999999977648258209228515625f) + _5573;\n            float4 _5580 = float4(world, 1.0f);\n            float _5585 = dot(_1062_fa_ct_vpw, _5580);\n            if (_5585 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5602 = float2(dot(_1062_fa_ct_vpx, _5580), dot(_1062_fa_ct_vpy, _5580)) / _5585.xx;\n                float _5607 = (_5602.x * 0.5f) + 0.5f;\n                float _5611;\n                if (_1062_fa_ct_a.y > 0.5f)\n                {\n                    _5611 = (_5602.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5611 = 0.5f - (_5602.y * 0.5f);\n                }\n                bool _5627 = _5607 >= 0.0f;\n                bool _5633;\n                if (_5627)\n                {\n                    _5633 = _5607 < 1.0f;\n                }\n                else\n                {\n                    _5633 = _5627;\n                }\n                bool _5639;\n                if (_5633)\n                {\n                    _5639 = _5611 >= 0.0f;\n                }\n                else\n                {\n                    _5639 = _5633;\n                }\n                bool _5645;\n                if (_5639)\n                {\n                    _5645 = _5611 < 1.0f;\n                }\n                else\n                {\n                    _5645 = _5639;\n                }\n                if (_5645)\n                {\n                    int2 _5652 = int2(_1062_fa_ct_a.zw);\n                    int2 _5663 = clamp(int2(float2(_5607, _5611) * _1062_fa_ct_a.zw), int2(0, 0), _5652 - int2(1, 1));\n                    bool _5666 = _5555 < 1.5f;\n                    float _5667;\n                    if (_5666)\n                    {\n                        _5667 = 1.0f;\n                    }\n                    else\n                    {\n                        _5667 = (_5555 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5681 = fa_screen_tex.Load(int3(_5663, 0));\n                    bool _5684 = _5681.w > 0.5f;\n                    bool _5694;\n                    if (_5684)\n                    {\n                        _5694 = abs(_5568 - _5681.x) <= _5574;\n                    }\n                    else\n                    {\n                        _5694 = _5684;\n                    }\n                    if (_5694)\n                    {\n                        best = mod(floor(_5681.z / _5667), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5663;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5663 + int2(-1, -1);\n                        int2 param_2 = _5652;\n                        float param_3 = _5568;\n                        float param_4 = _5574;\n                        float param_5 = _5667;\n                        float param_6 = best;\n                        float _5719 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5719;\n                        int2 param_7 = _5663 + int2(0, -1);\n                        int2 param_8 = _5652;\n                        float param_9 = _5568;\n                        float param_10 = _5574;\n                        float param_11 = _5667;\n                        float param_12 = _5719;\n                        float _5734 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5734;\n                        int2 param_13 = _5663 + int2(1, -1);\n                        int2 param_14 = _5652;\n                        float param_15 = _5568;\n                        float param_16 = _5574;\n                        float param_17 = _5667;\n                        float param_18 = _5734;\n                        float _5749 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5749;\n                        int2 param_19 = _5663 + int2(-1, 0);\n                        int2 param_20 = _5652;\n                        float param_21 = _5568;\n                        float param_22 = _5574;\n                        float param_23 = _5667;\n                        float param_24 = _5749;\n                        float _5764 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5764;\n                        int2 param_25 = _5663 + int2(1, 0);\n                        int2 param_26 = _5652;\n                        float param_27 = _5568;\n                        float param_28 = _5574;\n                        float param_29 = _5667;\n                        float param_30 = _5764;\n                        float _5779 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5779;\n                        int2 param_31 = _5663 + int2(-1, 1);\n                        int2 param_32 = _5652;\n                        float param_33 = _5568;\n                        float param_34 = _5574;\n                        float param_35 = _5667;\n                        float param_36 = _5779;\n                        float _5794 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5794;\n                        int2 param_37 = _5663 + int2(0, 1);\n                        int2 param_38 = _5652;\n                        float param_39 = _5568;\n                        float param_40 = _5574;\n                        float param_41 = _5667;\n                        float param_42 = _5794;\n                        float _5809 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5809;\n                        int2 param_43 = _5663 + int2(1, 1);\n                        int2 param_44 = _5652;\n                        float param_45 = _5568;\n                        float param_46 = _5574;\n                        float param_47 = _5667;\n                        float param_48 = _5809;\n                        float _5824 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5824;\n                    }\n                    if ((_1062_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5843 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5652.x, 0), 0));\n                        float _5847;\n                        if (_5666)\n                        {\n                            _5847 = _5843.y;\n                        }\n                        else\n                        {\n                            float _5855;\n                            if (_5555 < 2.5f)\n                            {\n                                _5855 = _5843.z;\n                            }\n                            else\n                            {\n                                _5855 = _5843.w;\n                            }\n                            _5847 = _5855;\n                        }\n                        if (_5847 < 16777214.0f)\n                        {\n                            float param_49 = _5847;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5874 = !traced;\n    bool _5881;\n    if (!_5874)\n    {\n        _5881 = _1062_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5881 = _5874;\n    }\n    if (_5881)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5894 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5894;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2841;\n    if (i == 0)\n    {\n        _2841 = _2853_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2859;\n        if (i == 1)\n        {\n            _2859 = _2853_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2867;\n            if (i == 2)\n            {\n                _2867 = _2853_fa_shadow_split.z;\n            }\n            else\n            {\n                _2867 = _2853_fa_shadow_split.w;\n            }\n            _2859 = _2867;\n        }\n        _2841 = _2859;\n    }\n    return _2841;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3157 = max(_2853_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3162 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3168 = sqrt(1.0f - (_3162 * _3162));\n    float _3176 = min(_3168 / max(_3162, 0.20000000298023223876953125f), 4.0f);\n    float _3181;\n    if (_2853_fa_shadow_bias.y > 0.0f)\n    {\n        _3181 = _2853_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3181 = 1.5f * _2853_fa_shadow_info[ci].x;\n    }\n    float4 _3206 = mul(float4(world + (n * (_3181 * _3168)), 1.0f), _2853_fa_shadow_mat[ci]);\n    rect = _2853_fa_shadow_rect[ci];\n    uv = _3206.xy;\n    z = 0.0f.xxxx;\n    float _3214 = _3206.x;\n    bool _3217 = _3214 < rect.x;\n    bool _3226;\n    if (!_3217)\n    {\n        _3226 = _3214 > rect.z;\n    }\n    else\n    {\n        _3226 = _3217;\n    }\n    bool _3235;\n    if (!_3226)\n    {\n        _3235 = _3206.y < rect.y;\n    }\n    else\n    {\n        _3235 = _3226;\n    }\n    bool _3244;\n    if (!_3235)\n    {\n        _3244 = _3206.y > rect.w;\n    }\n    else\n    {\n        _3244 = _3235;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3206.z > 1.0f;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    if (_3251)\n    {\n        return false;\n    }\n    float _3260;\n    if (_2853_fa_shadow_bias.x > 0.0f)\n    {\n        _3260 = _2853_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3260 = 1.5f * _2853_fa_shadow_info[ci].x;\n    }\n    z = float4(_3206.z - ((_3260 * (1.0f + (0.5f * _3176))) / _3157), _2853_fa_shadow_info[ci].x, _3157, ((_2853_fa_shadow_info[ci].x * min(_3176, 3.0f)) * 0.5f) / _3157);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2853_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3310 = fa_vsm_texel(param);\n    int _3313 = entry & 3;\n    float _3316;\n    if (_3313 == 0)\n    {\n        _3316 = _3310.x;\n    }\n    else\n    {\n        float _3324;\n        if (_3313 == 1)\n        {\n            _3324 = _3310.y;\n        }\n        else\n        {\n            float _3332;\n            if (_3313 == 2)\n            {\n                _3332 = _3310.z;\n            }\n            else\n            {\n                _3332 = _3310.w;\n            }\n            _3324 = _3332;\n        }\n        _3316 = _3324;\n    }\n    return _3316;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3359 = 0.125f * exp2(float(level));\n    float _3365 = exp2(float(got - level));\n    float _3388 = _3359 * _3365;\n    return float4(_2853_fa_vsm_win[got].xy + (floor((page + floor(((_2853_fa_vsm_win[level].xy - _2853_fa_vsm_win[got].xy) / _3359.xx) + 0.5f.xx)) / _3365.xx) * _3388), _3388, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3407 = 0.125f * exp2(float(level));\n    float2 _3416 = floor((at - _2853_fa_vsm_win[level].xy) / _3407.xx);\n    float _3418 = _3416.x;\n    bool _3419 = _3418 < 0.0f;\n    bool _3426;\n    if (!_3419)\n    {\n        _3426 = _3416.y < 0.0f;\n    }\n    else\n    {\n        _3426 = _3419;\n    }\n    bool _3433;\n    if (!_3426)\n    {\n        _3433 = _3418 >= 64.0f;\n    }\n    else\n    {\n        _3433 = _3426;\n    }\n    bool _3440;\n    if (!_3433)\n    {\n        _3440 = _3416.y >= 64.0f;\n    }\n    else\n    {\n        _3440 = _3433;\n    }\n    if (_3440)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3456 = (int2(_2853_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3416)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3456.y * 64) + _3456.x;\n    float _3468 = fa_vsm_entry(param, param_1);\n    if (_3468 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3480 = (int(_3468 + 0.5f) >> 14) & 15;\n    if (_3480 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3480;\n        float2 param_4 = _3416;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3468);\n    }\n    return float4(_2853_fa_vsm_win[level].xy + (_3416 * _3407), _3407, _3468);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3517 = int(found.w + 0.5f);\n    int _3525 = (_3517 & 16383) - 1;\n    int _3531 = int(_2853_fa_vsm_az.w + 0.5f);\n    float _3535 = found.z * 0.0078125f;\n    float _3540;\n    if (_2853_fa_shadow_bias.y > 0.0f)\n    {\n        _3540 = _2853_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3540 = found.z * 0.01171875f;\n    }\n    float _3553 = _3540 * b.z;\n    int _3579 = _3525 / _3531;\n    float2 _3590 = float2(float(_3525 - (_3579 * _3531)), float(_3579)) * 136.0f;\n    uv = ((_3590 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3553)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2853_fa_vsm_atlas.xy;\n    rect = float4((_3590 + 0.5f.xx) / _2853_fa_vsm_atlas.xy, (_3590 + 135.5f.xx) / _2853_fa_vsm_atlas.xy);\n    float _3624 = max(_2853_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3629;\n    if (_2853_fa_shadow_bias.x > 0.0f)\n    {\n        _3629 = _2853_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3629 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3553)) - _2853_fa_vsm_ax.w) * _2853_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3629 * (1.0f + (0.5f * b.w))) / _3624), _3535, _3624, ((_3535 * min(b.w, 3.0f)) * 0.5f) / _3624);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return (_3517 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1062_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4612 = int(_2853_fa_shadow_cfg.x + 0.5f);\n    if (_4612 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4621 = _2853_fa_shadow_lcfg.y > 0.5f;\n    float _4631 = dot(world - _2853_fa_shadow_eye.xyz, _2853_fa_shadow_fwd.xyz);\n    float _4634;\n    if (_4621)\n    {\n        _4634 = _2853_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4612 - 1;\n        _4634 = fa_shadow_split_at(param);\n    }\n    if (_4631 > _4634)\n    {\n        return 1.0f;\n    }\n    int _4656 = int(_2853_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4621)\n    {\n        int _4673 = int(_2853_fa_vsm_sel.w + 0.5f);\n        float _4688 = log2(max(((_2853_fa_vsm_sel.x * _4631) + _2853_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2853_fa_vsm_sel.z;\n        int _4693 = clamp(int(floor(_4688)), 0, _4673);\n        own = _4693;\n        if (((_2853_fa_shadow_cfg.y > 0.0f) && (_4688 > 0.0f)) && (_4693 < _4673))\n        {\n            t = clamp((frac(_4688) - (1.0f - _2853_fa_shadow_cfg.y)) / _2853_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4718 = (_4656 == 2) && (own < _4673);\n        wide = _4718;\n        int _4720;\n        if (_4718)\n        {\n            _4720 = min((own + 2), _4673);\n        }\n        else\n        {\n            _4720 = own;\n        }\n        m = _4720;\n        end = _4673 + 1;\n        tries = _4673 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4736 = _4612 > 1;\n        bool _4743;\n        if (_4736)\n        {\n            _4743 = _4631 > _2853_fa_shadow_split.x;\n        }\n        else\n        {\n            _4743 = _4736;\n        }\n        if (_4743)\n        {\n            m = 1;\n        }\n        bool _4747 = _4612 > 2;\n        bool _4754;\n        if (_4747)\n        {\n            _4754 = _4631 > _2853_fa_shadow_split.y;\n        }\n        else\n        {\n            _4754 = _4747;\n        }\n        if (_4754)\n        {\n            m = 2;\n        }\n        bool _4758 = _4612 > 3;\n        bool _4765;\n        if (_4758)\n        {\n            _4765 = _4631 > _2853_fa_shadow_split.z;\n        }\n        else\n        {\n            _4765 = _4758;\n        }\n        if (_4765)\n        {\n            m = 3;\n        }\n        int _4769 = min(_4612, 4);\n        end = _4769;\n        tries = _4769;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4621)\n    {\n        pa = float4(dot(world, _2853_fa_vsm_ax.xyz), dot(world, _2853_fa_vsm_ay.xyz), dot(n, _2853_fa_vsm_ax.xyz), dot(n, _2853_fa_vsm_ay.xyz));\n        float _4805 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4811 = sqrt(1.0f - (_4805 * _4805));\n        pb = float4(dot(world, _2853_fa_vsm_az.xyz), dot(n, _2853_fa_vsm_az.xyz), _4811, min(_4811 / max(_4805, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4904;\n    int _4975;\n    float _5003;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4621)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4858 = fa_vsm_page_at(param_1, param_2);\n            float _4860 = _4858.w;\n            bool _4861 = _4860 >= 0.0f;\n            has = _4861;\n            none = (_4860 > (-1.5f)) && (!_4861);\n            if (_4861)\n            {\n                float4 param_3 = _4858;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4881 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4881;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4897 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4897;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4904 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4904 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4656;\n            float param_25 = _2853_fa_shadow_cfg.w;\n            float param_26 = _4904;\n            float _4946 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4946;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4975 = end;\n            }\n            else\n            {\n                _4975 = m + 1;\n            }\n            m = _4975;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4621)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2853_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5003 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5003 = _2853_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5022 = _2853_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _5003, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4631 - (fa_shadow_split_at(param_29) - _5022)) / _5022, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4621)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4621)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5071 = max(_2853_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2853_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4631 - (_2853_fa_shadow_split.x - _5071)) / _5071, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5092;\n        if ((found + 1) < _4612)\n        {\n            _5092 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5092 = 1.0f;\n        }\n        s = lerp(s, _5092, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5282 = _1062_fa_ct_b.y > 0.5f;\n    bool _5288;\n    if (_5282)\n    {\n        _5288 = _1062_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5288 = _5282;\n    }\n    if (_5288)\n    {\n        float _5302 = dot(_1062_fa_ct_fwd.xyz, fa_world_pos) + _1062_fa_ct_fwd.w;\n        float4 _5310 = float4(fa_world_pos, 1.0f);\n        float _5316 = dot(_1062_fa_ct_vpw, _5310);\n        if (_5316 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5335 = float2(dot(_1062_fa_ct_vpx, _5310), dot(_1062_fa_ct_vpy, _5310)) / _5316.xx;\n            float _5340 = (_5335.x * 0.5f) + 0.5f;\n            float _5344;\n            if (_1062_fa_ct_a.y > 0.5f)\n            {\n                _5344 = (_5335.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5344 = 0.5f - (_5335.y * 0.5f);\n            }\n            bool _5360 = _5340 >= 0.0f;\n            bool _5366;\n            if (_5360)\n            {\n                _5366 = _5340 < 1.0f;\n            }\n            else\n            {\n                _5366 = _5360;\n            }\n            bool _5372;\n            if (_5366)\n            {\n                _5372 = _5344 >= 0.0f;\n            }\n            else\n            {\n                _5372 = _5366;\n            }\n            bool _5378;\n            if (_5372)\n            {\n                _5378 = _5344 < 1.0f;\n            }\n            else\n            {\n                _5378 = _5372;\n            }\n            if (_5378)\n            {\n                int2 _5394 = clamp(int2(float2(_5340, _5344) * _1062_fa_ct_a.zw), int2(0, 0), int2(_1062_fa_ct_a.zw) - int2(1, 1));\n                float4 _5401 = fa_screen_tex.Load(int3(_5394, 0));\n                bool _5404 = _5401.w > 0.5f;\n                bool _5420;\n                if (_5404)\n                {\n                    _5420 = abs(_5302 - _5401.x) <= (((0.00200000009499490261077880859375f * _5302) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5420 = _5404;\n                }\n                if (_5420)\n                {\n                    rt_hit = true;\n                    rt_vis = _5401.y;\n                    if (_1062_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5440 = fa_screen_tex.Load(int3(_5394 + int2(int(_1062_fa_ct_a.z), 0), 0));\n                        float _5441 = _5440.x;\n                        if (_5441 < 16777214.0f)\n                        {\n                            float param = _5441;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5454 = _1062_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5454)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5467 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5467;\n    }\n    if (rt_hit)\n    {\n        float _5472;\n        if (_5454)\n        {\n            _5472 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5472 = rt_vis;\n        }\n        return _5472;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7329 = _1062_fa_ct_a.x < 0.5f;\n    bool _7336;\n    if (!_7329)\n    {\n        _7336 = _2853_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7336 = _7329;\n    }\n    if (_7336)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2853_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7349 = fa_light_texel(param);\n    float _7350 = _7349.y;\n    float len = _7350;\n    if (_7350 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7360 = _1062_fa_stereo_px.x > 0.0f;\n    bool _7368;\n    if (_7360)\n    {\n        _7368 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n    }\n    else\n    {\n        _7368 = _7360;\n    }\n    float4 _7369;\n    if (_7368)\n    {\n        _7369 = _1062_fa_camera_pos_r;\n    }\n    else\n    {\n        _7369 = _1062_fa_camera_pos;\n    }\n    float _7380 = length(world - _7369.xyz);\n    float _7389 = 1.0f - smoothstep(0.5f * _1062_fa_ct_b.x, _1062_fa_ct_b.x, _7380);\n    if (_7389 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7395 = len;\n    float _7398 = min(_7395, 0.89999997615814208984375f * dist);\n    len = _7398;\n    float _7403 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7380);\n    float _7408 = _7403 + (0.5f * _7398);\n    float3 _7414 = world + (gn * _7403);\n    float _7416 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7477;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7431 = (float(k) + _7416) * 0.083333335816860198974609375f;\n        float3 _7439 = _7414 + (l * (_7431 * len));\n        float4 _7445 = float4(_7439, 1.0f);\n        float _7450 = dot(_1062_fa_ct_vpw, _7445);\n        if (_7450 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7468 = float2(dot(_1062_fa_ct_vpx, _7445), dot(_1062_fa_ct_vpy, _7445)) / _7450.xx;\n        float _7472 = _7468.x * 0.5f;\n        float _7473 = _7472 + 0.5f;\n        if (_1062_fa_ct_a.y > 0.5f)\n        {\n            _7477 = (_7468.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7477 = 0.5f - (_7468.y * 0.5f);\n        }\n        bool _7493 = _7473 < 0.0f;\n        bool _7500;\n        if (!_7493)\n        {\n            _7500 = _7473 >= 1.0f;\n        }\n        else\n        {\n            _7500 = _7493;\n        }\n        bool _7507;\n        if (!_7500)\n        {\n            _7507 = _7477 < 0.0f;\n        }\n        else\n        {\n            _7507 = _7500;\n        }\n        bool _7514;\n        if (!_7507)\n        {\n            _7514 = _7477 >= 1.0f;\n        }\n        else\n        {\n            _7514 = _7507;\n        }\n        if (_7514)\n        {\n            break;\n        }\n        float4 _7538 = fa_screen_tex.Load(int3(clamp(int2(float2(_7473, _7477) * _1062_fa_ct_a.zw), int2(0, 0), int2(_1062_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7538.w < 0.5f)\n        {\n            continue;\n        }\n        float _7556 = (dot(_1062_fa_ct_fwd.xyz, _7439) + _1062_fa_ct_fwd.w) - _7538.x;\n        if ((_7556 > _7403) && (_7556 < _7408))\n        {\n            occ = max(occ, (1.0f - (_7431 * _7431)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7473, 0.5f - _7472), min(_7477, 1.0f - _7477))));\n        }\n    }\n    return 1.0f - (occ * _7389);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7726 = fa_baked_keep(param);\n    if (_7726 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13087 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13087;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7752 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13089 = _7752.color;\n    float _13090 = _7752.attenuation;\n    float _13091 = _7752.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7756 = shadow_always || fa_light_is_area;\n    bool _7763;\n    if (!_7756)\n    {\n        _7763 = _2853_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7763 = _7756;\n    }\n    bool _7772;\n    if (!_7763)\n    {\n        _7772 = dot(seen, _7752.direction) > 0.0f;\n    }\n    else\n    {\n        _7772 = _7763;\n    }\n    bool _7781;\n    if (!_7772)\n    {\n        _7781 = dot(coat, _7752.direction) > 0.0f;\n    }\n    else\n    {\n        _7781 = _7772;\n    }\n    bool _7788;\n    if (_7781)\n    {\n        _7788 = _7752.type == 0;\n    }\n    else\n    {\n        _7788 = _7781;\n    }\n    if (_7788 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7752.direction;\n        float _7799 = fa_shadow_factor(param_5, param_6);\n        _13091 = _7799;\n        _13089 = (_13089 * _7799) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7816;\n        if (_7781)\n        {\n            _7816 = _7752.type != 0;\n        }\n        else\n        {\n            _7816 = _7781;\n        }\n        bool _7822;\n        if (_7816)\n        {\n            _7822 = _13090 > 0.0f;\n        }\n        else\n        {\n            _7822 = _7816;\n        }\n        if (_7822)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7752.direction;\n            float _7841 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13091 = _7841;\n            _13089 = (_13089 * _7841) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7860;\n    if (_7781)\n    {\n        _7860 = _1062_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7860 = _7781;\n    }\n    bool _7866;\n    if (_7860)\n    {\n        _7866 = _13090 > 0.0f;\n    }\n    else\n    {\n        _7866 = _7860;\n    }\n    if (_7866)\n    {\n        float _7873;\n        if (_7752.type == 0)\n        {\n            _7873 = 1000000000.0f;\n        }\n        else\n        {\n            _7873 = _7752._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7752.direction;\n        float param_18 = _7873;\n        float _7891 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13091 *= _7891;\n        _13089 *= _7891;\n    }\n    float _7904 = _13090;\n    float _7905 = _7904 * _7726;\n    _13090 = _7905;\n    float3 _7909 = _13089;\n    float3 _7910 = _7909 * _7726;\n    _13089 = _7910;\n    LightSample _13106 = { _7752.direction, _7910, _7905, _13091, _7752._distance, _7752.type };\n    return _13106;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7921 = n < 0;\n    bool _7928;\n    if (!_7921)\n    {\n        _7928 = n >= fa_light_count();\n    }\n    else\n    {\n        _7928 = _7921;\n    }\n    if (_7928)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7950 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7950;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6566 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6574 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6577 = int(_6566);\n    int _6580 = int(_6574);\n    float _6590 = _6574 - float(_6580);\n    int _6645 = (_6577 * 9) + _6580;\n    int _6665 = ((_6577 + 1) * 9) + _6580;\n    return lerp(lerp(_6641[_6645], _6641[_6645 + 1], _6590), lerp(_6641[_6665], _6641[_6665 + 1], _6590), _6566 - float(_6577));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12920 = false;\n    float _12921 = 1.0f;\n    float _12922 = 1.0f;\n    float _12923 = 1.0f;\n    float _12924 = 0.0f;\n    float _12925 = 0.0f;\n    float _12926 = 0.0f;\n    float _12927 = 0.0f;\n    float _12929 = 1.0f;\n    bool _12930 = false;\n    float3 _12931 = 0.0f.xxx;\n    float _12932 = 1.0f;\n    float _12933 = 1.0f;\n    float _12934 = 1.0f;\n    float _12935 = 0.0f;\n    float _12936 = 0.0f;\n    float3 _12937 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12938 = float3(0.0f, 0.0f, 1.0f);\n    float _12939 = 1.0f;\n    float _12940 = 1.0f;\n    bool _12941 = false;\n    float _12942 = 0.0f;\n    float3 _12943 = float3(1.0f, 0.0f, 0.0f);\n    float _12944 = 0.0f;\n    float _12945 = 0.0f;\n    float3 _12946 = 1.0f.xxx;\n    float _12947 = 0.0f;\n    float _6724 = clamp(s.specular, 0.0f, 1.0f);\n    float _6728 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6733 = (_6724 != 1.0f) || (_6728 != 1.5f);\n    bool _6741;\n    if (!_6733)\n    {\n        _6741 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6741 = _6733;\n    }\n    if (_6741)\n    {\n        float _6749 = (_6728 - 1.0f) / (_6728 + 1.0f);\n        f0 = lerp(min((_6749 * _6749).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6724, s.albedo, metallic.xxx);\n        _12921 = lerp(_6724, 1.0f, metallic);\n        _12920 = true;\n    }\n    float _6776 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6776 > 0.0f)\n    {\n        float _6784 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12924 = _6776;\n        _12925 = _6784;\n        float _6791 = _6784 * _6784;\n        _12926 = _6791;\n        _12927 = _6791 * _6791;\n        float _6803 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12929 = _6803;\n        _12922 = 1.0f - (_6776 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6803, 0.0f, 1.0f), 5.0f))));\n        _12920 = true;\n    }\n    float3 _6822 = max(s.sheen_color, 0.0f.xxx);\n    float _6831 = max(_6822.x, max(_6822.y, _6822.z));\n    if (_6831 > 0.0f)\n    {\n        float _6839 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12930 = true;\n        _12931 = _6822;\n        _12932 = _6839;\n        _12933 = _6839 * _6839;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6839;\n        float _6856 = fa_sheen_albedo(param, param_1);\n        _12935 = _6856;\n        _12934 = 1.0f - min(_6831 * _6856, 1.0f);\n        _12920 = true;\n    }\n    _12923 = _12922 * _12934;\n    float _6875 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6875 != 0.0f)\n    {\n        float3 _6890 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6890;\n        if (dot(_6890, _6890) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6902 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6902.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6902.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6902.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6906 = t;\n        float3 _6907 = normalize(_6906);\n        t = _6907;\n        float3 _6932 = normalize((_6907 * cos(s.anisotropy_rotation)) + ((cross(n, _6907) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12937 = _6932;\n        _12938 = cross(n, _6932);\n        float _6942 = roughness * roughness;\n        float _6948 = lerp(_6942, 1.0f, _6875 * _6875);\n        bool _6950 = _6875 > 0.0f;\n        _12939 = _6950 ? _6948 : _6942;\n        _12940 = _6950 ? _6942 : _6948;\n        _12936 = _6875;\n        _12920 = true;\n    }\n    float _6967 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6967 > 0.0f)\n    {\n        float3 _6982 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6982;\n        if (dot(_6982, _6982) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6993 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6993.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6993.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6993.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6997 = t_1;\n        float3 _6998 = normalize(_6997);\n        t_1 = _6998;\n        float3 _7007 = cross(n, _6998) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12943 = normalize((t_1 * s.hair_flow.x) + (_7007 * s.hair_flow.y));\n        }\n        else\n        {\n            _12943 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7007 * sin(s.anisotropy_rotation)));\n        }\n        _12941 = true;\n        _12942 = _6967;\n        _12944 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12945 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12946 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12947 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6967;\n        _12920 = true;\n    }\n    FaLayers _12976 = { _12920, _12921, _12922, _12923, _12924, _12925, _12926, _12927, i.world_normal, _12929, _12930, _12931, _12932, _12933, _12934, _12935, _12936, _12937, _12938, _12939, _12940, _12941, _12942, _12943, _12944, _12945, _12946, _12947 };\n    return _12976;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6530 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6533 = _6530.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6533 * _6533, exp2((-9.27999973297119140625f) * ndv)) * _6533) + _6530.y)) + _6530.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6111 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6118 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6125 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6131 = dot(bx.xyz, d);\n    float _6135 = dot(by.xyz, d);\n    float _6139 = dot(bz.xyz, d);\n    float _6145;\n    if (_6131 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6145 = (1.0f - _6111) / _6131;\n    }\n    else\n    {\n        float _6159;\n        if (_6131 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6159 = ((-1.0f) - _6111) / _6131;\n        }\n        else\n        {\n            _6159 = 1000000015047466219876688855040.0f;\n        }\n        _6145 = _6159;\n    }\n    float tx = _6145;\n    float _6176;\n    if (_6135 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6176 = (1.0f - _6118) / _6135;\n    }\n    else\n    {\n        float _6189;\n        if (_6135 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6189 = ((-1.0f) - _6118) / _6135;\n        }\n        else\n        {\n            _6189 = 1000000015047466219876688855040.0f;\n        }\n        _6176 = _6189;\n    }\n    float ty = _6176;\n    float _6205;\n    if (_6139 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6205 = (1.0f - _6125) / _6139;\n    }\n    else\n    {\n        float _6218;\n        if (_6139 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6218 = ((-1.0f) - _6125) / _6139;\n        }\n        else\n        {\n            _6218 = 1000000015047466219876688855040.0f;\n        }\n        _6205 = _6218;\n    }\n    float _6230 = tx;\n    float _6233 = (_6230 > 0.0f) ? _6230 : 1000000015047466219876688855040.0f;\n    tx = _6233;\n    float _6234 = ty;\n    float _6237 = (_6234 > 0.0f) ? _6234 : 1000000015047466219876688855040.0f;\n    ty = _6237;\n    float _6247 = min(_6233, min(_6237, (_6205 > 0.0f) ? _6205 : 1000000015047466219876688855040.0f));\n    if (_6247 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6263 = (fa_world_pos + (d * _6247)) - posw.xyz;\n    float3 _6268;\n    if (dot(_6263, _6263) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6268 = normalize(_6263);\n    }\n    else\n    {\n        _6268 = d;\n    }\n    return _6268;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5977;\n    if (lv == 0)\n    {\n        _5977 = 0.0f;\n    }\n    else\n    {\n        _5977 = res + 2.0f;\n    }\n    float _5987;\n    if (lv == 0)\n    {\n        _5987 = 0.0f;\n    }\n    else\n    {\n        _5987 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5977, _5987)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6033;\n    if (res > 64.5f)\n    {\n        _6033 = 5.0f;\n    }\n    else\n    {\n        _6033 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6048 = clamp(rough, 0.0f, 1.0f) * (_6033 - 1.0f);\n    int _6055 = int(min(floor(_6048), _6033 - 2.0f));\n    float _6060 = _6048 - float(_6055);\n    float3 param = d;\n    float2 _6064 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6055;\n    float2 param_4 = _6064;\n    float3 _6074 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6060 < 0.00200000009499490261077880859375f)\n    {\n        return _6074;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6055 + 1;\n    float2 param_8 = _6064;\n    return lerp(_6074, fa_probe_level(param_5, param_6, param_7, param_8), _6060.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1062_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6294 = (1.0f - _1062_fa_rpa_tile.w) - _1062_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6298 = _6294 > 0.0005000000237487256526947021484375f;\n    bool _6304;\n    if (_6298)\n    {\n        _6304 = _1062_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6304 = _6298;\n    }\n    if (_6304)\n    {\n        float _6310 = rough * rough;\n        float _6339 = 0.60000002384185791015625f * _6310;\n        outc = lerp(lerp(_1062_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_1062_fa_env_horizon.xyz, _1062_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6310)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6339, 0.0500000007450580596923828125f + _6339, d.y).xxx), ((_1062_fa_env_sky.xyz + _1062_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6310 * 0.60000002384185791015625f).xxx) * _6294;\n    }\n    float4 _6404;\n    float4 _6425;\n    float4 _6439;\n    float4 _6453;\n    float4 _6467;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1062_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6294;\n        bool _6394;\n        if (_6298)\n        {\n            _6394 = _1062_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6394 = _6298;\n        }\n        bool run = _6394;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6404 = _1062_fa_rpa_tile;\n            }\n            else\n            {\n                _6404 = _1062_fa_rpb_tile;\n            }\n            origin = _6404.xy;\n            res = _6404.z;\n            wgt = _6404.w;\n            run = _6404.w > 0.0f;\n            if (t == 1)\n            {\n                _6425 = _1062_fa_rpa_pos;\n            }\n            else\n            {\n                _6425 = _1062_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6439 = _1062_fa_rpa_bx;\n            }\n            else\n            {\n                _6439 = _1062_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6453 = _1062_fa_rpa_by;\n            }\n            else\n            {\n                _6453 = _1062_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6467 = _1062_fa_rpa_bz;\n            }\n            else\n            {\n                _6467 = _1062_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6425;\n                float4 param_2 = _6439;\n                float4 param_3 = _6453;\n                float4 param_4 = _6467;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7086 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7086, _7086) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7086), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7114;\n            if (L.aniso >= 0.0f)\n            {\n                _7114 = L.b;\n            }\n            else\n            {\n                _7114 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7114, v), _7114), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7145 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7145.x) + (L.f90.xxx * _7145.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7215 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7215.x) + _7215.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7276 = clamp(s.metallic, 0.0f, 1.0f);\n    float _7280 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7291 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7291;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7276;\n    float param_5 = _7280;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _7276.xxx);\n    FaLayers _7308 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7308;\n    float3 param_8 = _7291;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7280;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _8019 = fa_light_unshadowed(param, param_1);\n        float _8027 = dot(_8019.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_8027 > bestPower)\n        {\n            bestPower = _8027;\n            best = n;\n        }\n    }\n    float3 lit = (_1062_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _8056 = fa_light(param_2, param_3);\n        float _8064;\n        if (dot(s.normal, _8056.direction) > 0.5f)\n        {\n            _8064 = 1.0f;\n        }\n        else\n        {\n            _8064 = _8070_dark;\n        }\n        lit += ((s.albedo * _8056.color) * _8064);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _8070_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2853_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2853_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5136 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5139;\n            if (_5136 == 0)\n            {\n                _5139 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5147;\n                if (_5136 == 1)\n                {\n                    _5147 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5155;\n                    if (_5136 == 2)\n                    {\n                        _5155 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5163;\n                        if (_5136 == 3)\n                        {\n                            _5163 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5173 = (_5136 == 4).xxx;\n                            _5163 = float3(_5173.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5173.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5173.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5155 = _5163;\n                    }\n                    _5147 = _5155;\n                }\n                _5139 = _5147;\n            }\n            paint = lerp(_5139, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5195 = int(_2853_fa_shadow_cfg.x + 0.5f);\n    float _5205 = dot(world - _2853_fa_shadow_eye.xyz, _2853_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5208 = _5195 > 0;\n    bool _5217;\n    if (_5208)\n    {\n        int param = _5195 - 1;\n        _5217 = _5205 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5217 = _5208;\n    }\n    if (_5217)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5221 = _5195 > 1;\n        bool _5228;\n        if (_5221)\n        {\n            _5228 = _5205 > _2853_fa_shadow_split.x;\n        }\n        else\n        {\n            _5228 = _5221;\n        }\n        if (_5228)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5232 = _5195 > 2;\n        bool _5239;\n        if (_5232)\n        {\n            _5239 = _5205 > _2853_fa_shadow_split.y;\n        }\n        else\n        {\n            _5239 = _5232;\n        }\n        if (_5239)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5243 = _5195 > 3;\n        bool _5250;\n        if (_5243)\n        {\n            _5250 = _5205 > _2853_fa_shadow_split.z;\n        }\n        else\n        {\n            _5250 = _5243;\n        }\n        if (_5250)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1062_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _11377 = int(fa_pv_info.x + 0.5f);\n    float3 _11381;\n    if (_11377 == 0)\n    {\n        _11381 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _11388;\n        if (_11377 == 1)\n        {\n            _11388 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _11398 = (_11377 == 2).xxx;\n            _11388 = float3(_11398.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _11398.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _11398.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _11381 = _11388;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _11381 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _584 = int(g0.w);\n    float2 _598 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _601 = int2(_598);\n    int2 _612 = min((_601 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _617 = _598 - float2(_601);\n    int2 _643 = int2((k - ((k / _584) * _584)) * int(g0.x), ((k / _584) * int(g0.y)) + int(g1.w));\n    float4 _674 = _617.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_643 + _601, 0)), fa_screen_tex.Load(int3(_643 + int2(_612.x, _601.y), 0)), _674), lerp(fa_screen_tex.Load(int3(_643 + int2(_601.x, _612.y), 0)), fa_screen_tex.Load(int3(_643 + _612, 0)), _674), _617.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _720 = clamp(r, 0.0f, g1.y);\n    float _725;\n    if (_720 < g1.x)\n    {\n        _725 = _720 / g1.x;\n    }\n    else\n    {\n        _725 = 1.0f + (((g0.z - 1.0f) * log(_720 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _750 = g0.z - 1.0f;\n    int _752 = int(clamp(floor(_725), 0.0f, _750));\n    float _756;\n    if (_752 == 0)\n    {\n        _756 = 0.0f;\n    }\n    else\n    {\n        _756 = g1.x * exp((g1.z * float(_752 - 1)) / _750);\n    }\n    float _794 = clamp((_720 - _756) / max((g1.x * exp((g1.z * float(_752)) / _750)) - _756, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_752 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _752 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _752;\n    float2 param_7 = s;\n    float4 _820 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _823 = _820.w;\n    float _827 = max(_823 - lo.w, 0.0f);\n    float _831;\n    if (_827 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _835 = -_827;\n        _831 = (1.0f - exp(_835 * _794)) / (1.0f - exp(_835));\n    }\n    else\n    {\n        _831 = _794;\n    }\n    return float4(lerp(lo.xyz, _820.xyz, _831.xxx), exp(-lerp(lo.w, _823, _794)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8548 = int2(frag) & int2(3, 3);\n    int _8551 = _8548.x;\n    int _8554 = _8548.y;\n    int _8555 = _8554 & 1;\n    int _8568 = _8554 >> 1;\n    return (float((4 * ((2 * ((_8551 & 1) ^ _8555)) + _8555)) + ((2 * ((_8551 >> 1) ^ _8568)) + _8568)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8591 = _1062_fa_retro.z > 0.5f;\n    if (_8591)\n    {\n        float3 param = c;\n        float3 _8596 = fa_linear_to_srgb(param);\n        c = _8596;\n    }\n    float _8601 = exp2(_1062_fa_retro.x) - 1.0f;\n    float _8606;\n    if (_1062_fa_retro.y > 0.5f)\n    {\n        float _8616;\n        if (gl_FragCoord.x >= _1062_fa_stereo_px.x)\n        {\n            _8616 = _1062_fa_stereo_px.x;\n        }\n        else\n        {\n            _8616 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8616, 0.0f);\n        _8606 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8606 = 0.5f;\n    }\n    c = floor((c * _8601) + _8606.xxx) / _8601.xxx;\n    if (_8591)\n    {\n        float3 param_2 = c;\n        float3 _8646 = fa_srgb_to_linear(param_2);\n        c = _8646;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12638 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12638 = -_12638;\n    }\n    float2 param = fa_uv;\n    float2 _12107 = fa_retro_uv(param);\n    bool _12114 = _1062_fa_stereo_px.x > 0.0f;\n    bool _12122;\n    if (_12114)\n    {\n        _12122 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n    }\n    else\n    {\n        _12122 = _12114;\n    }\n    float4 _12123;\n    if (_12122)\n    {\n        _12123 = _1062_fa_camera_pos_r;\n    }\n    else\n    {\n        _12123 = _1062_fa_camera_pos;\n    }\n    float3 _12135 = normalize(_12123.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12651 = { fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing };\n    SurfaceInput param_2 = _12651;\n    Surface _12143 = fa_standard_surface(param_2);\n    float3 _12669 = _12143.albedo;\n    float _12670 = _12143.alpha;\n    float3 _12671 = _12143.normal;\n    float _12672 = _12143.metallic;\n    float _12673 = _12143.roughness;\n    float _12674 = _12143.occlusion;\n    float3 _12675 = _12143.emission;\n    float _12676 = _12143.clearcoat;\n    float _12677 = _12143.clearcoat_roughness;\n    float3 _12678 = _12143.sheen_color;\n    float _12679 = _12143.sheen_roughness;\n    float _12680 = _12143.anisotropy;\n    float _12681 = _12143.anisotropy_rotation;\n    float _12682 = _12143.specular;\n    float _12683 = _12143.ior;\n    float3 _12684 = _12143.specular_color;\n    float _12685 = _12143.transmission;\n    float _12686 = _12143.thickness;\n    float3 _12687 = _12143.attenuation_color;\n    float _12688 = _12143.attenuation_distance;\n    float _12689 = _12143.hair;\n    float _12690 = _12143.hair_shift;\n    float _12691 = _12143.hair_secondary_shift;\n    float3 _12692 = _12143.hair_secondary_color;\n    float _12693 = _12143.hair_wrap;\n    float2 _12694 = _12143.hair_flow;\n    SurfaceInput _12659 = { fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing };\n    SurfaceInput param_3 = _12659;\n    Surface param_4 = _12143;\n    surface(param_3, param_4);\n    _12669 = param_4.albedo;\n    _12670 = param_4.alpha;\n    _12671 = param_4.normal;\n    _12672 = param_4.metallic;\n    _12673 = param_4.roughness;\n    _12674 = param_4.occlusion;\n    _12675 = param_4.emission;\n    _12676 = param_4.clearcoat;\n    _12677 = param_4.clearcoat_roughness;\n    _12678 = param_4.sheen_color;\n    _12679 = param_4.sheen_roughness;\n    _12680 = param_4.anisotropy;\n    _12681 = param_4.anisotropy_rotation;\n    _12682 = param_4.specular;\n    _12683 = param_4.ior;\n    _12684 = param_4.specular_color;\n    _12685 = param_4.transmission;\n    _12686 = param_4.thickness;\n    _12687 = param_4.attenuation_color;\n    _12688 = param_4.attenuation_distance;\n    _12689 = param_4.hair;\n    _12690 = param_4.hair_shift;\n    _12691 = param_4.hair_secondary_shift;\n    _12692 = param_4.hair_secondary_color;\n    _12693 = param_4.hair_wrap;\n    _12694 = param_4.hair_flow;\n    if (_1062_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _12800 = { _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        Surface param_6 = _12800;\n        fa_ground_blend(param_5, param_6);\n        _12669 = param_6.albedo;\n        _12670 = param_6.alpha;\n        _12671 = param_6.normal;\n        _12672 = param_6.metallic;\n        _12673 = param_6.roughness;\n        _12674 = param_6.occlusion;\n        _12675 = param_6.emission;\n        _12676 = param_6.clearcoat;\n        _12677 = param_6.clearcoat_roughness;\n        _12678 = param_6.sheen_color;\n        _12679 = param_6.sheen_roughness;\n        _12680 = param_6.anisotropy;\n        _12681 = param_6.anisotropy_rotation;\n        _12682 = param_6.specular;\n        _12683 = param_6.ior;\n        _12684 = param_6.specular_color;\n        _12685 = param_6.transmission;\n        _12686 = param_6.thickness;\n        _12687 = param_6.attenuation_color;\n        _12688 = param_6.attenuation_distance;\n        _12689 = param_6.hair;\n        _12690 = param_6.hair_shift;\n        _12691 = param_6.hair_secondary_shift;\n        _12692 = param_6.hair_secondary_color;\n        _12693 = param_6.hair_wrap;\n        _12694 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _12638;\n    float3 param_9 = _12669;\n    float3 param_10 = _12671;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12669 = param_9;\n    _12671 = param_10;\n    if (_1062_fa_emissive.w < 0.5f)\n    {\n        Surface _12853 = { _12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        Surface param_11 = _12853;\n        float3 param_12 = _12638;\n        fa_apply_weather(param_11, param_12);\n        _12669 = param_11.albedo;\n        _12670 = param_11.alpha;\n        _12671 = param_11.normal;\n        _12672 = param_11.metallic;\n        _12673 = param_11.roughness;\n        _12674 = param_11.occlusion;\n        _12675 = param_11.emission;\n        _12676 = param_11.clearcoat;\n        _12677 = param_11.clearcoat_roughness;\n        _12678 = param_11.sheen_color;\n        _12679 = param_11.sheen_roughness;\n        _12680 = param_11.anisotropy;\n        _12681 = param_11.anisotropy_rotation;\n        _12682 = param_11.specular;\n        _12683 = param_11.ior;\n        _12684 = param_11.specular_color;\n        _12685 = param_11.transmission;\n        _12686 = param_11.thickness;\n        _12687 = param_11.attenuation_color;\n        _12688 = param_11.attenuation_distance;\n        _12689 = param_11.hair;\n        _12690 = param_11.hair_shift;\n        _12691 = param_11.hair_secondary_shift;\n        _12692 = param_11.hair_secondary_color;\n        _12693 = param_11.hair_wrap;\n        _12694 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1062_fa_emissive.w > 0.5f)\n    {\n        result = _12669;\n    }\n    else\n    {\n        float3 _12206 = _12671;\n        float3 _12207 = normalize(_12206);\n        bool _12213 = _1062_fa_pv.y > 0.5f;\n        bool _12219;\n        if (_12213)\n        {\n            _12219 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12219 = _12213;\n        }\n        if (_12219)\n        {\n            float3 param_13 = _12207;\n            float3 param_14 = _12135;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12671 = _12207;\n        SurfaceInput _12667 = { fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing };\n        SurfaceInput param_15 = _12667;\n        Surface _12906 = { _12669, _12670, _12207, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694 };\n        Surface param_16 = _12906;\n        float3 _12234 = lighting(param_15, param_16);\n        result = _12234;\n    }\n    float3 _12238 = result;\n    float3 _12239 = _12238 + _12675;\n    result = _12239;\n    float3 param_17 = _12239;\n    float3 param_18 = fa_world_pos;\n    float3 _12245 = fa_shadow_debug(param_17, param_18);\n    result = _12245;\n    float3 param_19 = _12245;\n    result = fa_pv_debug(param_19);\n    bool _12251 = _1062_fa_fog.w > 0.0f;\n    bool _12258;\n    if (!_12251)\n    {\n        _12258 = _1062_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12258 = _12251;\n    }\n    if (_12258)\n    {\n        bool _12274;\n        if (_12114)\n        {\n            _12274 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n        }\n        else\n        {\n            _12274 = _12114;\n        }\n        float4 _12275;\n        if (_12274)\n        {\n            _12275 = _1062_fa_camera_pos_r;\n        }\n        else\n        {\n            _12275 = _1062_fa_camera_pos;\n        }\n        float3 _12285 = fa_world_pos - _12275.xyz;\n        float _12291 = dot(_12285, _1062_fa_fog_c.xyz);\n        bool _12295 = _1062_fa_fog_c.w > 0.5f;\n        float _12296;\n        if (_12295)\n        {\n            _12296 = _12291;\n        }\n        else\n        {\n            _12296 = length(_12285);\n        }\n        float _12308 = _12296 - _1062_fa_fog_b.x;\n        if (_12308 > 0.0f)\n        {\n            float _12317 = _1062_fa_fog.w * _12308;\n            float tau = _12317 * _12317;\n            if (_1062_fa_fog_b.y > 0.0f)\n            {\n                float _12333;\n                if (_12295)\n                {\n                    _12333 = fa_world_pos.y - (_1062_fa_fog_c.y * _12291);\n                }\n                else\n                {\n                    bool _12353;\n                    if (_12114)\n                    {\n                        _12353 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12353 = _12114;\n                    }\n                    float4 _12354;\n                    if (_12353)\n                    {\n                        _12354 = _1062_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12354 = _1062_fa_camera_pos;\n                    }\n                    _12333 = _12354.y;\n                }\n                float _12373 = lerp(_12333, fa_world_pos.y, clamp(_1062_fa_fog_b.x / _12296, 0.0f, 1.0f));\n                float _12377 = fa_world_pos.y - _12373;\n                float _12382 = _12373 - _1062_fa_fog_b.z;\n                float _12387 = fa_world_pos.y - _1062_fa_fog_b.z;\n                bool _12390 = _12382 <= 0.0f;\n                bool _12391 = !_12390;\n                bool _12397;\n                if (_12391)\n                {\n                    _12397 = _1062_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12397 = _12390;\n                }\n                float _12398;\n                if (_12397)\n                {\n                    _12398 = _1062_fa_fog_b.y;\n                }\n                else\n                {\n                    _12398 = _1062_fa_fog_b.y * exp(-min(_1062_fa_fog_b.w * _12382, 80.0f));\n                }\n                bool _12425;\n                if (_12391)\n                {\n                    _12425 = _1062_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12425 = _12390;\n                }\n                float _12426;\n                if (_12425)\n                {\n                    _12426 = _1062_fa_fog_b.y * _12382;\n                }\n                else\n                {\n                    _12426 = (_1062_fa_fog_b.y * (1.0f - exp(-min(_1062_fa_fog_b.w * _12382, 80.0f)))) / _1062_fa_fog_b.w;\n                }\n                bool _12451 = _12387 <= 0.0f;\n                bool _12458;\n                if (!_12451)\n                {\n                    _12458 = _1062_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12458 = _12451;\n                }\n                float _12459;\n                if (_12458)\n                {\n                    _12459 = _1062_fa_fog_b.y * _12387;\n                }\n                else\n                {\n                    _12459 = (_1062_fa_fog_b.y * (1.0f - exp(-min(_1062_fa_fog_b.w * _12387, 80.0f)))) / _1062_fa_fog_b.w;\n                }\n                float _12486;\n                if (abs(_12377) < 0.001000000047497451305389404296875f)\n                {\n                    _12486 = _12398;\n                }\n                else\n                {\n                    _12486 = (_12459 - _12426) / _12377;\n                }\n                tau += (_12308 * max(_12486, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1062_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12296 - _1062_fa_retro_b.x) / max(_1062_fa_retro_b.y - _1062_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1062_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_1062_fa_fg0.x > 0.0f)\n    {\n        bool _12580;\n        if (_12114)\n        {\n            _12580 = gl_FragCoord.x >= _1062_fa_stereo_px.x;\n        }\n        else\n        {\n            _12580 = _12114;\n        }\n        float4 _12581;\n        if (_12580)\n        {\n            _12581 = _1062_fa_camera_pos_r;\n        }\n        else\n        {\n            _12581 = _1062_fa_camera_pos;\n        }\n        float4 param_20 = _1062_fa_fg0;\n        float4 param_21 = _1062_fa_fg1;\n        float2 param_22 = (gl_FragCoord.xy - _1062_fa_fg_rect.xy) * _1062_fa_fg_rect.zw;\n        float param_23 = length(fa_world_pos - _12581.xyz);\n        float4 _12601 = fa_fog_read(param_20, param_21, param_22, param_23);\n        result = (((result - fa_fog_behind) * _12601.w) + (_12601.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1062_fa_retro.x > 0.0f)\n    {\n        float3 param_24 = result;\n        float3 _12624 = fa_retro_depth(param_24);\n        result = _12624;\n    }\n    fa_frag_color = float4(result, _12670);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _807 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _807;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _814 = _623.world_pos;\n    fa_world_pos = _814;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_814, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _827 = clip;\n        inside = _827.w + (_670 * _827.x);\n        _827.x = (0.5f * _827.x) + ((0.5f * _670) * _827.w);\n        clip = _827;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1079 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1079;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1086 = _882.world_pos;\n    fa_world_pos = _1086;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1086, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1111 = clip;\n        inside = _1111.w + (_929 * _1111.x);\n        _1111.x = (0.5f * _1111.x) + ((0.5f * _929) * _1111.w);\n        clip = _1111;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_109",
            "hlsl_register_b_n": 0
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2853",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _655_fa_camera_pos : packoffset(c0);\n    float4 _655_fa_ambient : packoffset(c1);\n    float4 _655_fa_base_color : packoffset(c2);\n    float4 _655_fa_emissive : packoffset(c3);\n    float4 _655_fa_model_emissive : packoffset(c4);\n    float4 _655_fa_pbr : packoffset(c5);\n    float4 _655_fa_maps : packoffset(c6);\n    float4 _655_fa_fog : packoffset(c7);\n    float4 _655_fa_fog_b : packoffset(c8);\n    float4 _655_fa_fog_c : packoffset(c9);\n    float4 _655_fa_counts : packoffset(c10);\n    float4 _655_fa_env_sky : packoffset(c11);\n    float4 _655_fa_env_horizon : packoffset(c12);\n    float4 _655_fa_time : packoffset(c13);\n    float4 _655_fa_cl_vpx : packoffset(c14);\n    float4 _655_fa_cl_vpy : packoffset(c15);\n    float4 _655_fa_cl_vpw : packoffset(c16);\n    float4 _655_fa_cl_fwd : packoffset(c17);\n    float4 _655_fa_cl_grid : packoffset(c18);\n    float4 _655_fa_cl_info : packoffset(c19);\n    float4 _655_fa_layers_a : packoffset(c20);\n    float4 _655_fa_layers_b : packoffset(c21);\n    float4 _655_fa_layers_c : packoffset(c22);\n    float4 _655_fa_layers_d : packoffset(c23);\n    float4 _655_fa_ct_a : packoffset(c24);\n    float4 _655_fa_ct_b : packoffset(c25);\n    float4 _655_fa_ct_vpx : packoffset(c26);\n    float4 _655_fa_ct_vpy : packoffset(c27);\n    float4 _655_fa_ct_vpw : packoffset(c28);\n    float4 _655_fa_ct_fwd : packoffset(c29);\n    float4 _655_fa_tr_a : packoffset(c30);\n    float4 _655_fa_tr_b : packoffset(c31);\n    float4 _655_fa_probe_sh[9] : packoffset(c32);\n    float4 _655_fa_atlas : packoffset(c41);\n    float4 _655_fa_rpa_tile : packoffset(c42);\n    float4 _655_fa_rpa_pos : packoffset(c43);\n    float4 _655_fa_rpa_bx : packoffset(c44);\n    float4 _655_fa_rpa_by : packoffset(c45);\n    float4 _655_fa_rpa_bz : packoffset(c46);\n    float4 _655_fa_rpb_tile : packoffset(c47);\n    float4 _655_fa_rpb_pos : packoffset(c48);\n    float4 _655_fa_rpb_bx : packoffset(c49);\n    float4 _655_fa_rpb_by : packoffset(c50);\n    float4 _655_fa_rpb_bz : packoffset(c51);\n    float4 _655_fa_gi : packoffset(c52);\n    float4 _655_fa_gi_px : packoffset(c53);\n    float4 _655_fa_pv : packoffset(c54);\n    float4 _655_fa_retro : packoffset(c55);\n    float4 _655_fa_retro_b : packoffset(c56);\n    float4 _655_fa_layers_e : packoffset(c57);\n    float4 _655_fa_layers_f : packoffset(c58);\n    float4 _655_fa_leaf_a : packoffset(c59);\n    float4 _655_fa_leaf_b : packoffset(c60);\n    float4 _655_fa_weather : packoffset(c61);\n    float4 _655_fa_weather2 : packoffset(c62);\n    float4 _655_fa_vt[5] : packoffset(c63);\n    float4 _655_fa_weather3 : packoffset(c68);\n    float4 _655_fa_weather4 : packoffset(c69);\n    float4 _655_fa_camera_pos_r : packoffset(c70);\n    float4 _655_fa_stereo_px : packoffset(c71);\n    float4 _655_fa_fg0 : packoffset(c72);\n    float4 _655_fa_fg1 : packoffset(c73);\n    float4 _655_fa_fg_rect : packoffset(c74);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _661;\n    if (_655_fa_retro_b.z > 0.5f)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0f)\n    {\n        _202 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    float4 _221 = fa_vt_texel(param);\n    float2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _248 = frac(uv);\n    float2 _263 = min(floor((_248 * _245) * 0.0078125f.xx), ceil(_245 * 0.0078125f.xx) - 1.0f.xx);\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0f, 0.0f);\n    float _331 = floor(_326 * 0.000244140625f);\n    float _336 = _326 - (_331 * 4096.0f);\n    float _341 = floor(_336 * 0.015625f);\n    float2 _357 = max(floor(info.yz * exp2(-_331)), 1.0f.xx);\n    return float4((((float2(_336 - (_341 * 64.0f), _341) * 136.0f) + 4.0f.xx) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _357 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _460 = clamp((0.5f * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0f, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0f)\n    {\n        _507 = 4.0f / _503;\n    }\n    else\n    {\n        _507 = 1.0f;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _555 = min(_549, 128.0f.xx - _549);\n    float3 _570 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _580 = (min(_555.x, _555.y) < 2.0f).xxx;\n    return float4(float3(_580.x ? 0.0f.xxx.x : _570.x, _580.y ? 0.0f.xxx.y : _570.y, _580.z ? 0.0f.xxx.z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _688 = ddx(i.uv);\n    float2 _692 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_655_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _655_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655_fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655_fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _734.xy, _734.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _745.xy, _745.zw), param_7.xxxx);\n        if (_655_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _655_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_19 = _655_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1964 = base_t;\n    _1964.x = _804.x;\n    _1964.y = _804.y;\n    _1964.z = _804.z;\n    base_t = _1964;\n    float4 _819 = (_1964 * _655_fa_base_color) * i.vertex_color;\n    float3 _1896 = i.world_normal;\n    float2 _1919 = 0.0f.xx;\n    if (_655_fa_maps.z > 0.5f)\n    {\n        float2 _841 = ddx(i.uv);\n        float2 _845 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_655_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _655_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655_fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655_fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _884.xy, _884.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _895.xy, _895.zw), param_30.xxxx);\n            if (_655_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _655_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n        }\n        float param_42 = _655_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0f) - 1.0f.xxx;\n        bool _961 = _655_fa_layers_f.w > 0.5f;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1919 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655_fa_maps.x;\n            float3 _1973 = _977;\n            _1973.x = _979.x;\n            _1973.y = _979.y;\n            m = _1973;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1973;\n            _1896 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = ddx(i.uv);\n    float2 _997 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_655_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _655_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655_fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655_fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1036.xy, _1036.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1047.xy, _1047.zw), param_55.xxxx);\n        if (_655_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _655_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_67 = _655_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1977 = mrt;\n    _1977.x = _1105.x;\n    _1977.y = _1105.y;\n    _1977.z = _1105.z;\n    mrt = _1977;\n    float2 _1131 = ddx(i.uv);\n    float2 _1135 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_655_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _655_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655_fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655_fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1174.xy, _1174.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1185.xy, _1185.zw), param_78.xxxx);\n        if (_655_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _655_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_90 = _655_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = ddx(i.uv);\n    float2 _1261 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_655_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _655_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655_fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655_fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1300.xy, _1300.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1311.xy, _1311.zw), param_101.xxxx);\n        if (_655_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _655_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    if (_655_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _655_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1901 = _655_fa_layers_a.x;\n    float _1902 = _655_fa_layers_a.y;\n    float _1905 = _655_fa_layers_a.z;\n    float _1904 = _655_fa_layers_b.w;\n    float _1907 = _655_fa_layers_c.x;\n    if (_655_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_655_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1901 *= _1245.y;\n            _1902 *= _1245.z;\n            _1904 *= occ_t.w;\n        }\n        if (_655_fa_layers_c.z > 1.5f)\n        {\n            _1905 *= mrt.x;\n            _1907 *= mrt.w;\n        }\n    }\n    Surface _1946 = { _819.xyz, _819.w, _1896, clamp(_655_fa_pbr.x * _1105.z, 0.0f, 1.0f), clamp(_655_fa_pbr.y * _1105.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_655_fa_maps.y * (_1245.x - 1.0f)), _655_fa_emissive.xyz + (_655_fa_model_emissive.xyz * _1381), _1901, _1902, _655_fa_layers_b.xyz, _1904, _1905, _655_fa_layers_a.w, _1907, _655_fa_layers_c.y, _655_fa_layers_d.xyz, _655_fa_tr_a.x, _655_fa_tr_a.y, _655_fa_tr_b.xyz, _655_fa_tr_a.z, _655_fa_layers_e.x, _655_fa_layers_e.y, _655_fa_layers_e.z, _655_fa_layers_f.xyz, _655_fa_layers_e.w, _1919 };\n    return _1946;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1767 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1767 = -_1767;\n    }\n    float2 param = fa_uv;\n    float2 _1549 = fa_retro_uv(param);\n    bool _1557 = _655_fa_stereo_px.x > 0.0f;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655_fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655_fa_camera_pos;\n    }\n    float3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput _1780 = { fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing };\n    SurfaceInput param_1 = _1780;\n    SurfaceInput _1788 = { fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing };\n    SurfaceInput param_2 = _1788;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1594 = normalize(param_3.normal);\n    float3 _1609 = normalize(float3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / ((abs(_1609.x) + abs(_1609.y)) + abs(_1621)).xx;\n    if (_1621 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1136 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1136;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1143 = _870.world_pos;\n    float4 _880 = float4(_1143, 1.0f);\n    fa_world_pos = _1143;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1143 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_116",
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
            "inst_name": "_824",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1638 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1638;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1645 = _1348.world_pos;\n    float4 _1358 = float4(_1645, 1.0f);\n    fa_world_pos = _1645;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1645 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_140",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1302",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
    }
  }
}
