{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6209[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _12337 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _743_fa_camera_pos : packoffset(c0);\n    float4 _743_fa_ambient : packoffset(c1);\n    float4 _743_fa_base_color : packoffset(c2);\n    float4 _743_fa_emissive : packoffset(c3);\n    float4 _743_fa_model_emissive : packoffset(c4);\n    float4 _743_fa_pbr : packoffset(c5);\n    float4 _743_fa_maps : packoffset(c6);\n    float4 _743_fa_fog : packoffset(c7);\n    float4 _743_fa_fog_b : packoffset(c8);\n    float4 _743_fa_fog_c : packoffset(c9);\n    float4 _743_fa_counts : packoffset(c10);\n    float4 _743_fa_env_sky : packoffset(c11);\n    float4 _743_fa_env_horizon : packoffset(c12);\n    float4 _743_fa_time : packoffset(c13);\n    float4 _743_fa_cl_vpx : packoffset(c14);\n    float4 _743_fa_cl_vpy : packoffset(c15);\n    float4 _743_fa_cl_vpw : packoffset(c16);\n    float4 _743_fa_cl_fwd : packoffset(c17);\n    float4 _743_fa_cl_grid : packoffset(c18);\n    float4 _743_fa_cl_info : packoffset(c19);\n    float4 _743_fa_layers_a : packoffset(c20);\n    float4 _743_fa_layers_b : packoffset(c21);\n    float4 _743_fa_layers_c : packoffset(c22);\n    float4 _743_fa_layers_d : packoffset(c23);\n    float4 _743_fa_ct_a : packoffset(c24);\n    float4 _743_fa_ct_b : packoffset(c25);\n    float4 _743_fa_ct_vpx : packoffset(c26);\n    float4 _743_fa_ct_vpy : packoffset(c27);\n    float4 _743_fa_ct_vpw : packoffset(c28);\n    float4 _743_fa_ct_fwd : packoffset(c29);\n    float4 _743_fa_tr_a : packoffset(c30);\n    float4 _743_fa_tr_b : packoffset(c31);\n    float4 _743_fa_probe_sh[9] : packoffset(c32);\n    float4 _743_fa_atlas : packoffset(c41);\n    float4 _743_fa_rpa_tile : packoffset(c42);\n    float4 _743_fa_rpa_pos : packoffset(c43);\n    float4 _743_fa_rpa_bx : packoffset(c44);\n    float4 _743_fa_rpa_by : packoffset(c45);\n    float4 _743_fa_rpa_bz : packoffset(c46);\n    float4 _743_fa_rpb_tile : packoffset(c47);\n    float4 _743_fa_rpb_pos : packoffset(c48);\n    float4 _743_fa_rpb_bx : packoffset(c49);\n    float4 _743_fa_rpb_by : packoffset(c50);\n    float4 _743_fa_rpb_bz : packoffset(c51);\n    float4 _743_fa_gi : packoffset(c52);\n    float4 _743_fa_gi_px : packoffset(c53);\n    float4 _743_fa_pv : packoffset(c54);\n    float4 _743_fa_retro : packoffset(c55);\n    float4 _743_fa_retro_b : packoffset(c56);\n    float4 _743_fa_layers_e : packoffset(c57);\n    float4 _743_fa_layers_f : packoffset(c58);\n    float4 _743_fa_leaf_a : packoffset(c59);\n    float4 _743_fa_leaf_b : packoffset(c60);\n    float4 _743_fa_weather : packoffset(c61);\n    float4 _743_fa_weather2 : packoffset(c62);\n    float4 _743_fa_vt[5] : packoffset(c63);\n    float4 _743_fa_weather3 : packoffset(c68);\n    float4 _743_fa_weather4 : packoffset(c69);\n    float4 _743_fa_camera_pos_r : packoffset(c70);\n    float4 _743_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2419_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2419_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2419_fa_shadow_info[4] : packoffset(c20);\n    float4 _2419_fa_shadow_split : packoffset(c24);\n    float4 _2419_fa_shadow_cfg : packoffset(c25);\n    float4 _2419_fa_shadow_bias : packoffset(c26);\n    float4 _2419_fa_shadow_eye : packoffset(c27);\n    float4 _2419_fa_shadow_fwd : packoffset(c28);\n    float4 _2419_fa_shadow_lcfg : packoffset(c29);\n    float4 _2419_fa_vsm_win[12] : packoffset(c30);\n    float4 _2419_fa_vsm_ax : packoffset(c42);\n    float4 _2419_fa_vsm_ay : packoffset(c43);\n    float4 _2419_fa_vsm_az : packoffset(c44);\n    float4 _2419_fa_vsm_sel : packoffset(c45);\n    float4 _2419_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7638_dark : packoffset(c0);\n    float _7638_fa_pad0 : packoffset(c0.y);\n    float _7638_fa_pad1 : packoffset(c0.z);\n    float _7638_fa_pad2 : packoffset(c0.w);\n    float _7638_skyAmount : packoffset(c1);\n    float _7638_fa_pad3 : packoffset(c1.y);\n    float _7638_fa_pad4 : packoffset(c1.z);\n    float _7638_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8101;\n    if (_743_fa_retro_b.z > 0.5f)\n    {\n        _8101 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8101 = uv;\n    }\n    return _8101;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1681 = _743_fa_cl_info.x < 0.0f;\n    bool _1688;\n    if (!_1681)\n    {\n        _1688 = _743_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1688 = _1681;\n    }\n    bool _1696;\n    if (!_1688)\n    {\n        _1696 = _743_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1696 = _1688;\n    }\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = _743_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = _743_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    if (_1710)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1720 = float4(world_pos, 1.0f);\n    float _1726 = dot(_743_fa_cl_vpw, _1720);\n    if (!(_1726 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1748 = float2(dot(_743_fa_cl_vpx, _1720), dot(_743_fa_cl_vpy, _1720)) / _1726.xx;\n    int _1752 = int(_743_fa_cl_grid.x);\n    int _1756 = int(_743_fa_cl_grid.y);\n    int param = (int(_743_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_743_fa_cl_fwd.xyz, world_pos) + _743_fa_cl_fwd.w, _743_fa_cl_grid.w) / _743_fa_cl_grid.w) * _743_fa_cl_grid.z)), 0, int(_743_fa_cl_info.y) - 1) * _1756) + clamp(int(floor(((_1748.y * 0.5f) + 0.5f) * _743_fa_cl_grid.y)), 0, _1756 - 1)) * _1752)) + clamp(int(floor(((_1748.x * 0.5f) + 0.5f) * _743_fa_cl_grid.x)), 0, _1752 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1832 = fa_cluster_texel(param);\n    return int2(int(_1832.x), int(_1832.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7240 = dot(_743_fa_ct_fwd.xyz, world_pos) + _743_fa_ct_fwd.w;\n    float _7243 = fwidth(_7240);\n    bool _7246 = _743_fa_ct_b.y > 0.5f;\n    bool _7253;\n    if (!_7246)\n    {\n        _7253 = _743_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7253 = _7246;\n    }\n    if (_7253)\n    {\n        fa_rt_slope = min(1.5f * _7243, 0.100000001490116119384765625f * _7240);\n    }\n    fa_cl_ndir = int(_743_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7268 = fa_cluster_lookup(param);\n    fa_cl_slot = _7268.x;\n    fa_cl_local = _7268.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7679;\n    if (info.x < 0.0f)\n    {\n        _7679 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7679 = info.x;\n    }\n    int _7690 = int(_7679);\n    int param = _7690 + (level >> 1);\n    float4 _7697 = fa_vt_texel(param);\n    float2 _7702;\n    if ((level & 1) == 0)\n    {\n        _7702 = _7697.xy;\n    }\n    else\n    {\n        _7702 = _7697.zw;\n    }\n    float2 _7720 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _7723 = frac(uv);\n    float2 _7737 = min(floor((_7723 * _7720) * 0.0078125f.xx), ceil(_7720 * 0.0078125f.xx) - 1.0f.xx);\n    int _7753 = (int(_7702.x) + (int(_7737.y) * int(_7702.y))) + int(_7737.x);\n    int param_1 = (_7690 + 8) + (_7753 >> 2);\n    float4 _7761 = fa_vt_texel(param_1);\n    int _7764 = _7753 & 3;\n    float _7768;\n    if (_7764 == 0)\n    {\n        _7768 = _7761.x;\n    }\n    else\n    {\n        float _7776;\n        if (_7764 == 1)\n        {\n            _7776 = _7761.y;\n        }\n        else\n        {\n            float _7784;\n            if (_7764 == 2)\n            {\n                _7784 = _7761.z;\n            }\n            else\n            {\n                _7784 = _7761.w;\n            }\n            _7776 = _7784;\n        }\n        _7768 = _7776;\n    }\n    float _7798 = max(_7768 - 1.0f, 0.0f);\n    float _7803 = floor(_7798 * 0.000244140625f);\n    float _7808 = _7798 - (_7803 * 4096.0f);\n    float _7812 = floor(_7808 * 0.015625f);\n    float2 _7828 = max(floor(info.yz * exp2(-_7803)), 1.0f.xx);\n    return float4((((float2(_7808 - (_7812 * 64.0f), _7812) * 136.0f) + 4.0f.xx) + clamp((_7723 * _7828) - (min(floor(_7737 * exp2(float(level) - _7803)), ceil(_7828 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7828 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7881 = dx * info.yz;\n    float2 _7886 = dy * info.yz;\n    float _7890 = dot(_7881, _7881);\n    float _7894 = dot(_7886, _7886);\n    float _7915 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7924 = clamp((0.5f * log2(max(max(min(_7890, _7894), max(_7890, _7894) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7915);\n    float _7927 = floor(_7924);\n    weight = _7924 - _7927;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7927);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7927 + 1.0f, _7915));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7954 = dx * tap.zw;\n    float2 _7959 = dy * tap.zw;\n    float _7967 = max(length(_7954), length(_7959)) * side;\n    float _7971;\n    if (_7967 > 4.0f)\n    {\n        _7971 = 4.0f / _7967;\n    }\n    else\n    {\n        _7971 = 1.0f;\n    }\n    return float4(_7954 * _7971, _7959 * _7971);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8013 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8019 = min(_8013, 128.0f.xx - _8013);\n    float3 _8032 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8040 = (min(_8019.x, _8019.y) < 2.0f).xxx;\n    return float4(float3(_8040.x ? 0.0f.xxx.x : _8032.x, _8040.y ? 0.0f.xxx.y : _8032.y, _8040.z ? 0.0f.xxx.z : _8032.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8085 = fa_linear_to_srgb(param);\n        c = _8085;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8093 = fa_srgb_to_linear(param_1);\n            c = _8093;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _548;\n    if (i.front_facing)\n    {\n        _548 = i.world_normal;\n    }\n    else\n    {\n        _548 = -i.world_normal;\n    }\n    float3 _572 = normalize(i.world_tangent.xyz - (_548 * dot(_548, i.world_tangent.xyz)));\n    float3 _600 = normalize(((_572 * m.x) + ((cross(_548, _572) * i.world_tangent.w) * m.y)) + (_548 * m.z));\n    float3 _603;\n    if (i.front_facing)\n    {\n        _603 = _600;\n    }\n    else\n    {\n        _603 = -_600;\n    }\n    return _603;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8230 = ddx(i.uv);\n    float2 _8234 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_743_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _743_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8230;\n        float2 param_3 = _8234;\n        float param_4 = _743_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8230;\n        float2 param_9 = _8234;\n        float4 param_10 = param_5;\n        float param_11 = _743_fa_vt[0].w;\n        float4 _8274 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8230;\n        float2 param_13 = _8234;\n        float4 param_14 = param_6;\n        float param_15 = _743_fa_vt[0].w;\n        float4 _8285 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8274.xy, _8274.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8285.xy, _8285.zw), param_7.xxxx);\n        if (_743_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _743_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _743_fa_env_horizon.w);\n    }\n    float param_19 = _743_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8344 = fa_tex_fix(param_21, param_22);\n    float4 _12223 = base_t;\n    _12223.x = _8344.x;\n    _12223.y = _8344.y;\n    _12223.z = _8344.z;\n    base_t = _12223;\n    float4 _8358 = (_12223 * _743_fa_base_color) * i.vertex_color;\n    float3 _11914 = i.world_normal;\n    float2 _11937 = 0.0f.xx;\n    if (_743_fa_maps.z > 0.5f)\n    {\n        float2 _8378 = ddx(i.uv);\n        float2 _8382 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_743_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _743_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8378;\n            float2 param_26 = _8382;\n            float param_27 = _743_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8378;\n            float2 param_32 = _8382;\n            float4 param_33 = param_28;\n            float param_34 = _743_fa_vt[1].w;\n            float4 _8421 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8378;\n            float2 param_36 = _8382;\n            float4 param_37 = param_29;\n            float param_38 = _743_fa_vt[1].w;\n            float4 _8432 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8421.xy, _8421.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8432.xy, _8432.zw), param_30.xxxx);\n            if (_743_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _743_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _743_fa_env_horizon.w);\n        }\n        float param_42 = _743_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8491 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8491 * 2.0f) - 1.0f.xxx;\n        bool _8498 = _743_fa_layers_f.w > 0.5f;\n        bool _8505;\n        if (_8498)\n        {\n            _8505 = _743_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8505 = _8498;\n        }\n        if (_8505)\n        {\n            _11937 = m.xy;\n        }\n        else\n        {\n            float3 _8514 = m;\n            float2 _8516 = _8514.xy * _743_fa_maps.x;\n            float3 _12232 = _8514;\n            _12232.x = _8516.x;\n            _12232.y = _8516.y;\n            m = _12232;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12232;\n            _11914 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8530 = ddx(i.uv);\n    float2 _8534 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_743_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _743_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8530;\n        float2 param_51 = _8534;\n        float param_52 = _743_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8530;\n        float2 param_57 = _8534;\n        float4 param_58 = param_53;\n        float param_59 = _743_fa_vt[2].w;\n        float4 _8573 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8530;\n        float2 param_61 = _8534;\n        float4 param_62 = param_54;\n        float param_63 = _743_fa_vt[2].w;\n        float4 _8584 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8573.xy, _8573.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8584.xy, _8584.zw), param_55.xxxx);\n        if (_743_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _743_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _743_fa_env_horizon.w);\n    }\n    float param_67 = _743_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8642 = fa_tex_fix(param_69, param_70);\n    float4 _12236 = mrt;\n    _12236.x = _8642.x;\n    _12236.y = _8642.y;\n    _12236.z = _8642.z;\n    mrt = _12236;\n    float2 _8666 = ddx(i.uv);\n    float2 _8670 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_743_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _743_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8666;\n        float2 param_74 = _8670;\n        float param_75 = _743_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8666;\n        float2 param_80 = _8670;\n        float4 param_81 = param_76;\n        float param_82 = _743_fa_vt[3].w;\n        float4 _8709 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8666;\n        float2 param_84 = _8670;\n        float4 param_85 = param_77;\n        float param_86 = _743_fa_vt[3].w;\n        float4 _8720 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8709.xy, _8709.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8720.xy, _8720.zw), param_78.xxxx);\n        if (_743_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _743_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _743_fa_env_horizon.w);\n    }\n    float param_90 = _743_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8779 = fa_tex_fix(param_92, param_93);\n    float2 _8791 = ddx(i.uv);\n    float2 _8795 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_743_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _743_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8791;\n        float2 param_97 = _8795;\n        float param_98 = _743_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8791;\n        float2 param_103 = _8795;\n        float4 param_104 = param_99;\n        float param_105 = _743_fa_vt[4].w;\n        float4 _8834 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8791;\n        float2 param_107 = _8795;\n        float4 param_108 = param_100;\n        float param_109 = _743_fa_vt[4].w;\n        float4 _8845 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8834.xy, _8834.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8845.xy, _8845.zw), param_101.xxxx);\n        if (_743_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _743_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _743_fa_env_horizon.w);\n    }\n    float param_113 = _743_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8909 = fa_tex_fix(param_115, param_116);\n    float _11919 = _743_fa_layers_a.x;\n    float _11920 = _743_fa_layers_a.y;\n    float _11923 = _743_fa_layers_a.z;\n    float _11922 = _743_fa_layers_b.w;\n    float _11925 = _743_fa_layers_c.x;\n    if (_743_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_743_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11919 *= _8779.y;\n            _11920 *= _8779.z;\n            _11922 *= occ_t.w;\n        }\n        if (_743_fa_layers_c.z > 1.5f)\n        {\n            _11923 *= mrt.x;\n            _11925 *= mrt.w;\n        }\n    }\n    Surface _11964 = { _8358.xyz, _8358.w, _11914, clamp(_743_fa_pbr.x * _8642.z, 0.0f, 1.0f), clamp(_743_fa_pbr.y * _8642.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_743_fa_maps.y * (_8779.x - 1.0f)), _743_fa_emissive.xyz + (_743_fa_model_emissive.xyz * _8909), _11919, _11920, _743_fa_layers_b.xyz, _11922, _11923, _743_fa_layers_a.w, _11925, _743_fa_layers_c.y, _743_fa_layers_d.xyz, _743_fa_tr_a.x, _743_fa_tr_a.y, _743_fa_tr_b.xyz, _743_fa_tr_a.z, _743_fa_layers_e.x, _743_fa_layers_e.y, _743_fa_layers_e.z, _743_fa_layers_f.xyz, _743_fa_layers_e.w, _11937 };\n    return _11964;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1912 = rect.zw - rect.xy;\n    float2 _1916 = _1912 * atlas;\n    float2 _1920 = ddx * _1916;\n    float2 _1924 = ddy * _1916;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1912), clamp(0.5f * log2(max(max(dot(_1920, _1920), dot(_1924, _1924)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1957 = _743_fa_counts.y < 0.5f;\n    bool _1964;\n    if (!_1957)\n    {\n        _1964 = _743_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1964 = _1957;\n    }\n    if (_1964)\n    {\n        return;\n    }\n    float3 _1970 = ddx(world_pos);\n    float3 _1973 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1977 = fa_cluster_texel(param);\n    int _1981 = int(_1977.w);\n    if (_1981 < 1)\n    {\n        return;\n    }\n    int _1991 = int(_743_fa_counts.y + 0.5f);\n    int param_1 = _1991;\n    float4 _1995 = fa_light_texel(param_1);\n    float2 _1998 = _1995.yz;\n    int _2002 = int(_1995.w);\n    int param_2 = _1991 + 1;\n    float4 _2007 = fa_light_texel(param_2);\n    float _2008 = _2007.x;\n    int _2014 = int(_743_fa_counts.w + 0.5f) - 1;\n    int _2018 = int(_1977.z);\n    float3 _2283;\n    for (int k = 0; k < _1981; k++)\n    {\n        int _2031 = _2018 + k;\n        int param_3 = _2002 + (_2031 >> 2);\n        int _2048 = (_1991 + 2) + (int(fa_light_texel(param_3)[_2031 & 3]) * 7);\n        int param_4 = _2048 + 6;\n        float4 _2053 = fa_light_texel(param_4);\n        if (((int(_2053.w + 0.5f) >> _2014) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2048;\n        float4 _2068 = fa_light_texel(param_5);\n        int param_6 = _2048 + 1;\n        float4 _2073 = fa_light_texel(param_6);\n        int param_7 = _2048 + 2;\n        float4 _2078 = fa_light_texel(param_7);\n        float3 _2081 = _2068.xyz;\n        float _2086 = dot(_2081, world_pos) + _2068.w;\n        float3 _2088 = _2073.xyz;\n        float _2093 = dot(_2088, world_pos) + _2073.w;\n        float3 _2095 = _2078.xyz;\n        float _2100 = dot(_2095, world_pos) + _2078.w;\n        bool _2105 = abs(_2086) > 0.5f;\n        bool _2113;\n        if (!_2105)\n        {\n            _2113 = abs(_2093) > 0.5f;\n        }\n        else\n        {\n            _2113 = _2105;\n        }\n        bool _2121;\n        if (!_2113)\n        {\n            _2121 = abs(_2100) > 0.5f;\n        }\n        else\n        {\n            _2121 = _2113;\n        }\n        if (_2121)\n        {\n            continue;\n        }\n        float _2136 = clamp(dot(geo_normal, normalize(_2095)) * _2053.z, 0.0f, 1.0f);\n        if (_2136 <= 0.0f)\n        {\n            continue;\n        }\n        float _2156 = (clamp((0.5f - abs(_2100)) * 10.0f, 0.0f, 1.0f) * _2136) * _2053.x;\n        float2 _2164 = float2(_2086 + 0.5f, 0.5f - _2093);\n        float2 _2174 = float2(dot(_2081, _1970), dot(_2088, _1970));\n        float2 _2184 = float2(dot(_2081, _1973), dot(_2088, _1973));\n        int param_8 = _2048 + 5;\n        float4 _2189 = fa_light_texel(param_8);\n        int param_9 = _2048 + 3;\n        float4 _2194 = fa_light_texel(param_9);\n        int param_10 = _2048 + 4;\n        float4 _2199 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2189.xyz;\n        bool _2209 = _2194.z > _2194.x;\n        if (_2209)\n        {\n            float4 param_11 = _2194;\n            float2 param_12 = _2164;\n            float2 param_13 = _1998;\n            float2 param_14 = _2174;\n            float2 param_15 = _2184;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2008 > 0.5f) && (_2008 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2235 = fa_dc_to_linear(param_16);\n                float4 _12015 = tx;\n                _12015.x = _2235.x;\n                _12015.y = _2235.y;\n                _12015.z = _2235.z;\n                tx = _12015;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2156 * tex_a) * _2189.w, 0.0f, 1.0f).xxx);\n        if (_2199.z > _2199.x)\n        {\n            float4 param_17 = _2199;\n            float2 param_18 = _2164;\n            float2 param_19 = _1998;\n            float2 param_20 = _2174;\n            float2 param_21 = _2184;\n            float4 _2279 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2008 > 1.5f)\n            {\n                float3 param_22 = _2279.xyz;\n                float3 _2289 = fa_dc_to_srgb(param_22);\n                _2283 = _2289;\n            }\n            else\n            {\n                _2283 = _2279.xyz;\n            }\n            float3 _2298 = (_2283 * 2.0f) - 1.0f.xxx;\n            float2 _2303 = _2298.xy * _2053.y;\n            float3 _2325 = (normalize(_2081) * _2303.x) + (normalize(_2088) * _2303.y);\n            float3 _2328 = normalize(normal);\n            normal = normalize(lerp(_2328, normalize((_2328 * max(_2298.z, 0.0500000007450580596923828125f)) + (_2325 - (_2328 * dot(_2328, _2325)))), clamp(_2156 * (_2209 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9240 = ix < org.x;\n    bool _9249;\n    if (!_9240)\n    {\n        _9249 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9249 = _9240;\n    }\n    bool _9257;\n    if (!_9249)\n    {\n        _9257 = iz < org.y;\n    }\n    else\n    {\n        _9257 = _9249;\n    }\n    bool _9266;\n    if (!_9257)\n    {\n        _9266 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9266 = _9257;\n    }\n    if (_9266)\n    {\n        return 0.0f;\n    }\n    int _9276 = ((ix & 31) * 32) + (iz & 31);\n    int _9281 = base + (_9276 >> 2);\n    float4 _9292 = fa_light_tex.Load(int3(int2(_9281 & 1023, _9281 >> 10), 0));\n    int _9295 = _9276 & 3;\n    float _9299;\n    if (_9295 == 0)\n    {\n        _9299 = _9292.x;\n    }\n    else\n    {\n        float _9307;\n        if (_9295 == 1)\n        {\n            _9307 = _9292.y;\n        }\n        else\n        {\n            float _9315;\n            if (_9295 == 2)\n            {\n                _9315 = _9292.z;\n            }\n            else\n            {\n                _9315 = _9292.w;\n            }\n            _9307 = _9315;\n        }\n        _9299 = _9307;\n    }\n    return float(y < (_9299 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_743_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9345 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9350 = _9345.xz - 0.5f.xx;\n    float2 _9353 = floor(_9350);\n    float2 _9357 = _9350 - _9353;\n    int _9361 = int(_9353.x);\n    int _9365 = int(_9353.y);\n    int _9369 = int(_743_fa_weather3.x);\n    int2 _9377 = int2(int(_743_fa_weather3.y), int(_743_fa_weather3.z));\n    int param = _9361;\n    int param_1 = _9365;\n    float _9385 = _9345.y;\n    float param_2 = _9385;\n    int param_3 = _9369;\n    int2 param_4 = _9377;\n    int _9393 = _9361 + 1;\n    int param_5 = _9393;\n    int param_6 = _9365;\n    float param_7 = _9385;\n    int param_8 = _9369;\n    int2 param_9 = _9377;\n    int _9407 = _9365 + 1;\n    int param_10 = _9361;\n    int param_11 = _9407;\n    float param_12 = _9385;\n    int param_13 = _9369;\n    int2 param_14 = _9377;\n    int param_15 = _9393;\n    int param_16 = _9407;\n    float param_17 = _9385;\n    int param_18 = _9369;\n    int2 param_19 = _9377;\n    float _9437 = _9357.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9437), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9437), _9357.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _743_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9027 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9037 = _9027 + dot(_9027, _9027.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9037.x + _9037.y) * _9037.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9051 = floor(p);\n    float2 _9054 = frac(p);\n    float2 _9062 = (_9054 * _9054) * (3.0f.xx - (_9054 * 2.0f));\n    float2 _9067 = mod(_9051, period.xx);\n    float2 _9074 = mod(_9051 + 1.0f.xx, period.xx);\n    float2 param = _9067;\n    float2 param_1 = float2(_9074.x, _9067.y);\n    float _9086 = _9062.x;\n    float2 param_2 = float2(_9067.x, _9074.y);\n    float2 param_3 = _9074;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9086), lerp(fa_hash21(param_2), fa_hash21(param_3), _9086), _9062.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9129 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9129 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9137 = xz * 3.0f;\n    float2 _9143 = mod(floor(_9137), 3840.0f.xx);\n    float2 param = _9143 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9161 = frac(_9137) - 0.5f.xx;\n    float2 param_1 = _9143 + 3.0f.xx;\n    float2 param_2 = _9143 + 29.0f.xx;\n    float2 _9179 = _9161 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9143 + 17.0f.xx;\n    float _9191 = frac((_743_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9194 = length(_9179);\n    float _9199 = _9194 - (_9191 * 0.3499999940395355224609375f);\n    return (_9179 / max(_9194, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9199 * 70.0f) * (((1.0f - _9191) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9199)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9161.x), abs(_9161.y))))) * _9129);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9453 = clamp(_743_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9453;\n    float _9457 = clamp(_743_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9457;\n    float _9461 = clamp(_743_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9461;\n    if (((_9453 <= 0.0f) && (_9457 <= 0.0f)) && (_9461 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9479 = 1.0f - fa_shelter(param);\n    float _9481 = wet;\n    float _9482 = _9481 * _9479;\n    wet = _9482;\n    float _9484 = snow;\n    float _9485 = _9484 * _9479;\n    snow = _9485;\n    float _9487 = pud;\n    float _9488 = _9487 * _9479;\n    pud = _9488;\n    if (((_9482 <= 0.0f) && (_9485 <= 0.0f)) && (_9488 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9503 = s.normal;\n    float _9507 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9503).y);\n    float _9510 = s.metallic;\n    float _9512 = 1.0f - clamp(_9510, 0.0f, 1.0f);\n    float _9516 = 1.0f - _9507;\n    float _9517 = wet * _9516;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9517) * _9512));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9517);\n    float _9540 = (0.300000011920928955078125f * _9517) * _9512;\n    if (_9540 > s.clearcoat)\n    {\n        s.clearcoat = _9540;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9553;\n    if (pud > 0.0f)\n    {\n        _9553 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9553 = 0.0f;\n    }\n    if (_9553 > 0.0f)\n    {\n        float2 _9571 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9571 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9571 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9605 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9553) * _9516;\n        if (_9605 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9605.xxx);\n            float _9620 = clamp(_743_fa_weather2.x, 0.0f, 1.0f);\n            if (_9620 > 0.0f)\n            {\n                float2 param_5 = _9571;\n                float param_6 = _9620;\n                float param_7 = fa_footprint;\n                float2 _9632 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9632.x, 0.0f, _9632.y) * _9605);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9605));\n            s.metallic *= (1.0f - _9605);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9605);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9605);\n            s.clearcoat = max(s.clearcoat, _9605);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_743_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9507 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9516;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9507);\n    s.clearcoat *= _9516;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9721 = float(3 << rootLevel);\n    float span = _9721;\n    float3 _9727 = floor(rel / _9721.xxx);\n    bool _9730 = any(bool3(_9727.x < 0.0f.xxx.x, _9727.y < 0.0f.xxx.y, _9727.z < 0.0f.xxx.z));\n    bool _9738;\n    if (!_9730)\n    {\n        _9738 = any(bool3(_9727.x >= dims.x, _9727.y >= dims.y, _9727.z >= dims.z));\n    }\n    else\n    {\n        _9738 = _9730;\n    }\n    if (_9738)\n    {\n        return 0;\n    }\n    int _9758 = int((_9727.x + (dims.x * (_9727.y + (dims.y * _9727.z)))) + 0.5f);\n    int param = base + (_9758 / 4);\n    int code = int(fa_light_texel(param)[_9758 & 3]);\n    float3 org = _9727 * span;\n    int _9776 = rootLevel + 2;\n    for (int k = 0; (k < _9776) && (code > 0); k++)\n    {\n        float _9789 = span;\n        float _9790 = _9789 * 0.5f;\n        span = _9790;\n        float3 _9792 = org;\n        float3 _9797 = step(_9792 + _9790.xxx, rel);\n        org = _9792 + (_9797 * _9790);\n        int _9815 = int(((_9797.x + (2.0f * _9797.y)) + (4.0f * _9797.z)) + 0.5f);\n        int param_1 = (base + code) + (_9815 / 4);\n        code = int(fa_light_texel(param_1)[_9815 & 3]);\n    }\n    int _9832;\n    if (code < 0)\n    {\n        _9832 = -code;\n    }\n    else\n    {\n        _9832 = 0;\n    }\n    return _9832;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5532_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5532_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5493 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5496 = _5493.x;\n    float _5498 = _5493.z;\n    float2 e = float2(_5496, _5498);\n    if (_5493.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5498)) * ((_5496 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5496)) * ((_5498 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9847 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9855 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9863 = fa_light_texel(param_2);\n    float _9867 = max(_9847.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9875 = (fa_world_pos - _9847.xyz) / _9867.xxx;\n    int _9882 = region + int(_9863.x + 0.5f);\n    int param_3 = _9882;\n    float3 param_4 = _9875;\n    float3 param_5 = _9855.xyz;\n    int param_6 = int(_9855.w + 0.5f);\n    int _9896 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9896 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9910 = _9875 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9914 = _9882 + _9896;\n    int param_7 = _9914;\n    float4 _9916 = fa_light_texel(param_7);\n    bool _9920 = _9916.x < 0.0f;\n    int _9923;\n    if (_9920)\n    {\n        _9923 = min(int(_9916.y + 0.5f), 8);\n    }\n    else\n    {\n        _9923 = 1;\n    }\n    float _9939 = 0.3257350027561187744140625f * n.y;\n    float _9943 = 0.3257350027561187744140625f * n.z;\n    float _9947 = 0.3257350027561187744140625f * n.x;\n    float _9955 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9962 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9972 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9979 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9993 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10003 = 8 + int(_9863.w);\n    int _10015;\n    float _10172;\n    float _10185;\n    float _10199;\n    for (int i = 0; i < _9923; i++)\n    {\n        if (_9920)\n        {\n            int param_8 = (_9914 + 1) + (i / 4);\n            _10015 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10015 = _9896;\n        }\n        float4 brick = _9916;\n        if (_9920)\n        {\n            int param_9 = _9882 + _10015;\n            brick = fa_light_texel(param_9);\n        }\n        int _10048 = int(brick.x + 0.5f);\n        int _10051 = _10048 & 15;\n        float _10055 = float(1 << _10051);\n        bool _10058 = !_9920;\n        bool _10064;\n        if (_10058)\n        {\n            _10064 = (_10048 & 16) != 0;\n        }\n        else\n        {\n            _10064 = _10058;\n        }\n        bool _10068 = (_10048 & 32) != 0;\n        float3 spot = _9875;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9920)\n        {\n            float3 _10077 = spot;\n            float3 _10086 = clamp(_10077, brick.yzw, brick.yzw + (3.0f * _10055).xxx);\n            float _10093 = 1.0f - (length(_10077 - _10086) / _10055);\n            within = _10093;\n            spot = _10086;\n            if (!(_10093 > 0.0f))\n            {\n                continue;\n            }\n            float _10103 = 1.0f - within;\n            pull = within / max(_10103 * _10103, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9867 * _10055;\n            info.x = float(_10051);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10130 = (spot - brick.yzw) / _10055.xxx;\n        float3 _10133 = floor(_10130);\n        float3 _10135 = clamp(_10133, 0.0f.xxx, 2.0f.xxx);\n        float3 _10140 = clamp(_10130 - _10135, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10003; k++)\n        {\n            float _10158 = float(k & 1);\n            float _10162 = float((k >> 1) & 1);\n            float _10166 = float((k >> 2) & 1);\n            if (_10158 > 0.5f)\n            {\n                _10172 = _10140.x;\n            }\n            else\n            {\n                _10172 = 1.0f - _10140.x;\n            }\n            if (_10162 > 0.5f)\n            {\n                _10185 = _10140.y;\n            }\n            else\n            {\n                _10185 = 1.0f - _10140.y;\n            }\n            if (_10166 > 0.5f)\n            {\n                _10199 = _10140.z;\n            }\n            else\n            {\n                _10199 = 1.0f - _10140.z;\n            }\n            float w = (_10172 * _10185) * _10199;\n            float3 _10213 = _10135 + float3(_10158, _10162, _10166);\n            int _10226 = int(((_10213.x + (4.0f * _10213.y)) + (16.0f * _10213.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9882 + _10015) + 1) + (_10226 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10246 = int(blocks[_10226 & 3]);\n            if (_10246 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10246 < 0))\n            {\n                continue;\n            }\n            float2 _10274 = float2(float(_10246 % 102) * 10.0f, 1024.0f + (float(_10246 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10068)\n            {\n                float2 param_11 = _10274 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10300 = ((_9910 - (brick.yzw + (_10213 * _10055))) * _9867) - moved;\n            float _10303 = length(_10300);\n            if (_10303 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10312 = _10300 / _10303.xxx;\n                float _10319 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10312, n)) * 0.5f);\n                w *= (_10319 * _10319);\n                if (!_10064)\n                {\n                    float3 param_12 = _10312;\n                    float2 param_13 = (_10274 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10340 = fa_gi_fetch(param_13);\n                    float _10347 = min(_10303 / _9863.y, 1.0f);\n                    float _10350 = _10340.x;\n                    if (_10347 > _10350)\n                    {\n                        float _10363 = max(_10340.y - (_10350 * _10350), 0.0f);\n                        float _10368 = _10347 - _10350;\n                        float _10377 = _10363 / max(_10363 + (_10368 * _10368), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10377 * _10377) * _10377);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10274 + float2(0.5f, 10.5f);\n            float4 _10398 = fa_gi_fetch(param_14);\n            float2 param_15 = _10274 + float2(1.5f, 10.5f);\n            float4 _10404 = fa_gi_fetch(param_15);\n            float2 param_16 = _10274 + float2(2.5f, 10.5f);\n            float4 _10410 = fa_gi_fetch(param_16);\n            float2 param_17 = _10274 + float2(3.5f, 10.5f);\n            float4 _10416 = fa_gi_fetch(param_17);\n            float2 param_18 = _10274 + float2(4.5f, 10.5f);\n            float4 _10422 = fa_gi_fetch(param_18);\n            float2 param_19 = _10274 + float2(5.5f, 10.5f);\n            float4 _10428 = fa_gi_fetch(param_19);\n            float2 param_20 = _10274 + float2(6.5f, 10.5f);\n            here += ((((((((((_10398.xyz * 0.2820948064327239990234375f) + (float3(_10398.w, _10404.xy) * _9939)) + (float3(_10404.zw, _10410.x) * _9943)) + (_10410.yzw * _9947)) + (_10416.xyz * _9955)) + (float3(_10416.w, _10422.xy) * _9962)) + (float3(_10422.zw, _10428.x) * _9972)) + (_10428.yzw * _9979)) + (fa_gi_fetch(param_20).xyz * _9993)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10520 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10520 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10520 / total));\n        weights += _10520;\n        if (_10058 || (_10520 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10133, 1.0f.xxx), 2.0f);\n        }\n        if (_9920 && (_10520 > strongest))\n        {\n            strongest = _10520;\n            spacing = _9867 * _10055;\n            info.x = float(_10051);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9863.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10594 = !moving;\n    bool _10601;\n    if (_10594)\n    {\n        _10601 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10601 = _10594;\n    }\n    if (_10601)\n    {\n        return;\n    }\n    float4 _10606 = slot;\n    float _10608 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10606;\n    spacing = _10608;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10617 = left * layer.w;\n    bool _10620 = !(left > 0.001000000047497451305389404296875f);\n    bool _10627;\n    if (!_10620)\n    {\n        _10627 = !(_10617 > 0.0f);\n    }\n    else\n    {\n        _10627 = _10620;\n    }\n    if (_10627)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10617);\n    left -= _10617;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10645 = int(_743_fa_pv.x + 0.5f);\n    int _10650 = int(_743_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10650) && (i < 8); i++)\n    {\n        int param = _10645;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10692 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10692;\n        if (!(_10692.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10650 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _12337;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_743_fa_cl_info.x) + int(_743_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_743_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7170;\n    if (fa_lm.z > 0.5f)\n    {\n        _7170 = 0.0f;\n    }\n    else\n    {\n        _7170 = (1.0f - clamp(_743_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7186 = _743_fa_gi_px.y > 0.5f;\n    if ((_7170 >= 1.0f) && (!_7186))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7201 = fa_light_texel(param_1);\n    bool _7216;\n    if (_7186)\n    {\n        _7216 = (int(_7201.y + 0.5f) & (int(_743_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7216 = _7186;\n    }\n    if (_7216)\n    {\n        return 0.0f;\n    }\n    bool _7221 = _7170 < 1.0f;\n    bool _7227;\n    if (_7221)\n    {\n        _7227 = _7201.w > 0.5f;\n    }\n    else\n    {\n        _7227 = _7221;\n    }\n    return _7227 ? _7170 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _910 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _923 = (c - (ru * hx)) - p;\n        float3 _929 = ru * (2.0f * hx);\n        float _935 = max(dot(_929, _929), 9.9999999392252902907785028219223e-09f);\n        float _939 = dot(_923, _929);\n        float t = clamp((-_939) / _935, 0.0f, 1.0f);\n        if (_910)\n        {\n            float _954 = dot(r, _929);\n            float _960 = _935 - (_954 * _954);\n            if (abs(_960) > (9.9999997473787516355514526367188e-06f * _935))\n            {\n                t = clamp(((dot(r, _923) * _954) - _939) / _960, 0.0f, 1.0f);\n            }\n        }\n        return (p + _923) + (_929 * t);\n    }\n    float3 q = p;\n    float _992 = dot(r, axis);\n    bool _1000;\n    if (_910)\n    {\n        _1000 = abs(_992) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1000 = _910;\n    }\n    if (_1000)\n    {\n        float _1010 = dot(c - p, axis) / _992;\n        if (_1010 > 0.0f)\n        {\n            q = p + (r * _1010);\n        }\n    }\n    float3 _1023 = q - c;\n    float2 xy = float2(dot(_1023, ru), dot(_1023, uu));\n    if (shape > 0.5f)\n    {\n        float _1038 = length(xy);\n        if (_1038 > hx)\n        {\n            xy *= (hx / _1038);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _791_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _791_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _829 = dot(d, right);\n    float _833 = dot(d, up);\n    float _844;\n    if (((_829 * _829) + (_833 * _833)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _844 = atan2(_833, _829) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _844 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_844 - floor(_844)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _615 = abs(d);\n    float _617 = _615.x;\n    float _619 = _615.y;\n    bool _620 = _617 >= _619;\n    bool _628;\n    if (_620)\n    {\n        _628 = _617 >= _615.z;\n    }\n    else\n    {\n        _628 = _620;\n    }\n    int _629;\n    if (_628)\n    {\n        _629 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _642;\n        if (_619 >= _615.z)\n        {\n            _642 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _642 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _629 = _642;\n    }\n    return _629;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1076 = fa_light_base(param);\n    bool _1080 = _743_fa_ambient.w > 4.5f;\n    int param_1 = _1076;\n    float4 _1084 = fa_light_texel(param_1);\n    int param_2 = _1076 + 1;\n    float4 _1089 = fa_light_texel(param_2);\n    float _1092 = _1089.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1102 = _1080 && (_1092 > 2.5f);\n    fa_light_is_area = _1102;\n    bool _1104 = _1092 < 0.5f;\n    float3 l;\n    if (_1104)\n    {\n        l = normalize(_1084.xyz);\n        if (_1080)\n        {\n            int param_3 = _1076 + 6;\n            float4 _1118 = fa_light_texel(param_3);\n            if (_1118.z > 0.5f)\n            {\n                int param_4 = _1076 + 4;\n                float4 _1128 = fa_light_texel(param_4);\n                int param_5 = _1076 + 5;\n                float4 _1133 = fa_light_texel(param_5);\n                float2 param_6 = _1118.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1128.xyz) * _1128.w, (-dot(world_pos, _1133.xyz)) * _1133.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1163 = _1084.xyz;\n        float3 _1165 = _1163 - world_pos;\n        float3 to_light = _1165;\n        float _1168 = length(_1165);\n        float reach = _1168;\n        bool front = true;\n        if (_1102)\n        {\n            int param_8 = _1076 + 7;\n            reach = max(_1168 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1076 + 4;\n            float4 _1192 = fa_light_texel(param_9);\n            int param_10 = _1076 + 5;\n            float4 _1197 = fa_light_texel(param_10);\n            int param_11 = _1076 + 6;\n            float4 _1202 = fa_light_texel(param_11);\n            float _1203 = _1202.w;\n            int param_12 = _1076 + 2;\n            float3 _1210 = normalize(fa_light_texel(param_12).xyz);\n            bool _1212 = _1203 > 1.5f;\n            bool _1220;\n            if (!_1212)\n            {\n                _1220 = dot(_1210, to_light) < 0.0f;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            front = _1220;\n            float3 r = 0.0f.xxx;\n            bool _1226 = _743_fa_stereo_px.x > 0.0f;\n            bool _1237;\n            if (_1226)\n            {\n                _1237 = gl_FragCoord.x >= _743_fa_stereo_px.x;\n            }\n            else\n            {\n                _1237 = _1226;\n            }\n            float4 _1238;\n            if (_1237)\n            {\n                _1238 = _743_fa_camera_pos_r;\n            }\n            else\n            {\n                _1238 = _743_fa_camera_pos;\n            }\n            float3 _1251 = _1238.xyz - world_pos;\n            bool _1255 = dot(n, n) > 0.5f;\n            bool _1263;\n            if (_1255)\n            {\n                _1263 = dot(_1251, _1251) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1263 = _1255;\n            }\n            if (_1263)\n            {\n                r = reflect(-normalize(_1251), normalize(n));\n            }\n            float3 param_13 = _1163;\n            float3 param_14 = _1210;\n            float3 param_15 = _1192.xyz;\n            float3 param_16 = _1197.xyz;\n            float param_17 = _1192.w;\n            float param_18 = _1197.w;\n            float param_19 = _1203;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1299 = length(to_light);\n        dist = _1299;\n        l = to_light / max(_1299, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1313 = reach / max(_1084.w, 0.001000000047497451305389404296875f);\n        float _1319 = clamp(1.0f - (_1313 * _1313), 0.0f, 1.0f);\n        float _1321;\n        if (front)\n        {\n            _1321 = _1319 * _1319;\n        }\n        else\n        {\n            _1321 = 0.0f;\n        }\n        atten = _1321;\n        bool _1332 = _1092 < 2.5f;\n        if ((_1092 > 1.5f) && _1332)\n        {\n            int param_22 = _1076 + 2;\n            float4 _1340 = fa_light_texel(param_22);\n            float _1350 = _1340.w;\n            int param_23 = _1076 + 3;\n            float4 _1355 = fa_light_texel(param_23);\n            float _1356 = _1355.x;\n            float cos_inner = _1356;\n            if (_1356 > 1.5f)\n            {\n                cos_inner = lerp(_1350, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1350, cos_inner, dot(-l, normalize(_1340.xyz)));\n        }\n        if (_1080 && (_1092 < 1.5f))\n        {\n            int param_24 = _1076 + 6;\n            float4 _1380 = fa_light_texel(param_24);\n            if (_1380.z > 0.5f)\n            {\n                float3 _1388 = -to_light;\n                int param_25 = _1076 + 4;\n                int param_26 = _1076 + 5;\n                float3 _1402 = fa_light_texel(param_25).xyz;\n                float3 _1406 = fa_light_texel(param_26).xyz;\n                float3 _1415 = float3(dot(_1388, _1402), dot(_1388, _1406), dot(_1388, cross(_1402, _1406)));\n                float3 param_27 = _1415;\n                int _1419 = fa_cube_face(param_27);\n                int param_28 = _1419;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1446 = float2(dot(_1415, cross(param_29, param_30)), dot(_1415, param_30)) / max(dot(_1415, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1450 = _1419 / 3;\n                float2 param_31 = _1380.xy + (float2(float(_1419 - (_1450 * 3)), float(_1450)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1446.x), 0.5f - (0.5f * _1446.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1076 + 7;\n            float4 _1480 = fa_light_texel(param_33);\n            if (_1480.z > 0.5f)\n            {\n                int param_34 = _1076 + 2;\n                int param_35 = _1076 + 4;\n                int param_36 = _1076 + 5;\n                float2 param_37 = _1480.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1080 && _1332)\n            {\n                int param_42 = _1076 + 6;\n                float4 _1527 = fa_light_texel(param_42);\n                int param_43 = _1076 + 7;\n                float4 _1532 = fa_light_texel(param_43);\n                bool _1535 = _1527.z > 0.5f;\n                bool _1542;\n                if (!_1535)\n                {\n                    _1542 = _1532.z > 0.5f;\n                }\n                else\n                {\n                    _1542 = _1535;\n                }\n                if (_1542)\n                {\n                    int param_44 = _1076 + 2;\n                    float4 _1549 = fa_light_texel(param_44);\n                    float3 _1553 = normalize(_1549.xyz);\n                    int param_45 = _1076 + 4;\n                    float4 _1558 = fa_light_texel(param_45);\n                    int param_46 = _1076 + 5;\n                    float4 _1563 = fa_light_texel(param_46);\n                    if (_1535)\n                    {\n                        float3 _1571 = -to_light;\n                        float _1578 = _1549.w;\n                        float _1594 = 0.5f / max(dot(_1571, _1553) * (sqrt(max(1.0f - (_1578 * _1578), 0.0f)) / max(_1578, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1527.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1571, _1558.xyz) * _1594), 0.5f - (dot(_1571, _1563.xyz) * _1594));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1532.z > 0.5f)\n                    {\n                        float2 param_49 = _1532.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1553;\n                        float3 param_52 = _1558.xyz;\n                        float3 param_53 = _1563.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11685 = _1089.xyz * atten;\n    if (_1080)\n    {\n        _11685 *= fa_light_tint;\n    }\n    int _1663;\n    if (_1104)\n    {\n        _1663 = 0;\n    }\n    else\n    {\n        _1663 = ((_1092 > 1.5f) && (_1092 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11696 = { l, _11685, atten, 1.0f, dist, _1663 };\n    return _11696;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7522 = n < 0;\n    bool _7529;\n    if (!_7522)\n    {\n        _7529 = n >= fa_light_count();\n    }\n    else\n    {\n        _7529 = _7522;\n    }\n    if (_7529)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7537 = fa_cl_light(param);\n    int param_1 = _7537;\n    float _7541 = fa_baked_keep(param_1);\n    if (_7541 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7537;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7557 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _11902 = { _7557.direction, _7557.color * _7541, _7557.attenuation * _7541, _7557.shadow, _7557._distance, _7557.type };\n    return _11902;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5058 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5065 = fa_screen_tex.Load(int3(_5058, 0));\n    bool _5068 = _5065.w > 0.5f;\n    bool _5078;\n    if (_5068)\n    {\n        _5078 = abs(d - _5065.x) <= tol;\n    }\n    else\n    {\n        _5078 = _5068;\n    }\n    if (_5078)\n    {\n        best = min(best, mod(floor(_5065.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5058;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3254 = int(face.y + 0.5f);\n    int _3265 = 32 >> _3254;\n    int _3268 = 32 >> ((want < _3254) ? _3254 : want);\n    int n = _3268;\n    float2 _3280 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3292 = int2(clamp(floor(_3280 * float(_3268)), 0.0f.xx, float(_3268 - 1).xx));\n    int2 page = _3292;\n    int _3310 = (((((_3265 * _3265) - (_3268 * _3268)) * 4) / 3) + (_3292.y * _3268)) + _3292.x;\n    int param = int(face.x + 0.5f) + (_3310 >> 2);\n    float4 _3320 = fa_light_texel(param);\n    int _3323 = _3310 & 3;\n    float _3327;\n    if (_3323 == 0)\n    {\n        _3327 = _3320.x;\n    }\n    else\n    {\n        float _3335;\n        if (_3323 == 1)\n        {\n            _3335 = _3320.y;\n        }\n        else\n        {\n            float _3343;\n            if (_3323 == 2)\n            {\n                _3343 = _3320.z;\n            }\n            else\n            {\n                _3343 = _3320.w;\n            }\n            _3335 = _3343;\n        }\n        _3327 = _3335;\n    }\n    if (_3327 < 0.5f)\n    {\n        return -1;\n    }\n    int _3362 = int(_3327 + 0.5f);\n    int _3366 = (_3362 >> 14) & 15;\n    int _3368 = 32 >> _3366;\n    n = _3368;\n    float _3371 = float(_3368);\n    page = int2(clamp(floor(_3280 * _3371), 0.0f.xx, float(_3368 - 1).xx));\n    int _3383 = (_3362 & 16383) - 1;\n    int _3388 = int(_2419_fa_vsm_az.w + 0.5f);\n    float _3399 = ((2.0f * face.z) * q.z) / (_3371 * 128.0f);\n    float _3404;\n    if (biases.y > 0.0f)\n    {\n        _3404 = biases.y;\n    }\n    else\n    {\n        _3404 = 1.5f * _3399;\n    }\n    float3 _3418 = q + (dq * _3404);\n    float _3426 = _3418.z;\n    int _3446 = _3383 / _3388;\n    float2 _3456 = float2(float(_3383 - (_3446 * _3388)), float(_3446)) * 136.0f;\n    uv = ((_3456 + 4.0f.xx) + clamp(((((_3418.xy / ((2.0f * face.z) * max(_3426, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2419_fa_vsm_atlas.xy;\n    rect = float4((_3456 + 0.5f.xx) / _2419_fa_vsm_atlas.xy, (_3456 + 135.5f.xx) / _2419_fa_vsm_atlas.xy);\n    float _3486;\n    if (biases.x > 0.0f)\n    {\n        _3486 = biases.x;\n    }\n    else\n    {\n        _3486 = 1.5f * _3399;\n    }\n    z = float4(_3426 - (_3486 * (1.0f + (0.5f * biases.z))), _3399, (_3399 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3362 >> 18);\n    return _3366;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5f)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2368;\n    if (gl_FragCoord.x >= _743_fa_stereo_px.x)\n    {\n        _2368 = _743_fa_stereo_px.x;\n    }\n    else\n    {\n        _2368 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2368, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2522 = float2(cos(_2516), sin(_2516));\n    float2 dir = _2522;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0f)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2554 = clamp((_2531 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2572 = sqrt((float(i) + 0.5f) * 0.0625f) * _2554;\n            float2 param_3 = uv + (dir * (_2419_fa_shadow_bias.zw * _2572));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2586 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2586 < (zr - (_2572 * plane)))\n            {\n                sum += _2586;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2614 = sum / cnt;\n        float _2624;\n        if (k < 0.0f)\n        {\n            _2624 = (-k) / max(_2614, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2624 = k;\n        }\n        fa_shadow_want = ((max(zr - _2614, 0.0f) * unit) * _2624) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2522;\n    }\n    float lit = 0.0f;\n    int _2658 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2658; i_1++)\n    {\n        float _2677 = sqrt((float(i_1) + 0.5f) / float(_2658)) * radius;\n        float2 param_7 = uv + (dir * (_2419_fa_shadow_bias.zw * _2677));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2677 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2658);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3520 = _743_fa_pbr.z < 0.5f;\n    bool _3527;\n    if (!_3520)\n    {\n        _3527 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3527 = _3520;\n    }\n    if (_3527)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3540 = fa_light_texel(param);\n    float _3541 = _3540.x;\n    if (_3541 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3550 = int(_3541 + 0.5f);\n    int param_1 = _3550;\n    float4 _3554 = fa_light_texel(param_1);\n    int param_2 = _3550 + 1;\n    float4 _3559 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3562 = _3554.y;\n    if (_3562 > 0.0f)\n    {\n        float _3579 = 1.0f - smoothstep(0.75f * _3562, _3562, length(world - _2419_fa_shadow_eye.xyz));\n        fade = _3579;\n        if (_3579 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3587 = _3554.x;\n    bool _3588 = _3587 > 2.5f;\n    int face = 0;\n    bool _3592 = _3587 > 3.5f;\n    bool _3604;\n    if (!_3592)\n    {\n        bool _3597 = !_3588;\n        bool _3603;\n        if (_3597)\n        {\n            _3603 = _3587 > 1.5f;\n        }\n        else\n        {\n            _3603 = _3597;\n        }\n        _3604 = _3603;\n    }\n    else\n    {\n        _3604 = _3592;\n    }\n    if (_3604)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3618 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3624 = sqrt(1.0f - (_3618 * _3618));\n    int _3629 = int(_3554.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3588)\n    {\n        int param_4 = _3550 + 2;\n        float4 _3648 = fa_light_texel(param_4);\n        int param_5 = (_3550 + 3) + face;\n        float4 _3655 = fa_light_texel(param_5);\n        if (_3655.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3666 = world - lpos;\n        float3 axis;\n        if (_3592)\n        {\n            int param_6 = face;\n            float3 param_7 = _3666;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3624;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3550 + 4;\n            float3 _3696 = fa_light_texel(param_12).xyz;\n            int param_13 = _3550 + 5;\n            float3 _3702 = fa_light_texel(param_13).xyz;\n            int param_14 = _3550 + 6;\n            float3 _3708 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3666, _3696), dot(_3666, _3702), dot(_3666, _3708));\n            float3 _3728 = float3(dot(n, _3696), dot(n, _3702), dot(n, _3708));\n            axis = _3728;\n            dq = _3728 * _3624;\n        }\n        planes = _3648.xy;\n        bool _3738 = q.z < _3648.x;\n        bool _3747;\n        if (!_3738)\n        {\n            _3747 = q.z > planes.y;\n        }\n        else\n        {\n            _3747 = _3738;\n        }\n        bool _3760;\n        if (!_3747)\n        {\n            _3760 = abs(q.x) > (_3648.w * q.z);\n        }\n        else\n        {\n            _3760 = _3747;\n        }\n        bool _3773;\n        if (!_3760)\n        {\n            _3773 = abs(q.y) > (_3648.w * q.z);\n        }\n        else\n        {\n            _3773 = _3760;\n        }\n        if (_3773)\n        {\n            return 1.0f;\n        }\n        float _3780 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3559.xy, min(sqrt(1.0f - (_3780 * _3780)) / max(abs(dot(n, _3666)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3655.xy, _3648.w, 0.0f);\n        int _3853 = clamp(int(floor(log2(max(max((_2419_fa_vsm_sel.x * dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz)) + _2419_fa_vsm_sel.y, 0.0f) / max(_3648.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3559.z)), int(_3655.z + 0.5f), 5);\n        own = _3853;\n        bool _3858 = (_3629 == 2) && (_3853 < 5);\n        wide = _3858;\n        tries = _3858 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3867 = (_3550 + 2) + (face * 6);\n        int param_15 = _3867;\n        int param_16 = _3867 + 1;\n        int param_17 = _3867 + 3;\n        float4 _3881 = fa_light_texel(param_17);\n        int param_18 = _3867 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3867 + 5;\n        float4 _3890 = fa_light_texel(param_19);\n        float _3902 = _3890.x * max(dot(_3881, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3919 = clamp(dot(n, _3881.xyz), -1.0f, 1.0f);\n        float _3938 = min(sqrt(1.0f - (_3919 * _3919)) / max(abs(dot(n, world - lpos)) / max(dot(_3881, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3941 = _3559.y;\n        float _3943;\n        if (_3941 > 0.0f)\n        {\n            _3943 = _3941;\n        }\n        else\n        {\n            _3943 = 1.5f * _3902;\n        }\n        float4 _3963 = float4(world + (n * (_3943 * _3624)), 1.0f);\n        float _3967 = dot(_3881, _3963);\n        if (_3967 < _3890.y)\n        {\n            return 1.0f;\n        }\n        float2 _3984 = float2(dot(fa_light_texel(param_15), _3963), dot(fa_light_texel(param_16), _3963)) / _3967.xx;\n        uv = _3984;\n        bool _3989 = _3984.x < rect.x;\n        bool _3998;\n        if (!_3989)\n        {\n            _3998 = uv.x > rect.z;\n        }\n        else\n        {\n            _3998 = _3989;\n        }\n        bool _4007;\n        if (!_3998)\n        {\n            _4007 = uv.y < rect.y;\n        }\n        else\n        {\n            _4007 = _3998;\n        }\n        bool _4016;\n        if (!_4007)\n        {\n            _4016 = uv.y > rect.w;\n        }\n        else\n        {\n            _4016 = _4007;\n        }\n        if (_4016)\n        {\n            return 1.0f;\n        }\n        float _4022 = _3559.x;\n        float _4024;\n        if (_4022 > 0.0f)\n        {\n            _4024 = _4022;\n        }\n        else\n        {\n            _4024 = 1.5f * _3902;\n        }\n        z = float4(_3967 - (_4024 * (1.0f + (0.5f * _3938))), _3902, (_3902 * min(_3938, 3.0f)) * 0.5f, 0.0f);\n        planes = _3890.yz;\n    }\n    float s = -1.0f;\n    int _4064;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4096;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3588)\n        {\n            if (wide)\n            {\n                _4064 = min((own + 2), 5);\n            }\n            else\n            {\n                _4064 = own;\n            }\n            int param_20 = _4064;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4085 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4085;\n            if (_4085 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4096 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4096 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3629;\n        float param_37 = _3554.w;\n        float param_38 = _4096;\n        float _4139 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4139 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4139;\n        if (_3588)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4159;\n    if (s < 0.0f)\n    {\n        _4159 = 1.0f;\n    }\n    else\n    {\n        _4159 = lerp(1.0f, s, fade);\n    }\n    return _4159;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5098 = _743_fa_ct_b.w > 0.5f;\n    bool _5104;\n    if (_5098)\n    {\n        _5104 = _743_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5104 = _5098;\n    }\n    bool _5110;\n    if (_5104)\n    {\n        _5110 = _2419_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5110 = _5104;\n    }\n    if (_5110)\n    {\n        int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5122 = fa_light_texel(param);\n        float _5123 = _5122.z;\n        if (_5123 > 0.5f)\n        {\n            traced = true;\n            float _5136 = dot(_743_fa_ct_fwd.xyz, world) + _743_fa_ct_fwd.w;\n            float _5141 = fa_rt_slope;\n            float _5142 = ((0.00200000009499490261077880859375f * _5136) + 0.00999999977648258209228515625f) + _5141;\n            float4 _5148 = float4(world, 1.0f);\n            float _5153 = dot(_743_fa_ct_vpw, _5148);\n            if (_5153 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5170 = float2(dot(_743_fa_ct_vpx, _5148), dot(_743_fa_ct_vpy, _5148)) / _5153.xx;\n                float _5175 = (_5170.x * 0.5f) + 0.5f;\n                float _5179;\n                if (_743_fa_ct_a.y > 0.5f)\n                {\n                    _5179 = (_5170.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5179 = 0.5f - (_5170.y * 0.5f);\n                }\n                bool _5195 = _5175 >= 0.0f;\n                bool _5201;\n                if (_5195)\n                {\n                    _5201 = _5175 < 1.0f;\n                }\n                else\n                {\n                    _5201 = _5195;\n                }\n                bool _5207;\n                if (_5201)\n                {\n                    _5207 = _5179 >= 0.0f;\n                }\n                else\n                {\n                    _5207 = _5201;\n                }\n                bool _5213;\n                if (_5207)\n                {\n                    _5213 = _5179 < 1.0f;\n                }\n                else\n                {\n                    _5213 = _5207;\n                }\n                if (_5213)\n                {\n                    int2 _5220 = int2(_743_fa_ct_a.zw);\n                    int2 _5231 = clamp(int2(float2(_5175, _5179) * _743_fa_ct_a.zw), int2(0, 0), _5220 - int2(1, 1));\n                    bool _5234 = _5123 < 1.5f;\n                    float _5235;\n                    if (_5234)\n                    {\n                        _5235 = 1.0f;\n                    }\n                    else\n                    {\n                        _5235 = (_5123 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5249 = fa_screen_tex.Load(int3(_5231, 0));\n                    bool _5252 = _5249.w > 0.5f;\n                    bool _5262;\n                    if (_5252)\n                    {\n                        _5262 = abs(_5136 - _5249.x) <= _5142;\n                    }\n                    else\n                    {\n                        _5262 = _5252;\n                    }\n                    if (_5262)\n                    {\n                        best = mod(floor(_5249.z / _5235), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5231;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5231 + int2(-1, -1);\n                        int2 param_2 = _5220;\n                        float param_3 = _5136;\n                        float param_4 = _5142;\n                        float param_5 = _5235;\n                        float param_6 = best;\n                        float _5287 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5287;\n                        int2 param_7 = _5231 + int2(0, -1);\n                        int2 param_8 = _5220;\n                        float param_9 = _5136;\n                        float param_10 = _5142;\n                        float param_11 = _5235;\n                        float param_12 = _5287;\n                        float _5302 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5302;\n                        int2 param_13 = _5231 + int2(1, -1);\n                        int2 param_14 = _5220;\n                        float param_15 = _5136;\n                        float param_16 = _5142;\n                        float param_17 = _5235;\n                        float param_18 = _5302;\n                        float _5317 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5317;\n                        int2 param_19 = _5231 + int2(-1, 0);\n                        int2 param_20 = _5220;\n                        float param_21 = _5136;\n                        float param_22 = _5142;\n                        float param_23 = _5235;\n                        float param_24 = _5317;\n                        float _5332 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5332;\n                        int2 param_25 = _5231 + int2(1, 0);\n                        int2 param_26 = _5220;\n                        float param_27 = _5136;\n                        float param_28 = _5142;\n                        float param_29 = _5235;\n                        float param_30 = _5332;\n                        float _5347 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5347;\n                        int2 param_31 = _5231 + int2(-1, 1);\n                        int2 param_32 = _5220;\n                        float param_33 = _5136;\n                        float param_34 = _5142;\n                        float param_35 = _5235;\n                        float param_36 = _5347;\n                        float _5362 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5362;\n                        int2 param_37 = _5231 + int2(0, 1);\n                        int2 param_38 = _5220;\n                        float param_39 = _5136;\n                        float param_40 = _5142;\n                        float param_41 = _5235;\n                        float param_42 = _5362;\n                        float _5377 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5377;\n                        int2 param_43 = _5231 + int2(1, 1);\n                        int2 param_44 = _5220;\n                        float param_45 = _5136;\n                        float param_46 = _5142;\n                        float param_47 = _5235;\n                        float param_48 = _5377;\n                        float _5392 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5392;\n                    }\n                    if ((_743_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5411 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5220.x, 0), 0));\n                        float _5415;\n                        if (_5234)\n                        {\n                            _5415 = _5411.y;\n                        }\n                        else\n                        {\n                            float _5423;\n                            if (_5123 < 2.5f)\n                            {\n                                _5423 = _5411.z;\n                            }\n                            else\n                            {\n                                _5423 = _5411.w;\n                            }\n                            _5415 = _5423;\n                        }\n                        if (_5415 < 16777214.0f)\n                        {\n                            float param_49 = _5415;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5442 = !traced;\n    bool _5449;\n    if (!_5442)\n    {\n        _5449 = _743_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5449 = _5442;\n    }\n    if (_5449)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5462 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5462;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2407;\n    if (i == 0)\n    {\n        _2407 = _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = _2419_fa_shadow_split.z;\n            }\n            else\n            {\n                _2433 = _2419_fa_shadow_split.w;\n            }\n            _2425 = _2433;\n        }\n        _2407 = _2425;\n    }\n    return _2407;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2723 = max(_2419_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2728 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2734 = sqrt(1.0f - (_2728 * _2728));\n    float _2742 = min(_2734 / max(_2728, 0.20000000298023223876953125f), 4.0f);\n    float _2747;\n    if (_2419_fa_shadow_bias.y > 0.0f)\n    {\n        _2747 = _2419_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2747 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float4 _2772 = mul(float4(world + (n * (_2747 * _2734)), 1.0f), _2419_fa_shadow_mat[ci]);\n    rect = _2419_fa_shadow_rect[ci];\n    uv = _2772.xy;\n    z = 0.0f.xxxx;\n    float _2780 = _2772.x;\n    bool _2783 = _2780 < rect.x;\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2780 > rect.z;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    bool _2801;\n    if (!_2792)\n    {\n        _2801 = _2772.y < rect.y;\n    }\n    else\n    {\n        _2801 = _2792;\n    }\n    bool _2810;\n    if (!_2801)\n    {\n        _2810 = _2772.y > rect.w;\n    }\n    else\n    {\n        _2810 = _2801;\n    }\n    bool _2817;\n    if (!_2810)\n    {\n        _2817 = _2772.z > 1.0f;\n    }\n    else\n    {\n        _2817 = _2810;\n    }\n    if (_2817)\n    {\n        return false;\n    }\n    float _2826;\n    if (_2419_fa_shadow_bias.x > 0.0f)\n    {\n        _2826 = _2419_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2826 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    z = float4(_2772.z - ((_2826 * (1.0f + (0.5f * _2742))) / _2723), _2419_fa_shadow_info[ci].x, _2723, ((_2419_fa_shadow_info[ci].x * min(_2742, 3.0f)) * 0.5f) / _2723);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2419_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2876 = fa_vsm_texel(param);\n    int _2879 = entry & 3;\n    float _2882;\n    if (_2879 == 0)\n    {\n        _2882 = _2876.x;\n    }\n    else\n    {\n        float _2890;\n        if (_2879 == 1)\n        {\n            _2890 = _2876.y;\n        }\n        else\n        {\n            float _2898;\n            if (_2879 == 2)\n            {\n                _2898 = _2876.z;\n            }\n            else\n            {\n                _2898 = _2876.w;\n            }\n            _2890 = _2898;\n        }\n        _2882 = _2890;\n    }\n    return _2882;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2925 = 0.125f * exp2(float(level));\n    float _2931 = exp2(float(got - level));\n    float _2954 = _2925 * _2931;\n    return float4(_2419_fa_vsm_win[got].xy + (floor((page + floor(((_2419_fa_vsm_win[level].xy - _2419_fa_vsm_win[got].xy) / _2925.xx) + 0.5f.xx)) / _2931.xx) * _2954), _2954, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2973 = 0.125f * exp2(float(level));\n    float2 _2982 = floor((at - _2419_fa_vsm_win[level].xy) / _2973.xx);\n    float _2984 = _2982.x;\n    bool _2985 = _2984 < 0.0f;\n    bool _2992;\n    if (!_2985)\n    {\n        _2992 = _2982.y < 0.0f;\n    }\n    else\n    {\n        _2992 = _2985;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2984 >= 64.0f;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    bool _3006;\n    if (!_2999)\n    {\n        _3006 = _2982.y >= 64.0f;\n    }\n    else\n    {\n        _3006 = _2999;\n    }\n    if (_3006)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3022 = (int2(_2419_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2982)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3022.y * 64) + _3022.x;\n    float _3034 = fa_vsm_entry(param, param_1);\n    if (_3034 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3046 = (int(_3034 + 0.5f) >> 14) & 15;\n    if (_3046 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3046;\n        float2 param_4 = _2982;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3034);\n    }\n    return float4(_2419_fa_vsm_win[level].xy + (_2982 * _2973), _2973, _3034);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3083 = int(found.w + 0.5f);\n    int _3091 = (_3083 & 16383) - 1;\n    int _3097 = int(_2419_fa_vsm_az.w + 0.5f);\n    float _3101 = found.z * 0.0078125f;\n    float _3106;\n    if (_2419_fa_shadow_bias.y > 0.0f)\n    {\n        _3106 = _2419_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3106 = found.z * 0.01171875f;\n    }\n    float _3119 = _3106 * b.z;\n    int _3145 = _3091 / _3097;\n    float2 _3156 = float2(float(_3091 - (_3145 * _3097)), float(_3145)) * 136.0f;\n    uv = ((_3156 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3119)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2419_fa_vsm_atlas.xy;\n    rect = float4((_3156 + 0.5f.xx) / _2419_fa_vsm_atlas.xy, (_3156 + 135.5f.xx) / _2419_fa_vsm_atlas.xy);\n    float _3190 = max(_2419_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3195;\n    if (_2419_fa_shadow_bias.x > 0.0f)\n    {\n        _3195 = _2419_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3195 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3119)) - _2419_fa_vsm_ax.w) * _2419_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3195 * (1.0f + (0.5f * b.w))) / _3190), _3101, _3190, ((_3101 * min(b.w, 3.0f)) * 0.5f) / _3190);\n    fa_vsm_fresh = float(_3083 >> 18);\n    return (_3083 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_743_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4179 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    if (_4179 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4188 = _2419_fa_shadow_lcfg.y > 0.5f;\n    float _4198 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    float _4201;\n    if (_4188)\n    {\n        _4201 = _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4179 - 1;\n        _4201 = fa_shadow_split_at(param);\n    }\n    if (_4198 > _4201)\n    {\n        return 1.0f;\n    }\n    int _4223 = int(_2419_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4188)\n    {\n        int _4240 = int(_2419_fa_vsm_sel.w + 0.5f);\n        float _4255 = log2(max(((_2419_fa_vsm_sel.x * _4198) + _2419_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2419_fa_vsm_sel.z;\n        int _4260 = clamp(int(floor(_4255)), 0, _4240);\n        own = _4260;\n        if (((_2419_fa_shadow_cfg.y > 0.0f) && (_4255 > 0.0f)) && (_4260 < _4240))\n        {\n            t = clamp((frac(_4255) - (1.0f - _2419_fa_shadow_cfg.y)) / _2419_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4285 = (_4223 == 2) && (own < _4240);\n        wide = _4285;\n        int _4287;\n        if (_4285)\n        {\n            _4287 = min((own + 2), _4240);\n        }\n        else\n        {\n            _4287 = own;\n        }\n        m = _4287;\n        end = _4240 + 1;\n        tries = _4240 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4303 = _4179 > 1;\n        bool _4310;\n        if (_4303)\n        {\n            _4310 = _4198 > _2419_fa_shadow_split.x;\n        }\n        else\n        {\n            _4310 = _4303;\n        }\n        if (_4310)\n        {\n            m = 1;\n        }\n        bool _4314 = _4179 > 2;\n        bool _4321;\n        if (_4314)\n        {\n            _4321 = _4198 > _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            _4321 = _4314;\n        }\n        if (_4321)\n        {\n            m = 2;\n        }\n        bool _4325 = _4179 > 3;\n        bool _4332;\n        if (_4325)\n        {\n            _4332 = _4198 > _2419_fa_shadow_split.z;\n        }\n        else\n        {\n            _4332 = _4325;\n        }\n        if (_4332)\n        {\n            m = 3;\n        }\n        int _4336 = min(_4179, 4);\n        end = _4336;\n        tries = _4336;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4188)\n    {\n        pa = float4(dot(world, _2419_fa_vsm_ax.xyz), dot(world, _2419_fa_vsm_ay.xyz), dot(n, _2419_fa_vsm_ax.xyz), dot(n, _2419_fa_vsm_ay.xyz));\n        float _4372 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4378 = sqrt(1.0f - (_4372 * _4372));\n        pb = float4(dot(world, _2419_fa_vsm_az.xyz), dot(n, _2419_fa_vsm_az.xyz), _4378, min(_4378 / max(_4372, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4471;\n    int _4542;\n    float _4570;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4188)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4425 = fa_vsm_page_at(param_1, param_2);\n            float _4427 = _4425.w;\n            bool _4428 = _4427 >= 0.0f;\n            has = _4428;\n            none = (_4427 > (-1.5f)) && (!_4428);\n            if (_4428)\n            {\n                float4 param_3 = _4425;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4448 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4448;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4464 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4464;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4471 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4471 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4223;\n            float param_25 = _2419_fa_shadow_cfg.w;\n            float param_26 = _4471;\n            float _4513 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4513;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4542 = end;\n            }\n            else\n            {\n                _4542 = m + 1;\n            }\n            m = _4542;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4188)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2419_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4570 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4570 = _2419_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4589 = _2419_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4570, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4198 - (fa_shadow_split_at(param_29) - _4589)) / _4589, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4188)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4188)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4638 = max(_2419_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2419_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4198 - (_2419_fa_shadow_split.x - _4638)) / _4638, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4659;\n        if ((found + 1) < _4179)\n        {\n            _4659 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4659 = 1.0f;\n        }\n        s = lerp(s, _4659, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4849 = _743_fa_ct_b.y > 0.5f;\n    bool _4855;\n    if (_4849)\n    {\n        _4855 = _743_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4855 = _4849;\n    }\n    if (_4855)\n    {\n        float _4869 = dot(_743_fa_ct_fwd.xyz, fa_world_pos) + _743_fa_ct_fwd.w;\n        float4 _4877 = float4(fa_world_pos, 1.0f);\n        float _4883 = dot(_743_fa_ct_vpw, _4877);\n        if (_4883 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4902 = float2(dot(_743_fa_ct_vpx, _4877), dot(_743_fa_ct_vpy, _4877)) / _4883.xx;\n            float _4907 = (_4902.x * 0.5f) + 0.5f;\n            float _4911;\n            if (_743_fa_ct_a.y > 0.5f)\n            {\n                _4911 = (_4902.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4911 = 0.5f - (_4902.y * 0.5f);\n            }\n            bool _4927 = _4907 >= 0.0f;\n            bool _4933;\n            if (_4927)\n            {\n                _4933 = _4907 < 1.0f;\n            }\n            else\n            {\n                _4933 = _4927;\n            }\n            bool _4939;\n            if (_4933)\n            {\n                _4939 = _4911 >= 0.0f;\n            }\n            else\n            {\n                _4939 = _4933;\n            }\n            bool _4945;\n            if (_4939)\n            {\n                _4945 = _4911 < 1.0f;\n            }\n            else\n            {\n                _4945 = _4939;\n            }\n            if (_4945)\n            {\n                int2 _4961 = clamp(int2(float2(_4907, _4911) * _743_fa_ct_a.zw), int2(0, 0), int2(_743_fa_ct_a.zw) - int2(1, 1));\n                float4 _4969 = fa_screen_tex.Load(int3(_4961, 0));\n                bool _4972 = _4969.w > 0.5f;\n                bool _4988;\n                if (_4972)\n                {\n                    _4988 = abs(_4869 - _4969.x) <= (((0.00200000009499490261077880859375f * _4869) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4988 = _4972;\n                }\n                if (_4988)\n                {\n                    rt_hit = true;\n                    rt_vis = _4969.y;\n                    if (_743_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5008 = fa_screen_tex.Load(int3(_4961 + int2(int(_743_fa_ct_a.z), 0), 0));\n                        float _5009 = _5008.x;\n                        if (_5009 < 16777214.0f)\n                        {\n                            float param = _5009;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5022 = _743_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5022)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5035 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5035;\n    }\n    if (rt_hit)\n    {\n        float _5040;\n        if (_5022)\n        {\n            _5040 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5040 = rt_vis;\n        }\n        return _5040;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6897 = _743_fa_ct_a.x < 0.5f;\n    bool _6904;\n    if (!_6897)\n    {\n        _6904 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6904 = _6897;\n    }\n    if (_6904)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6917 = fa_light_texel(param);\n    float _6918 = _6917.y;\n    float len = _6918;\n    if (_6918 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6928 = _743_fa_stereo_px.x > 0.0f;\n    bool _6936;\n    if (_6928)\n    {\n        _6936 = gl_FragCoord.x >= _743_fa_stereo_px.x;\n    }\n    else\n    {\n        _6936 = _6928;\n    }\n    float4 _6937;\n    if (_6936)\n    {\n        _6937 = _743_fa_camera_pos_r;\n    }\n    else\n    {\n        _6937 = _743_fa_camera_pos;\n    }\n    float _6948 = length(world - _6937.xyz);\n    float _6957 = 1.0f - smoothstep(0.5f * _743_fa_ct_b.x, _743_fa_ct_b.x, _6948);\n    if (_6957 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6963 = len;\n    float _6966 = min(_6963, 0.89999997615814208984375f * dist);\n    len = _6966;\n    float _6971 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6948);\n    float _6976 = _6971 + (0.5f * _6966);\n    float3 _6982 = world + (gn * _6971);\n    float _6984 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7045;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6999 = (float(k) + _6984) * 0.083333335816860198974609375f;\n        float3 _7007 = _6982 + (l * (_6999 * len));\n        float4 _7013 = float4(_7007, 1.0f);\n        float _7018 = dot(_743_fa_ct_vpw, _7013);\n        if (_7018 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7036 = float2(dot(_743_fa_ct_vpx, _7013), dot(_743_fa_ct_vpy, _7013)) / _7018.xx;\n        float _7040 = _7036.x * 0.5f;\n        float _7041 = _7040 + 0.5f;\n        if (_743_fa_ct_a.y > 0.5f)\n        {\n            _7045 = (_7036.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7045 = 0.5f - (_7036.y * 0.5f);\n        }\n        bool _7061 = _7041 < 0.0f;\n        bool _7068;\n        if (!_7061)\n        {\n            _7068 = _7041 >= 1.0f;\n        }\n        else\n        {\n            _7068 = _7061;\n        }\n        bool _7075;\n        if (!_7068)\n        {\n            _7075 = _7045 < 0.0f;\n        }\n        else\n        {\n            _7075 = _7068;\n        }\n        bool _7082;\n        if (!_7075)\n        {\n            _7082 = _7045 >= 1.0f;\n        }\n        else\n        {\n            _7082 = _7075;\n        }\n        if (_7082)\n        {\n            break;\n        }\n        float4 _7106 = fa_screen_tex.Load(int3(clamp(int2(float2(_7041, _7045) * _743_fa_ct_a.zw), int2(0, 0), int2(_743_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7106.w < 0.5f)\n        {\n            continue;\n        }\n        float _7124 = (dot(_743_fa_ct_fwd.xyz, _7007) + _743_fa_ct_fwd.w) - _7106.x;\n        if ((_7124 > _6971) && (_7124 < _6976))\n        {\n            occ = max(occ, (1.0f - (_6999 * _6999)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7041, 0.5f - _7040), min(_7045, 1.0f - _7045))));\n        }\n    }\n    return 1.0f - (occ * _6957);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7294 = fa_baked_keep(param);\n    if (_7294 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11864 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11864;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7320 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11866 = _7320.color;\n    float _11867 = _7320.attenuation;\n    float _11868 = _7320.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7324 = shadow_always || fa_light_is_area;\n    bool _7331;\n    if (!_7324)\n    {\n        _7331 = _2419_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7331 = _7324;\n    }\n    bool _7340;\n    if (!_7331)\n    {\n        _7340 = dot(seen, _7320.direction) > 0.0f;\n    }\n    else\n    {\n        _7340 = _7331;\n    }\n    bool _7349;\n    if (!_7340)\n    {\n        _7349 = dot(coat, _7320.direction) > 0.0f;\n    }\n    else\n    {\n        _7349 = _7340;\n    }\n    bool _7356;\n    if (_7349)\n    {\n        _7356 = _7320.type == 0;\n    }\n    else\n    {\n        _7356 = _7349;\n    }\n    if (_7356 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7320.direction;\n        float _7367 = fa_shadow_factor(param_5, param_6);\n        _11868 = _7367;\n        _11866 = (_11866 * _7367) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7384;\n        if (_7349)\n        {\n            _7384 = _7320.type != 0;\n        }\n        else\n        {\n            _7384 = _7349;\n        }\n        bool _7390;\n        if (_7384)\n        {\n            _7390 = _11867 > 0.0f;\n        }\n        else\n        {\n            _7390 = _7384;\n        }\n        if (_7390)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7320.direction;\n            float _7409 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11868 = _7409;\n            _11866 = (_11866 * _7409) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7428;\n    if (_7349)\n    {\n        _7428 = _743_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7428 = _7349;\n    }\n    bool _7434;\n    if (_7428)\n    {\n        _7434 = _11867 > 0.0f;\n    }\n    else\n    {\n        _7434 = _7428;\n    }\n    if (_7434)\n    {\n        float _7441;\n        if (_7320.type == 0)\n        {\n            _7441 = 1000000000.0f;\n        }\n        else\n        {\n            _7441 = _7320._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7320.direction;\n        float param_18 = _7441;\n        float _7459 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11868 *= _7459;\n        _11866 *= _7459;\n    }\n    float _7472 = _11867;\n    float _7473 = _7472 * _7294;\n    _11867 = _7473;\n    float3 _7477 = _11866;\n    float3 _7478 = _7477 * _7294;\n    _11866 = _7478;\n    LightSample _11883 = { _7320.direction, _7478, _7473, _11868, _7320._distance, _7320.type };\n    return _11883;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7489 = n < 0;\n    bool _7496;\n    if (!_7489)\n    {\n        _7496 = n >= fa_light_count();\n    }\n    else\n    {\n        _7496 = _7489;\n    }\n    if (_7496)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7518 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7518;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6134 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6142 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6145 = int(_6134);\n    int _6148 = int(_6142);\n    float _6158 = _6142 - float(_6148);\n    int _6213 = (_6145 * 9) + _6148;\n    int _6233 = ((_6145 + 1) * 9) + _6148;\n    return lerp(lerp(_6209[_6213], _6209[_6213 + 1], _6158), lerp(_6209[_6233], _6209[_6233 + 1], _6158), _6134 - float(_6145));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11697 = false;\n    float _11698 = 1.0f;\n    float _11699 = 1.0f;\n    float _11700 = 1.0f;\n    float _11701 = 0.0f;\n    float _11702 = 0.0f;\n    float _11703 = 0.0f;\n    float _11704 = 0.0f;\n    float _11706 = 1.0f;\n    bool _11707 = false;\n    float3 _11708 = 0.0f.xxx;\n    float _11709 = 1.0f;\n    float _11710 = 1.0f;\n    float _11711 = 1.0f;\n    float _11712 = 0.0f;\n    float _11713 = 0.0f;\n    float3 _11714 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11715 = float3(0.0f, 0.0f, 1.0f);\n    float _11716 = 1.0f;\n    float _11717 = 1.0f;\n    bool _11718 = false;\n    float _11719 = 0.0f;\n    float3 _11720 = float3(1.0f, 0.0f, 0.0f);\n    float _11721 = 0.0f;\n    float _11722 = 0.0f;\n    float3 _11723 = 1.0f.xxx;\n    float _11724 = 0.0f;\n    float _6292 = clamp(s.specular, 0.0f, 1.0f);\n    float _6296 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6301 = (_6292 != 1.0f) || (_6296 != 1.5f);\n    bool _6309;\n    if (!_6301)\n    {\n        _6309 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6309 = _6301;\n    }\n    if (_6309)\n    {\n        float _6317 = (_6296 - 1.0f) / (_6296 + 1.0f);\n        f0 = lerp(min((_6317 * _6317).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6292, s.albedo, metallic.xxx);\n        _11698 = lerp(_6292, 1.0f, metallic);\n        _11697 = true;\n    }\n    float _6344 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6344 > 0.0f)\n    {\n        float _6352 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11701 = _6344;\n        _11702 = _6352;\n        float _6359 = _6352 * _6352;\n        _11703 = _6359;\n        _11704 = _6359 * _6359;\n        float _6371 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11706 = _6371;\n        _11699 = 1.0f - (_6344 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6371, 0.0f, 1.0f), 5.0f))));\n        _11697 = true;\n    }\n    float3 _6390 = max(s.sheen_color, 0.0f.xxx);\n    float _6399 = max(_6390.x, max(_6390.y, _6390.z));\n    if (_6399 > 0.0f)\n    {\n        float _6407 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11707 = true;\n        _11708 = _6390;\n        _11709 = _6407;\n        _11710 = _6407 * _6407;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6407;\n        float _6424 = fa_sheen_albedo(param, param_1);\n        _11712 = _6424;\n        _11711 = 1.0f - min(_6399 * _6424, 1.0f);\n        _11697 = true;\n    }\n    _11700 = _11699 * _11711;\n    float _6443 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6443 != 0.0f)\n    {\n        float3 _6458 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6458;\n        if (dot(_6458, _6458) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6470 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6470.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6470.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6470.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6474 = t;\n        float3 _6475 = normalize(_6474);\n        t = _6475;\n        float3 _6500 = normalize((_6475 * cos(s.anisotropy_rotation)) + ((cross(n, _6475) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11714 = _6500;\n        _11715 = cross(n, _6500);\n        float _6510 = roughness * roughness;\n        float _6516 = lerp(_6510, 1.0f, _6443 * _6443);\n        bool _6518 = _6443 > 0.0f;\n        _11716 = _6518 ? _6516 : _6510;\n        _11717 = _6518 ? _6510 : _6516;\n        _11713 = _6443;\n        _11697 = true;\n    }\n    float _6535 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6535 > 0.0f)\n    {\n        float3 _6550 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6550;\n        if (dot(_6550, _6550) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6561 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6561.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6561.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6561.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6565 = t_1;\n        float3 _6566 = normalize(_6565);\n        t_1 = _6566;\n        float3 _6575 = cross(n, _6566) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11720 = normalize((t_1 * s.hair_flow.x) + (_6575 * s.hair_flow.y));\n        }\n        else\n        {\n            _11720 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6575 * sin(s.anisotropy_rotation)));\n        }\n        _11718 = true;\n        _11719 = _6535;\n        _11721 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11722 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11723 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11724 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6535;\n        _11697 = true;\n    }\n    FaLayers _11753 = { _11697, _11698, _11699, _11700, _11701, _11702, _11703, _11704, i.world_normal, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724 };\n    return _11753;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6098 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6101 = _6098.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6101 * _6101, exp2((-9.27999973297119140625f) * ndv)) * _6101) + _6098.y)) + _6098.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5679 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5686 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5693 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5699 = dot(bx.xyz, d);\n    float _5703 = dot(by.xyz, d);\n    float _5707 = dot(bz.xyz, d);\n    float _5713;\n    if (_5699 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5713 = (1.0f - _5679) / _5699;\n    }\n    else\n    {\n        float _5727;\n        if (_5699 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5727 = ((-1.0f) - _5679) / _5699;\n        }\n        else\n        {\n            _5727 = 1000000015047466219876688855040.0f;\n        }\n        _5713 = _5727;\n    }\n    float tx = _5713;\n    float _5744;\n    if (_5703 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5744 = (1.0f - _5686) / _5703;\n    }\n    else\n    {\n        float _5757;\n        if (_5703 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5757 = ((-1.0f) - _5686) / _5703;\n        }\n        else\n        {\n            _5757 = 1000000015047466219876688855040.0f;\n        }\n        _5744 = _5757;\n    }\n    float ty = _5744;\n    float _5773;\n    if (_5707 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5773 = (1.0f - _5693) / _5707;\n    }\n    else\n    {\n        float _5786;\n        if (_5707 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5786 = ((-1.0f) - _5693) / _5707;\n        }\n        else\n        {\n            _5786 = 1000000015047466219876688855040.0f;\n        }\n        _5773 = _5786;\n    }\n    float _5798 = tx;\n    float _5801 = (_5798 > 0.0f) ? _5798 : 1000000015047466219876688855040.0f;\n    tx = _5801;\n    float _5802 = ty;\n    float _5805 = (_5802 > 0.0f) ? _5802 : 1000000015047466219876688855040.0f;\n    ty = _5805;\n    float _5815 = min(_5801, min(_5805, (_5773 > 0.0f) ? _5773 : 1000000015047466219876688855040.0f));\n    if (_5815 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5831 = (fa_world_pos + (d * _5815)) - posw.xyz;\n    float3 _5836;\n    if (dot(_5831, _5831) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5836 = normalize(_5831);\n    }\n    else\n    {\n        _5836 = d;\n    }\n    return _5836;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5545;\n    if (lv == 0)\n    {\n        _5545 = 0.0f;\n    }\n    else\n    {\n        _5545 = res + 2.0f;\n    }\n    float _5555;\n    if (lv == 0)\n    {\n        _5555 = 0.0f;\n    }\n    else\n    {\n        _5555 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5545, _5555)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5601;\n    if (res > 64.5f)\n    {\n        _5601 = 5.0f;\n    }\n    else\n    {\n        _5601 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5616 = clamp(rough, 0.0f, 1.0f) * (_5601 - 1.0f);\n    int _5623 = int(min(floor(_5616), _5601 - 2.0f));\n    float _5628 = _5616 - float(_5623);\n    float3 param = d;\n    float2 _5632 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5623;\n    float2 param_4 = _5632;\n    float3 _5642 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5628 < 0.00200000009499490261077880859375f)\n    {\n        return _5642;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5623 + 1;\n    float2 param_8 = _5632;\n    return lerp(_5642, fa_probe_level(param_5, param_6, param_7, param_8), _5628.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_743_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5862 = (1.0f - _743_fa_rpa_tile.w) - _743_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5866 = _5862 > 0.0005000000237487256526947021484375f;\n    bool _5872;\n    if (_5866)\n    {\n        _5872 = _743_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5872 = _5866;\n    }\n    if (_5872)\n    {\n        float _5878 = rough * rough;\n        float _5907 = 0.60000002384185791015625f * _5878;\n        outc = lerp(lerp(_743_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_743_fa_env_horizon.xyz, _743_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5878)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5907, 0.0500000007450580596923828125f + _5907, d.y).xxx), ((_743_fa_env_sky.xyz + _743_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5878 * 0.60000002384185791015625f).xxx) * _5862;\n    }\n    float4 _5972;\n    float4 _5993;\n    float4 _6007;\n    float4 _6021;\n    float4 _6035;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _743_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5862;\n        bool _5962;\n        if (_5866)\n        {\n            _5962 = _743_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5962 = _5866;\n        }\n        bool run = _5962;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5972 = _743_fa_rpa_tile;\n            }\n            else\n            {\n                _5972 = _743_fa_rpb_tile;\n            }\n            origin = _5972.xy;\n            res = _5972.z;\n            wgt = _5972.w;\n            run = _5972.w > 0.0f;\n            if (t == 1)\n            {\n                _5993 = _743_fa_rpa_pos;\n            }\n            else\n            {\n                _5993 = _743_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6007 = _743_fa_rpa_bx;\n            }\n            else\n            {\n                _6007 = _743_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6021 = _743_fa_rpa_by;\n            }\n            else\n            {\n                _6021 = _743_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6035 = _743_fa_rpa_bz;\n            }\n            else\n            {\n                _6035 = _743_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5993;\n                float4 param_2 = _6007;\n                float4 param_3 = _6021;\n                float4 param_4 = _6035;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6654 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6654, _6654) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6654), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6682;\n            if (L.aniso >= 0.0f)\n            {\n                _6682 = L.b;\n            }\n            else\n            {\n                _6682 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6682, v), _6682), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6713 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6713.x) + (L.f90.xxx * _6713.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6783 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6783.x) + _6783.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6844 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6848 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6859 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6859;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6844;\n    float param_5 = _6848;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6844.xxx);\n    FaLayers _6876 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6876;\n    float3 param_8 = _6859;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6848;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7587 = fa_light_unshadowed(param, param_1);\n        float _7595 = dot(_7587.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7595 > bestPower)\n        {\n            bestPower = _7595;\n            best = n;\n        }\n    }\n    float3 lit = (_743_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7624 = fa_light(param_2, param_3);\n        float _7632;\n        if (dot(s.normal, _7624.direction) > 0.5f)\n        {\n            _7632 = 1.0f;\n        }\n        else\n        {\n            _7632 = _7638_dark;\n        }\n        lit += ((s.albedo * _7624.color) * _7632);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7638_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2419_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2419_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4703 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4706;\n            if (_4703 == 0)\n            {\n                _4706 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4714;\n                if (_4703 == 1)\n                {\n                    _4714 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4722;\n                    if (_4703 == 2)\n                    {\n                        _4722 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4730;\n                        if (_4703 == 3)\n                        {\n                            _4730 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4740 = (_4703 == 4).xxx;\n                            _4730 = float3(_4740.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4740.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4740.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4722 = _4730;\n                    }\n                    _4714 = _4722;\n                }\n                _4706 = _4714;\n            }\n            paint = lerp(_4706, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4762 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    float _4772 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4775 = _4762 > 0;\n    bool _4784;\n    if (_4775)\n    {\n        int param = _4762 - 1;\n        _4784 = _4772 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4784 = _4775;\n    }\n    if (_4784)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4788 = _4762 > 1;\n        bool _4795;\n        if (_4788)\n        {\n            _4795 = _4772 > _2419_fa_shadow_split.x;\n        }\n        else\n        {\n            _4795 = _4788;\n        }\n        if (_4795)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4799 = _4762 > 2;\n        bool _4806;\n        if (_4799)\n        {\n            _4806 = _4772 > _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            _4806 = _4799;\n        }\n        if (_4806)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4810 = _4762 > 3;\n        bool _4817;\n        if (_4810)\n        {\n            _4817 = _4772 > _2419_fa_shadow_split.z;\n        }\n        else\n        {\n            _4817 = _4810;\n        }\n        if (_4817)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_743_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10941 = int(fa_pv_info.x + 0.5f);\n    float3 _10945;\n    if (_10941 == 0)\n    {\n        _10945 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10952;\n        if (_10941 == 1)\n        {\n            _10952 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10962 = (_10941 == 2).xxx;\n            _10952 = float3(_10962.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10962.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10962.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10945 = _10952;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10945 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8117 = int2(frag) & int2(3, 3);\n    int _8120 = _8117.x;\n    int _8123 = _8117.y;\n    int _8124 = _8123 & 1;\n    int _8137 = _8123 >> 1;\n    return (float((4 * ((2 * ((_8120 & 1) ^ _8124)) + _8124)) + ((2 * ((_8120 >> 1) ^ _8137)) + _8137)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8160 = _743_fa_retro.z > 0.5f;\n    if (_8160)\n    {\n        float3 param = c;\n        float3 _8165 = fa_linear_to_srgb(param);\n        c = _8165;\n    }\n    float _8170 = exp2(_743_fa_retro.x) - 1.0f;\n    float _8175;\n    if (_743_fa_retro.y > 0.5f)\n    {\n        float _8185;\n        if (gl_FragCoord.x >= _743_fa_stereo_px.x)\n        {\n            _8185 = _743_fa_stereo_px.x;\n        }\n        else\n        {\n            _8185 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8185, 0.0f);\n        _8175 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8175 = 0.5f;\n    }\n    c = floor((c * _8170) + _8175.xxx) / _8170.xxx;\n    if (_8160)\n    {\n        float3 param_2 = c;\n        float3 _8215 = fa_srgb_to_linear(param_2);\n        c = _8215;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11468 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11468 = -_11468;\n    }\n    float2 param = fa_uv;\n    float2 _11017 = fa_retro_uv(param);\n    bool _11024 = _743_fa_stereo_px.x > 0.0f;\n    bool _11032;\n    if (_11024)\n    {\n        _11032 = gl_FragCoord.x >= _743_fa_stereo_px.x;\n    }\n    else\n    {\n        _11032 = _11024;\n    }\n    float4 _11033;\n    if (_11032)\n    {\n        _11033 = _743_fa_camera_pos_r;\n    }\n    else\n    {\n        _11033 = _743_fa_camera_pos;\n    }\n    float3 _11045 = normalize(_11033.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11481 = { fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing };\n    SurfaceInput param_2 = _11481;\n    Surface _11053 = fa_standard_surface(param_2);\n    float3 _11499 = _11053.albedo;\n    float _11500 = _11053.alpha;\n    float3 _11501 = _11053.normal;\n    float _11502 = _11053.metallic;\n    float _11503 = _11053.roughness;\n    float _11504 = _11053.occlusion;\n    float3 _11505 = _11053.emission;\n    float _11506 = _11053.clearcoat;\n    float _11507 = _11053.clearcoat_roughness;\n    float3 _11508 = _11053.sheen_color;\n    float _11509 = _11053.sheen_roughness;\n    float _11510 = _11053.anisotropy;\n    float _11511 = _11053.anisotropy_rotation;\n    float _11512 = _11053.specular;\n    float _11513 = _11053.ior;\n    float3 _11514 = _11053.specular_color;\n    float _11515 = _11053.transmission;\n    float _11516 = _11053.thickness;\n    float3 _11517 = _11053.attenuation_color;\n    float _11518 = _11053.attenuation_distance;\n    float _11519 = _11053.hair;\n    float _11520 = _11053.hair_shift;\n    float _11521 = _11053.hair_secondary_shift;\n    float3 _11522 = _11053.hair_secondary_color;\n    float _11523 = _11053.hair_wrap;\n    float2 _11524 = _11053.hair_flow;\n    SurfaceInput _11489 = { fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing };\n    SurfaceInput param_3 = _11489;\n    Surface param_4 = _11053;\n    surface(param_3, param_4);\n    _11499 = param_4.albedo;\n    _11500 = param_4.alpha;\n    _11501 = param_4.normal;\n    _11502 = param_4.metallic;\n    _11503 = param_4.roughness;\n    _11504 = param_4.occlusion;\n    _11505 = param_4.emission;\n    _11506 = param_4.clearcoat;\n    _11507 = param_4.clearcoat_roughness;\n    _11508 = param_4.sheen_color;\n    _11509 = param_4.sheen_roughness;\n    _11510 = param_4.anisotropy;\n    _11511 = param_4.anisotropy_rotation;\n    _11512 = param_4.specular;\n    _11513 = param_4.ior;\n    _11514 = param_4.specular_color;\n    _11515 = param_4.transmission;\n    _11516 = param_4.thickness;\n    _11517 = param_4.attenuation_color;\n    _11518 = param_4.attenuation_distance;\n    _11519 = param_4.hair;\n    _11520 = param_4.hair_shift;\n    _11521 = param_4.hair_secondary_shift;\n    _11522 = param_4.hair_secondary_color;\n    _11523 = param_4.hair_wrap;\n    _11524 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11468;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11499 = param_7;\n    _11501 = param_8;\n    if (_743_fa_emissive.w < 0.5f)\n    {\n        Surface _11630 = { _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509, _11510, _11511, _11512, _11513, _11514, _11515, _11516, _11517, _11518, _11519, _11520, _11521, _11522, _11523, _11524 };\n        Surface param_9 = _11630;\n        float3 param_10 = _11468;\n        fa_apply_weather(param_9, param_10);\n        _11499 = param_9.albedo;\n        _11500 = param_9.alpha;\n        _11501 = param_9.normal;\n        _11502 = param_9.metallic;\n        _11503 = param_9.roughness;\n        _11504 = param_9.occlusion;\n        _11505 = param_9.emission;\n        _11506 = param_9.clearcoat;\n        _11507 = param_9.clearcoat_roughness;\n        _11508 = param_9.sheen_color;\n        _11509 = param_9.sheen_roughness;\n        _11510 = param_9.anisotropy;\n        _11511 = param_9.anisotropy_rotation;\n        _11512 = param_9.specular;\n        _11513 = param_9.ior;\n        _11514 = param_9.specular_color;\n        _11515 = param_9.transmission;\n        _11516 = param_9.thickness;\n        _11517 = param_9.attenuation_color;\n        _11518 = param_9.attenuation_distance;\n        _11519 = param_9.hair;\n        _11520 = param_9.hair_shift;\n        _11521 = param_9.hair_secondary_shift;\n        _11522 = param_9.hair_secondary_color;\n        _11523 = param_9.hair_wrap;\n        _11524 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_743_fa_emissive.w > 0.5f)\n    {\n        result = _11499;\n    }\n    else\n    {\n        float3 _11104 = _11501;\n        float3 _11105 = normalize(_11104);\n        bool _11111 = _743_fa_pv.y > 0.5f;\n        bool _11117;\n        if (_11111)\n        {\n            _11117 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11117 = _11111;\n        }\n        if (_11117)\n        {\n            float3 param_11 = _11105;\n            float3 param_12 = _11045;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11501 = _11105;\n        SurfaceInput _11497 = { fa_world_pos, _11468, fa_world_tangent, _11017, fa_vertex_color, _11045, gl_FrontFacing };\n        SurfaceInput param_13 = _11497;\n        Surface _11683 = { _11499, _11500, _11105, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509, _11510, _11511, _11512, _11513, _11514, _11515, _11516, _11517, _11518, _11519, _11520, _11521, _11522, _11523, _11524 };\n        Surface param_14 = _11683;\n        float3 _11132 = lighting(param_13, param_14);\n        result = _11132;\n    }\n    float3 _11136 = result;\n    float3 _11137 = _11136 + _11505;\n    result = _11137;\n    float3 param_15 = _11137;\n    float3 param_16 = fa_world_pos;\n    float3 _11143 = fa_shadow_debug(param_15, param_16);\n    result = _11143;\n    float3 param_17 = _11143;\n    result = fa_pv_debug(param_17);\n    bool _11149 = _743_fa_fog.w > 0.0f;\n    bool _11156;\n    if (!_11149)\n    {\n        _11156 = _743_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11156 = _11149;\n    }\n    if (_11156)\n    {\n        bool _11172;\n        if (_11024)\n        {\n            _11172 = gl_FragCoord.x >= _743_fa_stereo_px.x;\n        }\n        else\n        {\n            _11172 = _11024;\n        }\n        float4 _11173;\n        if (_11172)\n        {\n            _11173 = _743_fa_camera_pos_r;\n        }\n        else\n        {\n            _11173 = _743_fa_camera_pos;\n        }\n        float3 _11183 = fa_world_pos - _11173.xyz;\n        float _11189 = dot(_11183, _743_fa_fog_c.xyz);\n        bool _11193 = _743_fa_fog_c.w > 0.5f;\n        float _11194;\n        if (_11193)\n        {\n            _11194 = _11189;\n        }\n        else\n        {\n            _11194 = length(_11183);\n        }\n        float _11206 = _11194 - _743_fa_fog_b.x;\n        if (_11206 > 0.0f)\n        {\n            float _11215 = _743_fa_fog.w * _11206;\n            float tau = _11215 * _11215;\n            if (_743_fa_fog_b.y > 0.0f)\n            {\n                float _11231;\n                if (_11193)\n                {\n                    _11231 = fa_world_pos.y - (_743_fa_fog_c.y * _11189);\n                }\n                else\n                {\n                    bool _11251;\n                    if (_11024)\n                    {\n                        _11251 = gl_FragCoord.x >= _743_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11251 = _11024;\n                    }\n                    float4 _11252;\n                    if (_11251)\n                    {\n                        _11252 = _743_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11252 = _743_fa_camera_pos;\n                    }\n                    _11231 = _11252.y;\n                }\n                float _11271 = lerp(_11231, fa_world_pos.y, clamp(_743_fa_fog_b.x / _11194, 0.0f, 1.0f));\n                float _11275 = fa_world_pos.y - _11271;\n                float _11280 = _11271 - _743_fa_fog_b.z;\n                float _11285 = fa_world_pos.y - _743_fa_fog_b.z;\n                bool _11288 = _11280 <= 0.0f;\n                bool _11289 = !_11288;\n                bool _11295;\n                if (_11289)\n                {\n                    _11295 = _743_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11295 = _11288;\n                }\n                float _11296;\n                if (_11295)\n                {\n                    _11296 = _743_fa_fog_b.y;\n                }\n                else\n                {\n                    _11296 = _743_fa_fog_b.y * exp(-min(_743_fa_fog_b.w * _11280, 80.0f));\n                }\n                bool _11323;\n                if (_11289)\n                {\n                    _11323 = _743_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11323 = _11288;\n                }\n                float _11324;\n                if (_11323)\n                {\n                    _11324 = _743_fa_fog_b.y * _11280;\n                }\n                else\n                {\n                    _11324 = (_743_fa_fog_b.y * (1.0f - exp(-min(_743_fa_fog_b.w * _11280, 80.0f)))) / _743_fa_fog_b.w;\n                }\n                bool _11349 = _11285 <= 0.0f;\n                bool _11356;\n                if (!_11349)\n                {\n                    _11356 = _743_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11356 = _11349;\n                }\n                float _11357;\n                if (_11356)\n                {\n                    _11357 = _743_fa_fog_b.y * _11285;\n                }\n                else\n                {\n                    _11357 = (_743_fa_fog_b.y * (1.0f - exp(-min(_743_fa_fog_b.w * _11285, 80.0f)))) / _743_fa_fog_b.w;\n                }\n                float _11384;\n                if (abs(_11275) < 0.001000000047497451305389404296875f)\n                {\n                    _11384 = _11296;\n                }\n                else\n                {\n                    _11384 = (_11357 - _11324) / _11275;\n                }\n                tau += (_11206 * max(_11384, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_743_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11194 - _743_fa_retro_b.x) / max(_743_fa_retro_b.y - _743_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _743_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_743_fa_retro.x > 0.0f)\n    {\n        float3 param_18 = result;\n        float3 _11454 = fa_retro_depth(param_18);\n        result = _11454;\n    }\n    fa_frag_color = float4(result, _11500);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_743",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_743",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_743",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_743",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7638",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _653_fa_camera_pos : packoffset(c0);\n    float4 _653_fa_ambient : packoffset(c1);\n    float4 _653_fa_base_color : packoffset(c2);\n    float4 _653_fa_emissive : packoffset(c3);\n    float4 _653_fa_model_emissive : packoffset(c4);\n    float4 _653_fa_pbr : packoffset(c5);\n    float4 _653_fa_maps : packoffset(c6);\n    float4 _653_fa_fog : packoffset(c7);\n    float4 _653_fa_fog_b : packoffset(c8);\n    float4 _653_fa_fog_c : packoffset(c9);\n    float4 _653_fa_counts : packoffset(c10);\n    float4 _653_fa_env_sky : packoffset(c11);\n    float4 _653_fa_env_horizon : packoffset(c12);\n    float4 _653_fa_time : packoffset(c13);\n    float4 _653_fa_cl_vpx : packoffset(c14);\n    float4 _653_fa_cl_vpy : packoffset(c15);\n    float4 _653_fa_cl_vpw : packoffset(c16);\n    float4 _653_fa_cl_fwd : packoffset(c17);\n    float4 _653_fa_cl_grid : packoffset(c18);\n    float4 _653_fa_cl_info : packoffset(c19);\n    float4 _653_fa_layers_a : packoffset(c20);\n    float4 _653_fa_layers_b : packoffset(c21);\n    float4 _653_fa_layers_c : packoffset(c22);\n    float4 _653_fa_layers_d : packoffset(c23);\n    float4 _653_fa_ct_a : packoffset(c24);\n    float4 _653_fa_ct_b : packoffset(c25);\n    float4 _653_fa_ct_vpx : packoffset(c26);\n    float4 _653_fa_ct_vpy : packoffset(c27);\n    float4 _653_fa_ct_vpw : packoffset(c28);\n    float4 _653_fa_ct_fwd : packoffset(c29);\n    float4 _653_fa_tr_a : packoffset(c30);\n    float4 _653_fa_tr_b : packoffset(c31);\n    float4 _653_fa_probe_sh[9] : packoffset(c32);\n    float4 _653_fa_atlas : packoffset(c41);\n    float4 _653_fa_rpa_tile : packoffset(c42);\n    float4 _653_fa_rpa_pos : packoffset(c43);\n    float4 _653_fa_rpa_bx : packoffset(c44);\n    float4 _653_fa_rpa_by : packoffset(c45);\n    float4 _653_fa_rpa_bz : packoffset(c46);\n    float4 _653_fa_rpb_tile : packoffset(c47);\n    float4 _653_fa_rpb_pos : packoffset(c48);\n    float4 _653_fa_rpb_bx : packoffset(c49);\n    float4 _653_fa_rpb_by : packoffset(c50);\n    float4 _653_fa_rpb_bz : packoffset(c51);\n    float4 _653_fa_gi : packoffset(c52);\n    float4 _653_fa_gi_px : packoffset(c53);\n    float4 _653_fa_pv : packoffset(c54);\n    float4 _653_fa_retro : packoffset(c55);\n    float4 _653_fa_retro_b : packoffset(c56);\n    float4 _653_fa_layers_e : packoffset(c57);\n    float4 _653_fa_layers_f : packoffset(c58);\n    float4 _653_fa_leaf_a : packoffset(c59);\n    float4 _653_fa_leaf_b : packoffset(c60);\n    float4 _653_fa_weather : packoffset(c61);\n    float4 _653_fa_weather2 : packoffset(c62);\n    float4 _653_fa_vt[5] : packoffset(c63);\n    float4 _653_fa_weather3 : packoffset(c68);\n    float4 _653_fa_weather4 : packoffset(c69);\n    float4 _653_fa_camera_pos_r : packoffset(c70);\n    float4 _653_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _659;\n    if (_653_fa_retro_b.z > 0.5f)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0f)\n    {\n        _200 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    float4 _219 = fa_vt_texel(param);\n    float2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    float2 _243 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _246 = frac(uv);\n    float2 _261 = min(floor((_246 * _243) * 0.0078125f.xx), ceil(_243 * 0.0078125f.xx) - 1.0f.xx);\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    float4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0f, 0.0f);\n    float _329 = floor(_324 * 0.000244140625f);\n    float _334 = _324 - (_329 * 4096.0f);\n    float _339 = floor(_334 * 0.015625f);\n    float2 _355 = max(floor(info.yz * exp2(-_329)), 1.0f.xx);\n    return float4((((float2(_334 - (_339 * 64.0f), _339) * 136.0f) + 4.0f.xx) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _355 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _412 = dx * info.yz;\n    float2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _458 = clamp((0.5f * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0f, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _488 = dx * tap.zw;\n    float2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0f)\n    {\n        _505 = 4.0f / _501;\n    }\n    else\n    {\n        _505 = 1.0f;\n    }\n    return float4(_488 * _505, _493 * _505);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _547 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _553 = min(_547, 128.0f.xx - _547);\n    float3 _568 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _578 = (min(_553.x, _553.y) < 2.0f).xxx;\n    return float4(float3(_578.x ? 0.0f.xxx.x : _568.x, _578.y ? 0.0f.xxx.y : _568.y, _578.z ? 0.0f.xxx.z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _686 = ddx(i.uv);\n    float2 _690 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_653_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _653_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _686;\n        float2 param_3 = _690;\n        float param_4 = _653_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _686;\n        float2 param_9 = _690;\n        float4 param_10 = param_5;\n        float param_11 = _653_fa_vt[0].w;\n        float4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _686;\n        float2 param_13 = _690;\n        float4 param_14 = param_6;\n        float param_15 = _653_fa_vt[0].w;\n        float4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _732.xy, _732.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _743.xy, _743.zw), param_7.xxxx);\n        if (_653_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _653_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_19 = _653_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _802 = fa_tex_fix(param_21, param_22);\n    float4 _1956 = base_t;\n    _1956.x = _802.x;\n    _1956.y = _802.y;\n    _1956.z = _802.z;\n    base_t = _1956;\n    float4 _817 = (_1956 * _653_fa_base_color) * i.vertex_color;\n    float3 _1888 = i.world_normal;\n    float2 _1911 = 0.0f.xx;\n    if (_653_fa_maps.z > 0.5f)\n    {\n        float2 _839 = ddx(i.uv);\n        float2 _843 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_653_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _653_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _839;\n            float2 param_26 = _843;\n            float param_27 = _653_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _839;\n            float2 param_32 = _843;\n            float4 param_33 = param_28;\n            float param_34 = _653_fa_vt[1].w;\n            float4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _839;\n            float2 param_36 = _843;\n            float4 param_37 = param_29;\n            float param_38 = _653_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _882.xy, _882.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _893.xy, _893.zw), param_30.xxxx);\n            if (_653_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _653_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n        }\n        float param_42 = _653_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _952 = fa_tex_fix(param_44, param_45);\n        float3 m = (_952 * 2.0f) - 1.0f.xxx;\n        bool _959 = _653_fa_layers_f.w > 0.5f;\n        bool _966;\n        if (_959)\n        {\n            _966 = _653_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1911 = m.xy;\n        }\n        else\n        {\n            float3 _975 = m;\n            float2 _977 = _975.xy * _653_fa_maps.x;\n            float3 _1965 = _975;\n            _1965.x = _977.x;\n            _1965.y = _977.y;\n            m = _1965;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1965;\n            _1888 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _991 = ddx(i.uv);\n    float2 _995 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_653_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _653_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _991;\n        float2 param_51 = _995;\n        float param_52 = _653_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _991;\n        float2 param_57 = _995;\n        float4 param_58 = param_53;\n        float param_59 = _653_fa_vt[2].w;\n        float4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _991;\n        float2 param_61 = _995;\n        float4 param_62 = param_54;\n        float param_63 = _653_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1034.xy, _1034.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1045.xy, _1045.zw), param_55.xxxx);\n        if (_653_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _653_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_67 = _653_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1103 = fa_tex_fix(param_69, param_70);\n    float4 _1969 = mrt;\n    _1969.x = _1103.x;\n    _1969.y = _1103.y;\n    _1969.z = _1103.z;\n    mrt = _1969;\n    float2 _1129 = ddx(i.uv);\n    float2 _1133 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_653_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _653_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1129;\n        float2 param_74 = _1133;\n        float param_75 = _653_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1129;\n        float2 param_80 = _1133;\n        float4 param_81 = param_76;\n        float param_82 = _653_fa_vt[3].w;\n        float4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1129;\n        float2 param_84 = _1133;\n        float4 param_85 = param_77;\n        float param_86 = _653_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1172.xy, _1172.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1183.xy, _1183.zw), param_78.xxxx);\n        if (_653_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _653_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_90 = _653_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1243 = fa_tex_fix(param_92, param_93);\n    float2 _1255 = ddx(i.uv);\n    float2 _1259 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_653_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _653_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1255;\n        float2 param_97 = _1259;\n        float param_98 = _653_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1255;\n        float2 param_103 = _1259;\n        float4 param_104 = param_99;\n        float param_105 = _653_fa_vt[4].w;\n        float4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1255;\n        float2 param_107 = _1259;\n        float4 param_108 = param_100;\n        float param_109 = _653_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1298.xy, _1298.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1309.xy, _1309.zw), param_101.xxxx);\n        if (_653_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _653_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_113 = _653_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1373 = fa_tex_fix(param_115, param_116);\n    float _1893 = _653_fa_layers_a.x;\n    float _1894 = _653_fa_layers_a.y;\n    float _1897 = _653_fa_layers_a.z;\n    float _1896 = _653_fa_layers_b.w;\n    float _1899 = _653_fa_layers_c.x;\n    if (_653_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_653_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1893 *= _1243.y;\n            _1894 *= _1243.z;\n            _1896 *= occ_t.w;\n        }\n        if (_653_fa_layers_c.z > 1.5f)\n        {\n            _1897 *= mrt.x;\n            _1899 *= mrt.w;\n        }\n    }\n    Surface _1938 = { _817.xyz, _817.w, _1888, clamp(_653_fa_pbr.x * _1103.z, 0.0f, 1.0f), clamp(_653_fa_pbr.y * _1103.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_653_fa_maps.y * (_1243.x - 1.0f)), _653_fa_emissive.xyz + (_653_fa_model_emissive.xyz * _1373), _1893, _1894, _653_fa_layers_b.xyz, _1896, _1897, _653_fa_layers_a.w, _1899, _653_fa_layers_c.y, _653_fa_layers_d.xyz, _653_fa_tr_a.x, _653_fa_tr_a.y, _653_fa_tr_b.xyz, _653_fa_tr_a.z, _653_fa_layers_e.x, _653_fa_layers_e.y, _653_fa_layers_e.z, _653_fa_layers_f.xyz, _653_fa_layers_e.w, _1911 };\n    return _1938;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1759 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1759 = -_1759;\n    }\n    float2 param = fa_uv;\n    float2 _1541 = fa_retro_uv(param);\n    bool _1549 = _653_fa_stereo_px.x > 0.0f;\n    bool _1557;\n    if (_1549)\n    {\n        _1557 = gl_FragCoord.x >= _653_fa_stereo_px.x;\n    }\n    else\n    {\n        _1557 = _1549;\n    }\n    float4 _1558;\n    if (_1557)\n    {\n        _1558 = _653_fa_camera_pos_r;\n    }\n    else\n    {\n        _1558 = _653_fa_camera_pos;\n    }\n    float3 _1571 = normalize(_1558.xyz - fa_world_pos);\n    SurfaceInput _1772 = { fa_world_pos, _1759, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing };\n    SurfaceInput param_1 = _1772;\n    SurfaceInput _1780 = { fa_world_pos, _1759, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing };\n    SurfaceInput param_2 = _1780;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1586 = normalize(param_3.normal);\n    float3 _1601 = normalize(float3(dot(fa_pre_r0, _1586), dot(fa_pre_r1, _1586), dot(fa_pre_r2, _1586)));\n    float _1613 = _1601.z;\n    float2 e = _1601.xy / ((abs(_1601.x) + abs(_1601.y)) + abs(_1613)).xx;\n    if (_1613 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1656 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1663;\n    if (_1656)\n    {\n        _1663 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
