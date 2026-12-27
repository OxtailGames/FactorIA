{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "2d01da40cd2c9fc7f3dc66668b994ec1dac2aee589e74b3bc8c809f65e18e567",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6031[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _9920 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _648_fa_camera_pos : packoffset(c0);\n    float4 _648_fa_ambient : packoffset(c1);\n    float4 _648_fa_base_color : packoffset(c2);\n    float4 _648_fa_emissive : packoffset(c3);\n    float4 _648_fa_model_emissive : packoffset(c4);\n    float4 _648_fa_pbr : packoffset(c5);\n    float4 _648_fa_maps : packoffset(c6);\n    float4 _648_fa_fog : packoffset(c7);\n    float4 _648_fa_fog_b : packoffset(c8);\n    float4 _648_fa_fog_c : packoffset(c9);\n    float4 _648_fa_counts : packoffset(c10);\n    float4 _648_fa_env_sky : packoffset(c11);\n    float4 _648_fa_env_horizon : packoffset(c12);\n    float4 _648_fa_time : packoffset(c13);\n    float4 _648_fa_cl_vpx : packoffset(c14);\n    float4 _648_fa_cl_vpy : packoffset(c15);\n    float4 _648_fa_cl_vpw : packoffset(c16);\n    float4 _648_fa_cl_fwd : packoffset(c17);\n    float4 _648_fa_cl_grid : packoffset(c18);\n    float4 _648_fa_cl_info : packoffset(c19);\n    float4 _648_fa_layers_a : packoffset(c20);\n    float4 _648_fa_layers_b : packoffset(c21);\n    float4 _648_fa_layers_c : packoffset(c22);\n    float4 _648_fa_layers_d : packoffset(c23);\n    float4 _648_fa_ct_a : packoffset(c24);\n    float4 _648_fa_ct_b : packoffset(c25);\n    float4 _648_fa_ct_vpx : packoffset(c26);\n    float4 _648_fa_ct_vpy : packoffset(c27);\n    float4 _648_fa_ct_vpw : packoffset(c28);\n    float4 _648_fa_ct_fwd : packoffset(c29);\n    float4 _648_fa_tr_a : packoffset(c30);\n    float4 _648_fa_tr_b : packoffset(c31);\n    float4 _648_fa_probe_sh[9] : packoffset(c32);\n    float4 _648_fa_atlas : packoffset(c41);\n    float4 _648_fa_rpa_tile : packoffset(c42);\n    float4 _648_fa_rpa_pos : packoffset(c43);\n    float4 _648_fa_rpa_bx : packoffset(c44);\n    float4 _648_fa_rpa_by : packoffset(c45);\n    float4 _648_fa_rpa_bz : packoffset(c46);\n    float4 _648_fa_rpb_tile : packoffset(c47);\n    float4 _648_fa_rpb_pos : packoffset(c48);\n    float4 _648_fa_rpb_bx : packoffset(c49);\n    float4 _648_fa_rpb_by : packoffset(c50);\n    float4 _648_fa_rpb_bz : packoffset(c51);\n    float4 _648_fa_gi : packoffset(c52);\n    float4 _648_fa_gi_px : packoffset(c53);\n    float4 _648_fa_retro : packoffset(c54);\n    float4 _648_fa_retro_b : packoffset(c55);\n    float4 _648_fa_layers_e : packoffset(c56);\n    float4 _648_fa_layers_f : packoffset(c57);\n    float4 _648_fa_leaf_a : packoffset(c58);\n    float4 _648_fa_leaf_b : packoffset(c59);\n    float4 _648_fa_weather : packoffset(c60);\n    float4 _648_fa_weather2 : packoffset(c61);\n    float4 _648_fa_weather3 : packoffset(c62);\n    float4 _648_fa_weather4 : packoffset(c63);\n    float4 _648_fa_camera_pos_r : packoffset(c64);\n    float4 _648_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2328_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2328_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2328_fa_shadow_info[4] : packoffset(c20);\n    float4 _2328_fa_shadow_split : packoffset(c24);\n    float4 _2328_fa_shadow_cfg : packoffset(c25);\n    float4 _2328_fa_shadow_bias : packoffset(c26);\n    float4 _2328_fa_shadow_eye : packoffset(c27);\n    float4 _2328_fa_shadow_fwd : packoffset(c28);\n    float4 _2328_fa_shadow_lcfg : packoffset(c29);\n    float4 _2328_fa_vsm_win[12] : packoffset(c30);\n    float4 _2328_fa_vsm_ax : packoffset(c42);\n    float4 _2328_fa_vsm_ay : packoffset(c43);\n    float4 _2328_fa_vsm_az : packoffset(c44);\n    float4 _2328_fa_vsm_sel : packoffset(c45);\n    float4 _2328_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7450_dark : packoffset(c0);\n    float _7450_fa_pad0 : packoffset(c0.y);\n    float _7450_fa_pad1 : packoffset(c0.z);\n    float _7450_fa_pad2 : packoffset(c0.w);\n    float _7450_skyAmount : packoffset(c1);\n    float _7450_fa_pad3 : packoffset(c1.y);\n    float _7450_fa_pad4 : packoffset(c1.z);\n    float _7450_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7527;\n    if (_648_fa_retro_b.z > 0.5f)\n    {\n        _7527 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7527 = uv;\n    }\n    return _7527;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1590 = _648_fa_cl_info.x < 0.0f;\n    bool _1597;\n    if (!_1590)\n    {\n        _1597 = _648_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1597 = _1590;\n    }\n    bool _1605;\n    if (!_1597)\n    {\n        _1605 = _648_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1605 = _1597;\n    }\n    bool _1612;\n    if (!_1605)\n    {\n        _1612 = _648_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1612 = _1605;\n    }\n    bool _1619;\n    if (!_1612)\n    {\n        _1619 = _648_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1619 = _1612;\n    }\n    if (_1619)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1629 = float4(world_pos, 1.0f);\n    float _1635 = dot(_648_fa_cl_vpw, _1629);\n    if (!(_1635 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1657 = float2(dot(_648_fa_cl_vpx, _1629), dot(_648_fa_cl_vpy, _1629)) / _1635.xx;\n    int _1661 = int(_648_fa_cl_grid.x);\n    int _1665 = int(_648_fa_cl_grid.y);\n    int param = (int(_648_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_648_fa_cl_fwd.xyz, world_pos) + _648_fa_cl_fwd.w, _648_fa_cl_grid.w) / _648_fa_cl_grid.w) * _648_fa_cl_grid.z)), 0, int(_648_fa_cl_info.y) - 1) * _1665) + clamp(int(floor(((_1657.y * 0.5f) + 0.5f) * _648_fa_cl_grid.y)), 0, _1665 - 1)) * _1661)) + clamp(int(floor(((_1657.x * 0.5f) + 0.5f) * _648_fa_cl_grid.x)), 0, _1661 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1741 = fa_cluster_texel(param);\n    return int2(int(_1741.x), int(_1741.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7059 = dot(_648_fa_ct_fwd.xyz, world_pos) + _648_fa_ct_fwd.w;\n    float _7062 = fwidth(_7059);\n    bool _7065 = _648_fa_ct_b.y > 0.5f;\n    bool _7072;\n    if (!_7065)\n    {\n        _7072 = _648_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7072 = _7065;\n    }\n    if (_7072)\n    {\n        fa_rt_slope = min(1.5f * _7062, 0.100000001490116119384765625f * _7059);\n    }\n    fa_cl_ndir = int(_648_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7087 = fa_cluster_lookup(param);\n    fa_cl_slot = _7087.x;\n    fa_cl_local = _7087.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7511 = fa_linear_to_srgb(param);\n        c = _7511;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7519 = fa_srgb_to_linear(param_1);\n            c = _7519;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _454;\n    if (i.front_facing)\n    {\n        _454 = i.world_normal;\n    }\n    else\n    {\n        _454 = -i.world_normal;\n    }\n    float3 _478 = normalize(i.world_tangent.xyz - (_454 * dot(_454, i.world_tangent.xyz)));\n    float3 _506 = normalize(((_478 * m.x) + ((cross(_454, _478) * i.world_tangent.w) * m.y)) + (_454 * m.z));\n    float3 _509;\n    if (i.front_facing)\n    {\n        _509 = _506;\n    }\n    else\n    {\n        _509 = -_506;\n    }\n    return _509;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _648_fa_env_horizon.w);\n    float param = _648_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7673 = fa_tex_fix(param_2, param_3);\n    float4 _9851 = base_t;\n    _9851.x = _7673.x;\n    _9851.y = _7673.y;\n    _9851.z = _7673.z;\n    base_t = _9851;\n    float4 _7687 = (_9851 * _648_fa_base_color) * i.vertex_color;\n    float3 _9557 = i.world_normal;\n    float2 _9580 = 0.0f.xx;\n    if (_648_fa_maps.z > 0.5f)\n    {\n        float param_4 = _648_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _648_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7722 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7722 * 2.0f) - 1.0f.xxx;\n        bool _7729 = _648_fa_layers_f.w > 0.5f;\n        bool _7736;\n        if (_7729)\n        {\n            _7736 = _648_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7736 = _7729;\n        }\n        if (_7736)\n        {\n            _9580 = m.xy;\n        }\n        else\n        {\n            float3 _7745 = m;\n            float2 _7747 = _7745.xy * _648_fa_maps.x;\n            float3 _9859 = _7745;\n            _9859.x = _7747.x;\n            _9859.y = _7747.y;\n            m = _9859;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9859;\n            _9557 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _648_fa_env_horizon.w);\n    float param_10 = _648_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7777 = fa_tex_fix(param_12, param_13);\n    float4 _9862 = mrt;\n    _9862.x = _7777.x;\n    _9862.y = _7777.y;\n    _9862.z = _7777.z;\n    mrt = _9862;\n    float4 _7807 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _648_fa_env_horizon.w);\n    float param_14 = _648_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7807.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7818 = fa_tex_fix(param_16, param_17);\n    float param_18 = _648_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _648_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7850 = fa_tex_fix(param_20, param_21);\n    float _9562 = _648_fa_layers_a.x;\n    float _9563 = _648_fa_layers_a.y;\n    float _9566 = _648_fa_layers_a.z;\n    float _9565 = _648_fa_layers_b.w;\n    float _9568 = _648_fa_layers_c.x;\n    if (_648_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_648_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9562 *= _7818.y;\n            _9563 *= _7818.z;\n            _9565 *= _7807.w;\n        }\n        if (_648_fa_layers_c.z > 1.5f)\n        {\n            _9566 *= mrt.x;\n            _9568 *= mrt.w;\n        }\n    }\n    Surface _9607 = { _7687.xyz, _7687.w, _9557, clamp(_648_fa_pbr.x * _7777.z, 0.0f, 1.0f), clamp(_648_fa_pbr.y * _7777.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_648_fa_maps.y * (_7818.x - 1.0f)), _648_fa_emissive.xyz + (_648_fa_model_emissive.xyz * _7850), _9562, _9563, _648_fa_layers_b.xyz, _9565, _9566, _648_fa_layers_a.w, _9568, _648_fa_layers_c.y, _648_fa_layers_d.xyz, _648_fa_tr_a.x, _648_fa_tr_a.y, _648_fa_tr_b.xyz, _648_fa_tr_a.z, _648_fa_layers_e.x, _648_fa_layers_e.y, _648_fa_layers_e.z, _648_fa_layers_f.xyz, _648_fa_layers_e.w, _9580 };\n    return _9607;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1821 = rect.zw - rect.xy;\n    float2 _1825 = _1821 * atlas;\n    float2 _1829 = ddx * _1825;\n    float2 _1833 = ddy * _1825;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1821), clamp(0.5f * log2(max(max(dot(_1829, _1829), dot(_1833, _1833)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1866 = _648_fa_counts.y < 0.5f;\n    bool _1873;\n    if (!_1866)\n    {\n        _1873 = _648_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1873 = _1866;\n    }\n    if (_1873)\n    {\n        return;\n    }\n    float3 _1879 = ddx(world_pos);\n    float3 _1882 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1886 = fa_cluster_texel(param);\n    int _1890 = int(_1886.w);\n    if (_1890 < 1)\n    {\n        return;\n    }\n    int _1900 = int(_648_fa_counts.y + 0.5f);\n    int param_1 = _1900;\n    float4 _1904 = fa_light_texel(param_1);\n    float2 _1907 = _1904.yz;\n    int _1911 = int(_1904.w);\n    int param_2 = _1900 + 1;\n    float4 _1916 = fa_light_texel(param_2);\n    float _1917 = _1916.x;\n    int _1923 = int(_648_fa_counts.w + 0.5f) - 1;\n    int _1927 = int(_1886.z);\n    float3 _2192;\n    for (int k = 0; k < _1890; k++)\n    {\n        int _1940 = _1927 + k;\n        int param_3 = _1911 + (_1940 >> 2);\n        int _1957 = (_1900 + 2) + (int(fa_light_texel(param_3)[_1940 & 3]) * 7);\n        int param_4 = _1957 + 6;\n        float4 _1962 = fa_light_texel(param_4);\n        if (((int(_1962.w + 0.5f) >> _1923) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1957;\n        float4 _1977 = fa_light_texel(param_5);\n        int param_6 = _1957 + 1;\n        float4 _1982 = fa_light_texel(param_6);\n        int param_7 = _1957 + 2;\n        float4 _1987 = fa_light_texel(param_7);\n        float3 _1990 = _1977.xyz;\n        float _1995 = dot(_1990, world_pos) + _1977.w;\n        float3 _1997 = _1982.xyz;\n        float _2002 = dot(_1997, world_pos) + _1982.w;\n        float3 _2004 = _1987.xyz;\n        float _2009 = dot(_2004, world_pos) + _1987.w;\n        bool _2014 = abs(_1995) > 0.5f;\n        bool _2022;\n        if (!_2014)\n        {\n            _2022 = abs(_2002) > 0.5f;\n        }\n        else\n        {\n            _2022 = _2014;\n        }\n        bool _2030;\n        if (!_2022)\n        {\n            _2030 = abs(_2009) > 0.5f;\n        }\n        else\n        {\n            _2030 = _2022;\n        }\n        if (_2030)\n        {\n            continue;\n        }\n        float _2045 = clamp(dot(geo_normal, normalize(_2004)) * _1962.z, 0.0f, 1.0f);\n        if (_2045 <= 0.0f)\n        {\n            continue;\n        }\n        float _2065 = (clamp((0.5f - abs(_2009)) * 10.0f, 0.0f, 1.0f) * _2045) * _1962.x;\n        float2 _2073 = float2(_1995 + 0.5f, 0.5f - _2002);\n        float2 _2083 = float2(dot(_1990, _1879), dot(_1997, _1879));\n        float2 _2093 = float2(dot(_1990, _1882), dot(_1997, _1882));\n        int param_8 = _1957 + 5;\n        float4 _2098 = fa_light_texel(param_8);\n        int param_9 = _1957 + 3;\n        float4 _2103 = fa_light_texel(param_9);\n        int param_10 = _1957 + 4;\n        float4 _2108 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2098.xyz;\n        bool _2118 = _2103.z > _2103.x;\n        if (_2118)\n        {\n            float4 param_11 = _2103;\n            float2 param_12 = _2073;\n            float2 param_13 = _1907;\n            float2 param_14 = _2083;\n            float2 param_15 = _2093;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1917 > 0.5f) && (_1917 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2144 = fa_dc_to_linear(param_16);\n                float4 _9658 = tx;\n                _9658.x = _2144.x;\n                _9658.y = _2144.y;\n                _9658.z = _2144.z;\n                tx = _9658;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2065 * tex_a) * _2098.w, 0.0f, 1.0f).xxx);\n        if (_2108.z > _2108.x)\n        {\n            float4 param_17 = _2108;\n            float2 param_18 = _2073;\n            float2 param_19 = _1907;\n            float2 param_20 = _2083;\n            float2 param_21 = _2093;\n            float4 _2188 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1917 > 1.5f)\n            {\n                float3 param_22 = _2188.xyz;\n                float3 _2198 = fa_dc_to_srgb(param_22);\n                _2192 = _2198;\n            }\n            else\n            {\n                _2192 = _2188.xyz;\n            }\n            float3 _2207 = (_2192 * 2.0f) - 1.0f.xxx;\n            float2 _2212 = _2207.xy * _1962.y;\n            float3 _2234 = (normalize(_1990) * _2212.x) + (normalize(_1997) * _2212.y);\n            float3 _2237 = normalize(normal);\n            normal = normalize(lerp(_2237, normalize((_2237 * max(_2207.z, 0.0500000007450580596923828125f)) + (_2234 - (_2237 * dot(_2237, _2234)))), clamp(_2065 * (_2118 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8181 = ix < org.x;\n    bool _8190;\n    if (!_8181)\n    {\n        _8190 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8190 = _8181;\n    }\n    bool _8198;\n    if (!_8190)\n    {\n        _8198 = iz < org.y;\n    }\n    else\n    {\n        _8198 = _8190;\n    }\n    bool _8207;\n    if (!_8198)\n    {\n        _8207 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8207 = _8198;\n    }\n    if (_8207)\n    {\n        return 0.0f;\n    }\n    int _8217 = ((ix & 31) * 32) + (iz & 31);\n    int _8222 = base + (_8217 >> 2);\n    float4 _8233 = fa_light_tex.Load(int3(int2(_8222 & 1023, _8222 >> 10), 0));\n    int _8236 = _8217 & 3;\n    float _8240;\n    if (_8236 == 0)\n    {\n        _8240 = _8233.x;\n    }\n    else\n    {\n        float _8248;\n        if (_8236 == 1)\n        {\n            _8248 = _8233.y;\n        }\n        else\n        {\n            float _8256;\n            if (_8236 == 2)\n            {\n                _8256 = _8233.z;\n            }\n            else\n            {\n                _8256 = _8233.w;\n            }\n            _8248 = _8256;\n        }\n        _8240 = _8248;\n    }\n    return float(y < (_8240 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_648_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8286 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8291 = _8286.xz - 0.5f.xx;\n    float2 _8294 = floor(_8291);\n    float2 _8298 = _8291 - _8294;\n    int _8302 = int(_8294.x);\n    int _8306 = int(_8294.y);\n    int _8310 = int(_648_fa_weather3.x);\n    int2 _8318 = int2(int(_648_fa_weather3.y), int(_648_fa_weather3.z));\n    int param = _8302;\n    int param_1 = _8306;\n    float _8326 = _8286.y;\n    float param_2 = _8326;\n    int param_3 = _8310;\n    int2 param_4 = _8318;\n    int _8334 = _8302 + 1;\n    int param_5 = _8334;\n    int param_6 = _8306;\n    float param_7 = _8326;\n    int param_8 = _8310;\n    int2 param_9 = _8318;\n    int _8348 = _8306 + 1;\n    int param_10 = _8302;\n    int param_11 = _8348;\n    float param_12 = _8326;\n    int param_13 = _8310;\n    int2 param_14 = _8318;\n    int param_15 = _8334;\n    int param_16 = _8348;\n    float param_17 = _8326;\n    int param_18 = _8310;\n    int2 param_19 = _8318;\n    float _8378 = _8298.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8378), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8378), _8298.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _648_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7968 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7978 = _7968 + dot(_7968, _7968.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7978.x + _7978.y) * _7978.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7992 = floor(p);\n    float2 _7995 = frac(p);\n    float2 _8003 = (_7995 * _7995) * (3.0f.xx - (_7995 * 2.0f));\n    float2 _8008 = mod(_7992, period.xx);\n    float2 _8015 = mod(_7992 + 1.0f.xx, period.xx);\n    float2 param = _8008;\n    float2 param_1 = float2(_8015.x, _8008.y);\n    float _8027 = _8003.x;\n    float2 param_2 = float2(_8008.x, _8015.y);\n    float2 param_3 = _8015;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8027), lerp(fa_hash21(param_2), fa_hash21(param_3), _8027), _8003.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8070 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8070 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8078 = xz * 3.0f;\n    float2 _8084 = mod(floor(_8078), 3840.0f.xx);\n    float2 param = _8084 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8102 = frac(_8078) - 0.5f.xx;\n    float2 param_1 = _8084 + 3.0f.xx;\n    float2 param_2 = _8084 + 29.0f.xx;\n    float2 _8120 = _8102 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8084 + 17.0f.xx;\n    float _8132 = frac((_648_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8135 = length(_8120);\n    float _8140 = _8135 - (_8132 * 0.3499999940395355224609375f);\n    return (_8120 / max(_8135, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8140 * 70.0f) * (((1.0f - _8132) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8140)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8102.x), abs(_8102.y))))) * _8070);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8394 = clamp(_648_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8394;\n    float _8398 = clamp(_648_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8398;\n    float _8402 = clamp(_648_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8402;\n    if (((_8394 <= 0.0f) && (_8398 <= 0.0f)) && (_8402 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8420 = 1.0f - fa_shelter(param);\n    float _8422 = wet;\n    float _8423 = _8422 * _8420;\n    wet = _8423;\n    float _8425 = snow;\n    float _8426 = _8425 * _8420;\n    snow = _8426;\n    float _8428 = pud;\n    float _8429 = _8428 * _8420;\n    pud = _8429;\n    if (((_8423 <= 0.0f) && (_8426 <= 0.0f)) && (_8429 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8444 = s.normal;\n    float _8448 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8444).y);\n    float _8451 = s.metallic;\n    float _8453 = 1.0f - clamp(_8451, 0.0f, 1.0f);\n    float _8457 = 1.0f - _8448;\n    float _8458 = wet * _8457;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8458) * _8453));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8458);\n    float _8481 = (0.300000011920928955078125f * _8458) * _8453;\n    if (_8481 > s.clearcoat)\n    {\n        s.clearcoat = _8481;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8494;\n    if (pud > 0.0f)\n    {\n        _8494 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8494 = 0.0f;\n    }\n    if (_8494 > 0.0f)\n    {\n        float2 _8512 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8512 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8512 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8546 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8494) * _8457;\n        if (_8546 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8546.xxx);\n            float _8561 = clamp(_648_fa_weather2.x, 0.0f, 1.0f);\n            if (_8561 > 0.0f)\n            {\n                float2 param_5 = _8512;\n                float param_6 = _8561;\n                float param_7 = fa_footprint;\n                float2 _8573 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8573.x, 0.0f, _8573.y) * _8546);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8546));\n            s.metallic *= (1.0f - _8546);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8546);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8546);\n            s.clearcoat = max(s.clearcoat, _8546);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_648_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8448 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8457;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8448);\n    s.clearcoat *= _8457;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _9920;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_648_fa_cl_info.x) + int(_648_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_648_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6992;\n    if (fa_lm.z > 0.5f)\n    {\n        _6992 = 0.0f;\n    }\n    else\n    {\n        _6992 = 1.0f - clamp(_648_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7005 = _648_fa_gi_px.y > 0.5f;\n    if ((_6992 >= 1.0f) && (!_7005))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7020 = fa_light_texel(param_1);\n    bool _7035;\n    if (_7005)\n    {\n        _7035 = (int(_7020.y + 0.5f) & (int(_648_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7035 = _7005;\n    }\n    if (_7035)\n    {\n        return 0.0f;\n    }\n    bool _7040 = _6992 < 1.0f;\n    bool _7046;\n    if (_7040)\n    {\n        _7046 = _7020.w > 0.5f;\n    }\n    else\n    {\n        _7046 = _7040;\n    }\n    return _7046 ? _6992 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _816 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _829 = (c - (ru * hx)) - p;\n        float3 _835 = ru * (2.0f * hx);\n        float _841 = max(dot(_835, _835), 9.9999999392252902907785028219223e-09f);\n        float _845 = dot(_829, _835);\n        float t = clamp((-_845) / _841, 0.0f, 1.0f);\n        if (_816)\n        {\n            float _860 = dot(r, _835);\n            float _866 = _841 - (_860 * _860);\n            if (abs(_866) > (9.9999997473787516355514526367188e-06f * _841))\n            {\n                t = clamp(((dot(r, _829) * _860) - _845) / _866, 0.0f, 1.0f);\n            }\n        }\n        return (p + _829) + (_835 * t);\n    }\n    float3 q = p;\n    float _898 = dot(r, axis);\n    bool _906;\n    if (_816)\n    {\n        _906 = abs(_898) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _906 = _816;\n    }\n    if (_906)\n    {\n        float _916 = dot(c - p, axis) / _898;\n        if (_916 > 0.0f)\n        {\n            q = p + (r * _916);\n        }\n    }\n    float3 _929 = q - c;\n    float2 xy = float2(dot(_929, ru), dot(_929, uu));\n    if (shape > 0.5f)\n    {\n        float _944 = length(xy);\n        if (_944 > hx)\n        {\n            xy *= (hx / _944);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _696_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _696_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _735 = dot(d, right);\n    float _739 = dot(d, up);\n    float _750;\n    if (((_735 * _735) + (_739 * _739)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _750 = atan2(_739, _735) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _750 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_750 - floor(_750)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _521 = abs(d);\n    float _523 = _521.x;\n    float _525 = _521.y;\n    bool _526 = _523 >= _525;\n    bool _534;\n    if (_526)\n    {\n        _534 = _523 >= _521.z;\n    }\n    else\n    {\n        _534 = _526;\n    }\n    int _535;\n    if (_534)\n    {\n        _535 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _549;\n        if (_525 >= _521.z)\n        {\n            _549 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _549 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _535 = _549;\n    }\n    return _535;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _982 = fa_light_base(param);\n    bool _986 = _648_fa_ambient.w > 4.5f;\n    int param_1 = _982;\n    float4 _990 = fa_light_texel(param_1);\n    int param_2 = _982 + 1;\n    float4 _995 = fa_light_texel(param_2);\n    float _998 = _995.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1010 = _986 && (_998 > 2.5f);\n    fa_light_is_area = _1010;\n    bool _1012 = _998 < 0.5f;\n    float3 l;\n    if (_1012)\n    {\n        l = normalize(_990.xyz);\n        if (_986)\n        {\n            int param_3 = _982 + 6;\n            float4 _1026 = fa_light_texel(param_3);\n            if (_1026.z > 0.5f)\n            {\n                int param_4 = _982 + 4;\n                float4 _1036 = fa_light_texel(param_4);\n                int param_5 = _982 + 5;\n                float4 _1041 = fa_light_texel(param_5);\n                float2 param_6 = _1026.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1036.xyz) * _1036.w, (-dot(world_pos, _1041.xyz)) * _1041.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1071 = _990.xyz;\n        float3 _1073 = _1071 - world_pos;\n        float3 to_light = _1073;\n        float _1076 = length(_1073);\n        float reach = _1076;\n        bool front = true;\n        if (_1010)\n        {\n            int param_8 = _982 + 7;\n            reach = max(_1076 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _982 + 4;\n            float4 _1100 = fa_light_texel(param_9);\n            int param_10 = _982 + 5;\n            float4 _1105 = fa_light_texel(param_10);\n            int param_11 = _982 + 6;\n            float4 _1110 = fa_light_texel(param_11);\n            float _1111 = _1110.w;\n            int param_12 = _982 + 2;\n            float3 _1118 = normalize(fa_light_texel(param_12).xyz);\n            bool _1120 = _1111 > 1.5f;\n            bool _1128;\n            if (!_1120)\n            {\n                _1128 = dot(_1118, to_light) < 0.0f;\n            }\n            else\n            {\n                _1128 = _1120;\n            }\n            front = _1128;\n            float3 r = 0.0f.xxx;\n            bool _1135 = _648_fa_stereo_px.x > 0.0f;\n            bool _1146;\n            if (_1135)\n            {\n                _1146 = gl_FragCoord.x >= _648_fa_stereo_px.x;\n            }\n            else\n            {\n                _1146 = _1135;\n            }\n            float4 _1147;\n            if (_1146)\n            {\n                _1147 = _648_fa_camera_pos_r;\n            }\n            else\n            {\n                _1147 = _648_fa_camera_pos;\n            }\n            float3 _1160 = _1147.xyz - world_pos;\n            bool _1164 = dot(n, n) > 0.5f;\n            bool _1172;\n            if (_1164)\n            {\n                _1172 = dot(_1160, _1160) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1172 = _1164;\n            }\n            if (_1172)\n            {\n                r = reflect(-normalize(_1160), normalize(n));\n            }\n            float3 param_13 = _1071;\n            float3 param_14 = _1118;\n            float3 param_15 = _1100.xyz;\n            float3 param_16 = _1105.xyz;\n            float param_17 = _1100.w;\n            float param_18 = _1105.w;\n            float param_19 = _1111;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1208 = length(to_light);\n        dist = _1208;\n        l = to_light / max(_1208, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1222 = reach / max(_990.w, 0.001000000047497451305389404296875f);\n        float _1228 = clamp(1.0f - (_1222 * _1222), 0.0f, 1.0f);\n        float _1230;\n        if (front)\n        {\n            _1230 = _1228 * _1228;\n        }\n        else\n        {\n            _1230 = 0.0f;\n        }\n        atten = _1230;\n        bool _1241 = _998 < 2.5f;\n        if ((_998 > 1.5f) && _1241)\n        {\n            int param_22 = _982 + 2;\n            float4 _1249 = fa_light_texel(param_22);\n            float _1259 = _1249.w;\n            int param_23 = _982 + 3;\n            float4 _1264 = fa_light_texel(param_23);\n            float _1265 = _1264.x;\n            float cos_inner = _1265;\n            if (_1265 > 1.5f)\n            {\n                cos_inner = lerp(_1259, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1259, cos_inner, dot(-l, normalize(_1249.xyz)));\n        }\n        if (_986 && (_998 < 1.5f))\n        {\n            int param_24 = _982 + 6;\n            float4 _1289 = fa_light_texel(param_24);\n            if (_1289.z > 0.5f)\n            {\n                float3 _1297 = -to_light;\n                int param_25 = _982 + 4;\n                int param_26 = _982 + 5;\n                float3 _1311 = fa_light_texel(param_25).xyz;\n                float3 _1315 = fa_light_texel(param_26).xyz;\n                float3 _1324 = float3(dot(_1297, _1311), dot(_1297, _1315), dot(_1297, cross(_1311, _1315)));\n                float3 param_27 = _1324;\n                int _1328 = fa_cube_face(param_27);\n                int param_28 = _1328;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1355 = float2(dot(_1324, cross(param_29, param_30)), dot(_1324, param_30)) / max(dot(_1324, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1359 = _1328 / 3;\n                float2 param_31 = _1289.xy + (float2(float(_1328 - (_1359 * 3)), float(_1359)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1355.x), 0.5f - (0.5f * _1355.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _982 + 7;\n            float4 _1389 = fa_light_texel(param_33);\n            if (_1389.z > 0.5f)\n            {\n                int param_34 = _982 + 2;\n                int param_35 = _982 + 4;\n                int param_36 = _982 + 5;\n                float2 param_37 = _1389.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_986 && _1241)\n            {\n                int param_42 = _982 + 6;\n                float4 _1436 = fa_light_texel(param_42);\n                int param_43 = _982 + 7;\n                float4 _1441 = fa_light_texel(param_43);\n                bool _1444 = _1436.z > 0.5f;\n                bool _1451;\n                if (!_1444)\n                {\n                    _1451 = _1441.z > 0.5f;\n                }\n                else\n                {\n                    _1451 = _1444;\n                }\n                if (_1451)\n                {\n                    int param_44 = _982 + 2;\n                    float4 _1458 = fa_light_texel(param_44);\n                    float3 _1462 = normalize(_1458.xyz);\n                    int param_45 = _982 + 4;\n                    float4 _1467 = fa_light_texel(param_45);\n                    int param_46 = _982 + 5;\n                    float4 _1472 = fa_light_texel(param_46);\n                    if (_1444)\n                    {\n                        float3 _1480 = -to_light;\n                        float _1487 = _1458.w;\n                        float _1503 = 0.5f / max(dot(_1480, _1462) * (sqrt(max(1.0f - (_1487 * _1487), 0.0f)) / max(_1487, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1436.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1480, _1467.xyz) * _1503), 0.5f - (dot(_1480, _1472.xyz) * _1503));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1441.z > 0.5f)\n                    {\n                        float2 param_49 = _1441.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1462;\n                        float3 param_52 = _1467.xyz;\n                        float3 param_53 = _1472.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9328 = _995.xyz * atten;\n    if (_986)\n    {\n        _9328 *= fa_light_tint;\n    }\n    int _1572;\n    if (_1012)\n    {\n        _1572 = 0;\n    }\n    else\n    {\n        _1572 = ((_998 > 1.5f) && (_998 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9339 = { l, _9328, atten, 1.0f, dist, _1572 };\n    return _9339;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7334 = n < 0;\n    bool _7341;\n    if (!_7334)\n    {\n        _7341 = n >= fa_light_count();\n    }\n    else\n    {\n        _7341 = _7334;\n    }\n    if (_7341)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7349 = fa_cl_light(param);\n    int param_1 = _7349;\n    float _7353 = fa_baked_keep(param_1);\n    if (_7353 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7349;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7369 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _9545 = { _7369.direction, _7369.color * _7353, _7369.attenuation * _7353, _7369.shadow, _7369._distance, _7369.type };\n    return _9545;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4933 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4936 = _4933.w > 0.5f;\n    bool _4946;\n    if (_4936)\n    {\n        _4946 = abs(d - _4933.x) <= tol;\n    }\n    else\n    {\n        _4946 = _4936;\n    }\n    if (_4946)\n    {\n        best = min(best, mod(floor(_4933.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3163 = int(face.y + 0.5f);\n    int _3174 = 32 >> _3163;\n    int _3177 = 32 >> ((want < _3163) ? _3163 : want);\n    int n = _3177;\n    float2 _3189 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3201 = int2(clamp(floor(_3189 * float(_3177)), 0.0f.xx, float(_3177 - 1).xx));\n    int2 page = _3201;\n    int _3219 = (((((_3174 * _3174) - (_3177 * _3177)) * 4) / 3) + (_3201.y * _3177)) + _3201.x;\n    int param = int(face.x + 0.5f) + (_3219 >> 2);\n    float4 _3229 = fa_light_texel(param);\n    int _3232 = _3219 & 3;\n    float _3236;\n    if (_3232 == 0)\n    {\n        _3236 = _3229.x;\n    }\n    else\n    {\n        float _3244;\n        if (_3232 == 1)\n        {\n            _3244 = _3229.y;\n        }\n        else\n        {\n            float _3252;\n            if (_3232 == 2)\n            {\n                _3252 = _3229.z;\n            }\n            else\n            {\n                _3252 = _3229.w;\n            }\n            _3244 = _3252;\n        }\n        _3236 = _3244;\n    }\n    if (_3236 < 0.5f)\n    {\n        return -1;\n    }\n    int _3271 = int(_3236 + 0.5f);\n    int _3275 = (_3271 >> 14) & 15;\n    int _3277 = 32 >> _3275;\n    n = _3277;\n    float _3280 = float(_3277);\n    page = int2(clamp(floor(_3189 * _3280), 0.0f.xx, float(_3277 - 1).xx));\n    int _3292 = (_3271 & 16383) - 1;\n    int _3297 = int(_2328_fa_vsm_az.w + 0.5f);\n    float _3308 = ((2.0f * face.z) * q.z) / (_3280 * 128.0f);\n    float _3313;\n    if (biases.y > 0.0f)\n    {\n        _3313 = biases.y;\n    }\n    else\n    {\n        _3313 = 1.5f * _3308;\n    }\n    float3 _3327 = q + (dq * _3313);\n    float _3335 = _3327.z;\n    int _3355 = _3292 / _3297;\n    float2 _3365 = float2(float(_3292 - (_3355 * _3297)), float(_3355)) * 136.0f;\n    uv = ((_3365 + 4.0f.xx) + clamp(((((_3327.xy / ((2.0f * face.z) * max(_3335, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2328_fa_vsm_atlas.xy;\n    rect = float4((_3365 + 0.5f.xx) / _2328_fa_vsm_atlas.xy, (_3365 + 135.5f.xx) / _2328_fa_vsm_atlas.xy);\n    float _3395;\n    if (biases.x > 0.0f)\n    {\n        _3395 = biases.x;\n    }\n    else\n    {\n        _3395 = 1.5f * _3308;\n    }\n    z = float4(_3335 - (_3395 * (1.0f + (0.5f * biases.z))), _3308, (_3308 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3271 >> 18);\n    return _3275;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2375 = fa_shadow_depth(param, param_1);\n    float _2379;\n    if (conv.x < 0.5f)\n    {\n        _2379 = _2375;\n    }\n    else\n    {\n        _2379 = (conv.y * conv.z) / (conv.z - (_2375 * (conv.z - conv.y)));\n    }\n    return _2379;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2277;\n    if (gl_FragCoord.x >= _648_fa_stereo_px.x)\n    {\n        _2277 = _648_fa_stereo_px.x;\n    }\n    else\n    {\n        _2277 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2277, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2425 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2431 = float2(cos(_2425), sin(_2425));\n    float2 dir = _2431;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2440;\n        if (k < 0.0f)\n        {\n            _2440 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2440 = k;\n        }\n        float _2463 = clamp((_2440 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2481 = sqrt((float(i) + 0.5f) * 0.0625f) * _2463;\n            float2 param_3 = uv + (dir * (_2328_fa_shadow_bias.zw * _2481));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2495 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2495 < (zr - (_2481 * plane)))\n            {\n                sum += _2495;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2523 = sum / cnt;\n        float _2533;\n        if (k < 0.0f)\n        {\n            _2533 = (-k) / max(_2523, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2533 = k;\n        }\n        fa_shadow_want = ((max(zr - _2523, 0.0f) * unit) * _2533) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2431;\n    }\n    float lit = 0.0f;\n    int _2567 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2567; i_1++)\n    {\n        float _2586 = sqrt((float(i_1) + 0.5f) / float(_2567)) * radius;\n        float2 param_7 = uv + (dir * (_2328_fa_shadow_bias.zw * _2586));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2586 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2567);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3429 = _648_fa_pbr.z < 0.5f;\n    bool _3436;\n    if (!_3429)\n    {\n        _3436 = _2328_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3436 = _3429;\n    }\n    if (_3436)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2328_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3449 = fa_light_texel(param);\n    float _3450 = _3449.x;\n    if (_3450 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3459 = int(_3450 + 0.5f);\n    int param_1 = _3459;\n    float4 _3463 = fa_light_texel(param_1);\n    int param_2 = _3459 + 1;\n    float4 _3468 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3471 = _3463.y;\n    if (_3471 > 0.0f)\n    {\n        float _3488 = 1.0f - smoothstep(0.75f * _3471, _3471, length(world - _2328_fa_shadow_eye.xyz));\n        fade = _3488;\n        if (_3488 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3496 = _3463.x;\n    bool _3497 = _3496 > 2.5f;\n    int face = 0;\n    bool _3501 = _3496 > 3.5f;\n    bool _3513;\n    if (!_3501)\n    {\n        bool _3506 = !_3497;\n        bool _3512;\n        if (_3506)\n        {\n            _3512 = _3496 > 1.5f;\n        }\n        else\n        {\n            _3512 = _3506;\n        }\n        _3513 = _3512;\n    }\n    else\n    {\n        _3513 = _3501;\n    }\n    if (_3513)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3527 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3533 = sqrt(1.0f - (_3527 * _3527));\n    int _3538 = int(_3463.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3497)\n    {\n        int param_4 = _3459 + 2;\n        float4 _3557 = fa_light_texel(param_4);\n        int param_5 = (_3459 + 3) + face;\n        float4 _3564 = fa_light_texel(param_5);\n        if (_3564.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3575 = world - lpos;\n        float3 axis;\n        if (_3501)\n        {\n            int param_6 = face;\n            float3 param_7 = _3575;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3533;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3459 + 4;\n            float3 _3605 = fa_light_texel(param_12).xyz;\n            int param_13 = _3459 + 5;\n            float3 _3611 = fa_light_texel(param_13).xyz;\n            int param_14 = _3459 + 6;\n            float3 _3617 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3575, _3605), dot(_3575, _3611), dot(_3575, _3617));\n            float3 _3637 = float3(dot(n, _3605), dot(n, _3611), dot(n, _3617));\n            axis = _3637;\n            dq = _3637 * _3533;\n        }\n        planes = _3557.xy;\n        bool _3647 = q.z < _3557.x;\n        bool _3656;\n        if (!_3647)\n        {\n            _3656 = q.z > planes.y;\n        }\n        else\n        {\n            _3656 = _3647;\n        }\n        bool _3669;\n        if (!_3656)\n        {\n            _3669 = abs(q.x) > (_3557.w * q.z);\n        }\n        else\n        {\n            _3669 = _3656;\n        }\n        bool _3682;\n        if (!_3669)\n        {\n            _3682 = abs(q.y) > (_3557.w * q.z);\n        }\n        else\n        {\n            _3682 = _3669;\n        }\n        if (_3682)\n        {\n            return 1.0f;\n        }\n        float _3689 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3468.xy, min(sqrt(1.0f - (_3689 * _3689)) / max(abs(dot(n, _3575)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3564.xy, _3557.w, 0.0f);\n        int _3762 = clamp(int(floor(log2(max(max((_2328_fa_vsm_sel.x * dot(world - _2328_fa_shadow_eye.xyz, _2328_fa_shadow_fwd.xyz)) + _2328_fa_vsm_sel.y, 0.0f) / max(_3557.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3468.z)), int(_3564.z + 0.5f), 5);\n        own = _3762;\n        bool _3767 = (_3538 == 2) && (_3762 < 5);\n        wide = _3767;\n        tries = _3767 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3776 = (_3459 + 2) + (face * 6);\n        int param_15 = _3776;\n        int param_16 = _3776 + 1;\n        int param_17 = _3776 + 3;\n        float4 _3790 = fa_light_texel(param_17);\n        int param_18 = _3776 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3776 + 5;\n        float4 _3799 = fa_light_texel(param_19);\n        float _3811 = _3799.x * max(dot(_3790, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3828 = clamp(dot(n, _3790.xyz), -1.0f, 1.0f);\n        float _3847 = min(sqrt(1.0f - (_3828 * _3828)) / max(abs(dot(n, world - lpos)) / max(dot(_3790, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3850 = _3468.y;\n        float _3852;\n        if (_3850 > 0.0f)\n        {\n            _3852 = _3850;\n        }\n        else\n        {\n            _3852 = 1.5f * _3811;\n        }\n        float4 _3872 = float4(world + (n * (_3852 * _3533)), 1.0f);\n        float _3876 = dot(_3790, _3872);\n        if (_3876 < _3799.y)\n        {\n            return 1.0f;\n        }\n        float2 _3893 = float2(dot(fa_light_texel(param_15), _3872), dot(fa_light_texel(param_16), _3872)) / _3876.xx;\n        uv = _3893;\n        bool _3898 = _3893.x < rect.x;\n        bool _3907;\n        if (!_3898)\n        {\n            _3907 = uv.x > rect.z;\n        }\n        else\n        {\n            _3907 = _3898;\n        }\n        bool _3916;\n        if (!_3907)\n        {\n            _3916 = uv.y < rect.y;\n        }\n        else\n        {\n            _3916 = _3907;\n        }\n        bool _3925;\n        if (!_3916)\n        {\n            _3925 = uv.y > rect.w;\n        }\n        else\n        {\n            _3925 = _3916;\n        }\n        if (_3925)\n        {\n            return 1.0f;\n        }\n        float _3931 = _3468.x;\n        float _3933;\n        if (_3931 > 0.0f)\n        {\n            _3933 = _3931;\n        }\n        else\n        {\n            _3933 = 1.5f * _3811;\n        }\n        z = float4(_3876 - (_3933 * (1.0f + (0.5f * _3847))), _3811, (_3811 * min(_3847, 3.0f)) * 0.5f, 0.0f);\n        planes = _3799.yz;\n    }\n    float s = -1.0f;\n    int _3973;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4005;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3497)\n        {\n            if (wide)\n            {\n                _3973 = min((own + 2), 5);\n            }\n            else\n            {\n                _3973 = own;\n            }\n            int param_20 = _3973;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3994 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3994;\n            if (_3994 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4005 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4005 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3538;\n        float param_37 = _3463.w;\n        float param_38 = _4005;\n        float _4048 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4048 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4048;\n        if (_3497)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4068;\n    if (s < 0.0f)\n    {\n        _4068 = 1.0f;\n    }\n    else\n    {\n        _4068 = lerp(1.0f, s, fade);\n    }\n    return _4068;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4966 = _648_fa_ct_b.w > 0.5f;\n    bool _4972;\n    if (_4966)\n    {\n        _4972 = _648_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4972 = _4966;\n    }\n    bool _4978;\n    if (_4972)\n    {\n        _4978 = _2328_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4978 = _4972;\n    }\n    if (_4978)\n    {\n        int param = (int(_2328_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4990 = fa_light_texel(param);\n        float _4991 = _4990.z;\n        if (_4991 > 0.5f)\n        {\n            traced = true;\n            float _5004 = dot(_648_fa_ct_fwd.xyz, world) + _648_fa_ct_fwd.w;\n            float _5010 = ((0.00200000009499490261077880859375f * _5004) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5016 = float4(world, 1.0f);\n            float _5021 = dot(_648_fa_ct_vpw, _5016);\n            if (_5021 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5038 = float2(dot(_648_fa_ct_vpx, _5016), dot(_648_fa_ct_vpy, _5016)) / _5021.xx;\n                float _5043 = (_5038.x * 0.5f) + 0.5f;\n                float _5047;\n                if (_648_fa_ct_a.y > 0.5f)\n                {\n                    _5047 = (_5038.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5047 = 0.5f - (_5038.y * 0.5f);\n                }\n                bool _5063 = _5043 >= 0.0f;\n                bool _5069;\n                if (_5063)\n                {\n                    _5069 = _5043 < 1.0f;\n                }\n                else\n                {\n                    _5069 = _5063;\n                }\n                bool _5075;\n                if (_5069)\n                {\n                    _5075 = _5047 >= 0.0f;\n                }\n                else\n                {\n                    _5075 = _5069;\n                }\n                bool _5081;\n                if (_5075)\n                {\n                    _5081 = _5047 < 1.0f;\n                }\n                else\n                {\n                    _5081 = _5075;\n                }\n                if (_5081)\n                {\n                    int2 _5088 = int2(_648_fa_ct_a.zw);\n                    int2 _5099 = clamp(int2(float2(_5043, _5047) * _648_fa_ct_a.zw), int2(0, 0), _5088 - int2(1, 1));\n                    float _5103;\n                    if (_4991 < 1.5f)\n                    {\n                        _5103 = 1.0f;\n                    }\n                    else\n                    {\n                        _5103 = (_4991 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5118 = fa_screen_tex.Load(int3(_5099, 0));\n                    bool _5121 = _5118.w > 0.5f;\n                    bool _5131;\n                    if (_5121)\n                    {\n                        _5131 = abs(_5004 - _5118.x) <= _5010;\n                    }\n                    else\n                    {\n                        _5131 = _5121;\n                    }\n                    if (_5131)\n                    {\n                        best = mod(floor(_5118.z / _5103), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5099 + int2(-1, -1);\n                        int2 param_2 = _5088;\n                        float param_3 = _5004;\n                        float param_4 = _5010;\n                        float param_5 = _5103;\n                        float param_6 = best;\n                        float _5156 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5156;\n                        int2 param_7 = _5099 + int2(0, -1);\n                        int2 param_8 = _5088;\n                        float param_9 = _5004;\n                        float param_10 = _5010;\n                        float param_11 = _5103;\n                        float param_12 = _5156;\n                        float _5171 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5171;\n                        int2 param_13 = _5099 + int2(1, -1);\n                        int2 param_14 = _5088;\n                        float param_15 = _5004;\n                        float param_16 = _5010;\n                        float param_17 = _5103;\n                        float param_18 = _5171;\n                        float _5186 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5186;\n                        int2 param_19 = _5099 + int2(-1, 0);\n                        int2 param_20 = _5088;\n                        float param_21 = _5004;\n                        float param_22 = _5010;\n                        float param_23 = _5103;\n                        float param_24 = _5186;\n                        float _5201 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5201;\n                        int2 param_25 = _5099 + int2(1, 0);\n                        int2 param_26 = _5088;\n                        float param_27 = _5004;\n                        float param_28 = _5010;\n                        float param_29 = _5103;\n                        float param_30 = _5201;\n                        float _5216 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5216;\n                        int2 param_31 = _5099 + int2(-1, 1);\n                        int2 param_32 = _5088;\n                        float param_33 = _5004;\n                        float param_34 = _5010;\n                        float param_35 = _5103;\n                        float param_36 = _5216;\n                        float _5231 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5231;\n                        int2 param_37 = _5099 + int2(0, 1);\n                        int2 param_38 = _5088;\n                        float param_39 = _5004;\n                        float param_40 = _5010;\n                        float param_41 = _5103;\n                        float param_42 = _5231;\n                        float _5246 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5246;\n                        int2 param_43 = _5099 + int2(1, 1);\n                        int2 param_44 = _5088;\n                        float param_45 = _5004;\n                        float param_46 = _5010;\n                        float param_47 = _5103;\n                        float param_48 = _5246;\n                        float _5261 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5261;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5264 = !traced;\n    bool _5271;\n    if (!_5264)\n    {\n        _5271 = _648_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5271 = _5264;\n    }\n    if (_5271)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5284 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5284;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2316;\n    if (i == 0)\n    {\n        _2316 = _2328_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2334;\n        if (i == 1)\n        {\n            _2334 = _2328_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2342;\n            if (i == 2)\n            {\n                _2342 = _2328_fa_shadow_split.z;\n            }\n            else\n            {\n                _2342 = _2328_fa_shadow_split.w;\n            }\n            _2334 = _2342;\n        }\n        _2316 = _2334;\n    }\n    return _2316;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2632 = max(_2328_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2637 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2643 = sqrt(1.0f - (_2637 * _2637));\n    float _2651 = min(_2643 / max(_2637, 0.20000000298023223876953125f), 4.0f);\n    float _2656;\n    if (_2328_fa_shadow_bias.y > 0.0f)\n    {\n        _2656 = _2328_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2656 = 1.5f * _2328_fa_shadow_info[ci].x;\n    }\n    float4 _2681 = mul(float4(world + (n * (_2656 * _2643)), 1.0f), _2328_fa_shadow_mat[ci]);\n    rect = _2328_fa_shadow_rect[ci];\n    uv = _2681.xy;\n    z = 0.0f.xxxx;\n    float _2689 = _2681.x;\n    bool _2692 = _2689 < rect.x;\n    bool _2701;\n    if (!_2692)\n    {\n        _2701 = _2689 > rect.z;\n    }\n    else\n    {\n        _2701 = _2692;\n    }\n    bool _2710;\n    if (!_2701)\n    {\n        _2710 = _2681.y < rect.y;\n    }\n    else\n    {\n        _2710 = _2701;\n    }\n    bool _2719;\n    if (!_2710)\n    {\n        _2719 = _2681.y > rect.w;\n    }\n    else\n    {\n        _2719 = _2710;\n    }\n    bool _2726;\n    if (!_2719)\n    {\n        _2726 = _2681.z > 1.0f;\n    }\n    else\n    {\n        _2726 = _2719;\n    }\n    if (_2726)\n    {\n        return false;\n    }\n    float _2735;\n    if (_2328_fa_shadow_bias.x > 0.0f)\n    {\n        _2735 = _2328_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2735 = 1.5f * _2328_fa_shadow_info[ci].x;\n    }\n    z = float4(_2681.z - ((_2735 * (1.0f + (0.5f * _2651))) / _2632), _2328_fa_shadow_info[ci].x, _2632, ((_2328_fa_shadow_info[ci].x * min(_2651, 3.0f)) * 0.5f) / _2632);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2328_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2785 = fa_vsm_texel(param);\n    int _2788 = entry & 3;\n    float _2791;\n    if (_2788 == 0)\n    {\n        _2791 = _2785.x;\n    }\n    else\n    {\n        float _2799;\n        if (_2788 == 1)\n        {\n            _2799 = _2785.y;\n        }\n        else\n        {\n            float _2807;\n            if (_2788 == 2)\n            {\n                _2807 = _2785.z;\n            }\n            else\n            {\n                _2807 = _2785.w;\n            }\n            _2799 = _2807;\n        }\n        _2791 = _2799;\n    }\n    return _2791;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2834 = 0.125f * exp2(float(level));\n    float _2840 = exp2(float(got - level));\n    float _2863 = _2834 * _2840;\n    return float4(_2328_fa_vsm_win[got].xy + (floor((page + floor(((_2328_fa_vsm_win[level].xy - _2328_fa_vsm_win[got].xy) / _2834.xx) + 0.5f.xx)) / _2840.xx) * _2863), _2863, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2882 = 0.125f * exp2(float(level));\n    float2 _2891 = floor((at - _2328_fa_vsm_win[level].xy) / _2882.xx);\n    float _2893 = _2891.x;\n    bool _2894 = _2893 < 0.0f;\n    bool _2901;\n    if (!_2894)\n    {\n        _2901 = _2891.y < 0.0f;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    bool _2908;\n    if (!_2901)\n    {\n        _2908 = _2893 >= 64.0f;\n    }\n    else\n    {\n        _2908 = _2901;\n    }\n    bool _2915;\n    if (!_2908)\n    {\n        _2915 = _2891.y >= 64.0f;\n    }\n    else\n    {\n        _2915 = _2908;\n    }\n    if (_2915)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2931 = (int2(_2328_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2891)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2931.y * 64) + _2931.x;\n    float _2943 = fa_vsm_entry(param, param_1);\n    if (_2943 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2955 = (int(_2943 + 0.5f) >> 14) & 15;\n    if (_2955 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2955;\n        float2 param_4 = _2891;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2943);\n    }\n    return float4(_2328_fa_vsm_win[level].xy + (_2891 * _2882), _2882, _2943);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2992 = int(found.w + 0.5f);\n    int _3000 = (_2992 & 16383) - 1;\n    int _3006 = int(_2328_fa_vsm_az.w + 0.5f);\n    float _3010 = found.z * 0.0078125f;\n    float _3015;\n    if (_2328_fa_shadow_bias.y > 0.0f)\n    {\n        _3015 = _2328_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3015 = found.z * 0.01171875f;\n    }\n    float _3028 = _3015 * b.z;\n    int _3054 = _3000 / _3006;\n    float2 _3065 = float2(float(_3000 - (_3054 * _3006)), float(_3054)) * 136.0f;\n    uv = ((_3065 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3028)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2328_fa_vsm_atlas.xy;\n    rect = float4((_3065 + 0.5f.xx) / _2328_fa_vsm_atlas.xy, (_3065 + 135.5f.xx) / _2328_fa_vsm_atlas.xy);\n    float _3099 = max(_2328_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3104;\n    if (_2328_fa_shadow_bias.x > 0.0f)\n    {\n        _3104 = _2328_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3104 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3028)) - _2328_fa_vsm_ax.w) * _2328_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3104 * (1.0f + (0.5f * b.w))) / _3099), _3010, _3099, ((_3010 * min(b.w, 3.0f)) * 0.5f) / _3099);\n    fa_vsm_fresh = float(_2992 >> 18);\n    return (_2992 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_648_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4088 = int(_2328_fa_shadow_cfg.x + 0.5f);\n    if (_4088 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4097 = _2328_fa_shadow_lcfg.y > 0.5f;\n    float _4107 = dot(world - _2328_fa_shadow_eye.xyz, _2328_fa_shadow_fwd.xyz);\n    float _4110;\n    if (_4097)\n    {\n        _4110 = _2328_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4088 - 1;\n        _4110 = fa_shadow_split_at(param);\n    }\n    if (_4107 > _4110)\n    {\n        return 1.0f;\n    }\n    int _4132 = int(_2328_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4097)\n    {\n        int _4149 = int(_2328_fa_vsm_sel.w + 0.5f);\n        float _4164 = log2(max(((_2328_fa_vsm_sel.x * _4107) + _2328_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2328_fa_vsm_sel.z;\n        int _4169 = clamp(int(floor(_4164)), 0, _4149);\n        own = _4169;\n        if (((_2328_fa_shadow_cfg.y > 0.0f) && (_4164 > 0.0f)) && (_4169 < _4149))\n        {\n            t = clamp((frac(_4164) - (1.0f - _2328_fa_shadow_cfg.y)) / _2328_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4194 = (_4132 == 2) && (own < _4149);\n        wide = _4194;\n        int _4196;\n        if (_4194)\n        {\n            _4196 = min((own + 2), _4149);\n        }\n        else\n        {\n            _4196 = own;\n        }\n        m = _4196;\n        end = _4149 + 1;\n        tries = _4149 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4212 = _4088 > 1;\n        bool _4219;\n        if (_4212)\n        {\n            _4219 = _4107 > _2328_fa_shadow_split.x;\n        }\n        else\n        {\n            _4219 = _4212;\n        }\n        if (_4219)\n        {\n            m = 1;\n        }\n        bool _4223 = _4088 > 2;\n        bool _4230;\n        if (_4223)\n        {\n            _4230 = _4107 > _2328_fa_shadow_split.y;\n        }\n        else\n        {\n            _4230 = _4223;\n        }\n        if (_4230)\n        {\n            m = 2;\n        }\n        bool _4234 = _4088 > 3;\n        bool _4241;\n        if (_4234)\n        {\n            _4241 = _4107 > _2328_fa_shadow_split.z;\n        }\n        else\n        {\n            _4241 = _4234;\n        }\n        if (_4241)\n        {\n            m = 3;\n        }\n        int _4245 = min(_4088, 4);\n        end = _4245;\n        tries = _4245;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4097)\n    {\n        pa = float4(dot(world, _2328_fa_vsm_ax.xyz), dot(world, _2328_fa_vsm_ay.xyz), dot(n, _2328_fa_vsm_ax.xyz), dot(n, _2328_fa_vsm_ay.xyz));\n        float _4281 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4287 = sqrt(1.0f - (_4281 * _4281));\n        pb = float4(dot(world, _2328_fa_vsm_az.xyz), dot(n, _2328_fa_vsm_az.xyz), _4287, min(_4287 / max(_4281, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4380;\n    int _4451;\n    float _4479;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4097)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4334 = fa_vsm_page_at(param_1, param_2);\n            float _4336 = _4334.w;\n            bool _4337 = _4336 >= 0.0f;\n            has = _4337;\n            none = (_4336 > (-1.5f)) && (!_4337);\n            if (_4337)\n            {\n                float4 param_3 = _4334;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4357 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4357;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4373 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4373;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4380 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4380 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4132;\n            float param_25 = _2328_fa_shadow_cfg.w;\n            float param_26 = _4380;\n            float _4422 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4422;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4451 = end;\n            }\n            else\n            {\n                _4451 = m + 1;\n            }\n            m = _4451;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4097)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2328_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4479 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4479 = _2328_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4498 = _2328_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4479, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4107 - (fa_shadow_split_at(param_29) - _4498)) / _4498, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4097)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4097)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4547 = max(_2328_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2328_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4107 - (_2328_fa_shadow_split.x - _4547)) / _4547, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4568;\n        if ((found + 1) < _4088)\n        {\n            _4568 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4568 = 1.0f;\n        }\n        s = lerp(s, _4568, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4740 = _648_fa_ct_b.y > 0.5f;\n    bool _4746;\n    if (_4740)\n    {\n        _4746 = _648_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4746 = _4740;\n    }\n    if (_4746)\n    {\n        float _4760 = dot(_648_fa_ct_fwd.xyz, fa_world_pos) + _648_fa_ct_fwd.w;\n        float4 _4768 = float4(fa_world_pos, 1.0f);\n        float _4774 = dot(_648_fa_ct_vpw, _4768);\n        if (_4774 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4793 = float2(dot(_648_fa_ct_vpx, _4768), dot(_648_fa_ct_vpy, _4768)) / _4774.xx;\n            float _4798 = (_4793.x * 0.5f) + 0.5f;\n            float _4802;\n            if (_648_fa_ct_a.y > 0.5f)\n            {\n                _4802 = (_4793.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4802 = 0.5f - (_4793.y * 0.5f);\n            }\n            bool _4818 = _4798 >= 0.0f;\n            bool _4824;\n            if (_4818)\n            {\n                _4824 = _4798 < 1.0f;\n            }\n            else\n            {\n                _4824 = _4818;\n            }\n            bool _4830;\n            if (_4824)\n            {\n                _4830 = _4802 >= 0.0f;\n            }\n            else\n            {\n                _4830 = _4824;\n            }\n            bool _4836;\n            if (_4830)\n            {\n                _4836 = _4802 < 1.0f;\n            }\n            else\n            {\n                _4836 = _4830;\n            }\n            if (_4836)\n            {\n                float4 _4861 = fa_screen_tex.Load(int3(clamp(int2(float2(_4798, _4802) * _648_fa_ct_a.zw), int2(0, 0), int2(_648_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4864 = _4861.w > 0.5f;\n                bool _4880;\n                if (_4864)\n                {\n                    _4880 = abs(_4760 - _4861.x) <= (((0.00200000009499490261077880859375f * _4760) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4880 = _4864;\n                }\n                if (_4880)\n                {\n                    rt_hit = true;\n                    rt_vis = _4861.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4887 = !rt_hit;\n    bool _4894;\n    if (!_4887)\n    {\n        _4894 = _648_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4894 = _4887;\n    }\n    if (_4894)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4903 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4903;\n    }\n    if (rt_hit)\n    {\n        float _4910;\n        if (_648_fa_ct_b.z > 0.5f)\n        {\n            _4910 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4910 = rt_vis;\n        }\n        return _4910;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6719 = _648_fa_ct_a.x < 0.5f;\n    bool _6726;\n    if (!_6719)\n    {\n        _6726 = _2328_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6726 = _6719;\n    }\n    if (_6726)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2328_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6739 = fa_light_texel(param);\n    float _6740 = _6739.y;\n    float len = _6740;\n    if (_6740 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6750 = _648_fa_stereo_px.x > 0.0f;\n    bool _6758;\n    if (_6750)\n    {\n        _6758 = gl_FragCoord.x >= _648_fa_stereo_px.x;\n    }\n    else\n    {\n        _6758 = _6750;\n    }\n    float4 _6759;\n    if (_6758)\n    {\n        _6759 = _648_fa_camera_pos_r;\n    }\n    else\n    {\n        _6759 = _648_fa_camera_pos;\n    }\n    float _6770 = length(world - _6759.xyz);\n    float _6779 = 1.0f - smoothstep(0.5f * _648_fa_ct_b.x, _648_fa_ct_b.x, _6770);\n    if (_6779 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6785 = len;\n    float _6788 = min(_6785, 0.89999997615814208984375f * dist);\n    len = _6788;\n    float _6793 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6770);\n    float _6798 = _6793 + (0.5f * _6788);\n    float3 _6804 = world + (gn * _6793);\n    float _6806 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6867;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6821 = (float(k) + _6806) * 0.083333335816860198974609375f;\n        float3 _6829 = _6804 + (l * (_6821 * len));\n        float4 _6835 = float4(_6829, 1.0f);\n        float _6840 = dot(_648_fa_ct_vpw, _6835);\n        if (_6840 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6858 = float2(dot(_648_fa_ct_vpx, _6835), dot(_648_fa_ct_vpy, _6835)) / _6840.xx;\n        float _6862 = _6858.x * 0.5f;\n        float _6863 = _6862 + 0.5f;\n        if (_648_fa_ct_a.y > 0.5f)\n        {\n            _6867 = (_6858.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6867 = 0.5f - (_6858.y * 0.5f);\n        }\n        bool _6883 = _6863 < 0.0f;\n        bool _6890;\n        if (!_6883)\n        {\n            _6890 = _6863 >= 1.0f;\n        }\n        else\n        {\n            _6890 = _6883;\n        }\n        bool _6897;\n        if (!_6890)\n        {\n            _6897 = _6867 < 0.0f;\n        }\n        else\n        {\n            _6897 = _6890;\n        }\n        bool _6904;\n        if (!_6897)\n        {\n            _6904 = _6867 >= 1.0f;\n        }\n        else\n        {\n            _6904 = _6897;\n        }\n        if (_6904)\n        {\n            break;\n        }\n        float4 _6928 = fa_screen_tex.Load(int3(clamp(int2(float2(_6863, _6867) * _648_fa_ct_a.zw), int2(0, 0), int2(_648_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6928.w < 0.5f)\n        {\n            continue;\n        }\n        float _6946 = (dot(_648_fa_ct_fwd.xyz, _6829) + _648_fa_ct_fwd.w) - _6928.x;\n        if ((_6946 > _6793) && (_6946 < _6798))\n        {\n            occ = max(occ, (1.0f - (_6821 * _6821)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6863, 0.5f - _6862), min(_6867, 1.0f - _6867))));\n        }\n    }\n    return 1.0f - (occ * _6779);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7113 = fa_baked_keep(param);\n    if (_7113 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9507 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9507;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7139 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9509 = _7139.color;\n    float _9510 = _7139.attenuation;\n    float _9511 = _7139.shadow;\n    bool _7143 = shadow_always || fa_light_is_area;\n    bool _7150;\n    if (!_7143)\n    {\n        _7150 = _2328_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7150 = _7143;\n    }\n    bool _7159;\n    if (!_7150)\n    {\n        _7159 = dot(seen, _7139.direction) > 0.0f;\n    }\n    else\n    {\n        _7159 = _7150;\n    }\n    bool _7168;\n    if (!_7159)\n    {\n        _7168 = dot(coat, _7139.direction) > 0.0f;\n    }\n    else\n    {\n        _7168 = _7159;\n    }\n    bool _7175;\n    if (_7168)\n    {\n        _7175 = _7139.type == 0;\n    }\n    else\n    {\n        _7175 = _7168;\n    }\n    if (_7175 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7139.direction;\n        float _7186 = fa_shadow_factor(param_5, param_6);\n        _9511 = _7186;\n        _9509 *= _7186;\n    }\n    else\n    {\n        bool _7201;\n        if (_7168)\n        {\n            _7201 = _7139.type != 0;\n        }\n        else\n        {\n            _7201 = _7168;\n        }\n        bool _7207;\n        if (_7201)\n        {\n            _7207 = _9510 > 0.0f;\n        }\n        else\n        {\n            _7207 = _7201;\n        }\n        if (_7207)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7139.direction;\n            float _7226 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9511 = _7226;\n            _9509 *= _7226;\n        }\n    }\n    bool _7240;\n    if (_7168)\n    {\n        _7240 = _648_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7240 = _7168;\n    }\n    bool _7246;\n    if (_7240)\n    {\n        _7246 = _9510 > 0.0f;\n    }\n    else\n    {\n        _7246 = _7240;\n    }\n    if (_7246)\n    {\n        float _7253;\n        if (_7139.type == 0)\n        {\n            _7253 = 1000000000.0f;\n        }\n        else\n        {\n            _7253 = _7139._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7139.direction;\n        float param_18 = _7253;\n        float _7271 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9511 *= _7271;\n        _9509 *= _7271;\n    }\n    float _7284 = _9510;\n    float _7285 = _7284 * _7113;\n    _9510 = _7285;\n    float3 _7289 = _9509;\n    float3 _7290 = _7289 * _7113;\n    _9509 = _7290;\n    LightSample _9526 = { _7139.direction, _7290, _7285, _9511, _7139._distance, _7139.type };\n    return _9526;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7301 = n < 0;\n    bool _7308;\n    if (!_7301)\n    {\n        _7308 = n >= fa_light_count();\n    }\n    else\n    {\n        _7308 = _7301;\n    }\n    if (_7308)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7330 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7330;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5956 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5964 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5967 = int(_5956);\n    int _5970 = int(_5964);\n    float _5980 = _5964 - float(_5970);\n    int _6035 = (_5967 * 9) + _5970;\n    int _6055 = ((_5967 + 1) * 9) + _5970;\n    return lerp(lerp(_6031[_6035], _6031[_6035 + 1], _5980), lerp(_6031[_6055], _6031[_6055 + 1], _5980), _5956 - float(_5967));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _9340 = false;\n    float _9341 = 1.0f;\n    float _9342 = 1.0f;\n    float _9343 = 1.0f;\n    float _9344 = 0.0f;\n    float _9345 = 0.0f;\n    float _9346 = 0.0f;\n    float _9347 = 0.0f;\n    float _9349 = 1.0f;\n    bool _9350 = false;\n    float3 _9351 = 0.0f.xxx;\n    float _9352 = 1.0f;\n    float _9353 = 1.0f;\n    float _9354 = 1.0f;\n    float _9355 = 0.0f;\n    float _9356 = 0.0f;\n    float3 _9357 = float3(1.0f, 0.0f, 0.0f);\n    float3 _9358 = float3(0.0f, 0.0f, 1.0f);\n    float _9359 = 1.0f;\n    float _9360 = 1.0f;\n    bool _9361 = false;\n    float _9362 = 0.0f;\n    float3 _9363 = float3(1.0f, 0.0f, 0.0f);\n    float _9364 = 0.0f;\n    float _9365 = 0.0f;\n    float3 _9366 = 1.0f.xxx;\n    float _9367 = 0.0f;\n    float _6114 = clamp(s.specular, 0.0f, 1.0f);\n    float _6118 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6123 = (_6114 != 1.0f) || (_6118 != 1.5f);\n    bool _6131;\n    if (!_6123)\n    {\n        _6131 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6131 = _6123;\n    }\n    if (_6131)\n    {\n        float _6139 = (_6118 - 1.0f) / (_6118 + 1.0f);\n        f0 = lerp(min((_6139 * _6139).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6114, s.albedo, metallic.xxx);\n        _9341 = lerp(_6114, 1.0f, metallic);\n        _9340 = true;\n    }\n    float _6166 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6166 > 0.0f)\n    {\n        float _6174 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _9344 = _6166;\n        _9345 = _6174;\n        float _6181 = _6174 * _6174;\n        _9346 = _6181;\n        _9347 = _6181 * _6181;\n        float _6193 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _9349 = _6193;\n        _9342 = 1.0f - (_6166 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6193, 0.0f, 1.0f), 5.0f))));\n        _9340 = true;\n    }\n    float3 _6212 = max(s.sheen_color, 0.0f.xxx);\n    float _6221 = max(_6212.x, max(_6212.y, _6212.z));\n    if (_6221 > 0.0f)\n    {\n        float _6229 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _9350 = true;\n        _9351 = _6212;\n        _9352 = _6229;\n        _9353 = _6229 * _6229;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6229;\n        float _6246 = fa_sheen_albedo(param, param_1);\n        _9355 = _6246;\n        _9354 = 1.0f - min(_6221 * _6246, 1.0f);\n        _9340 = true;\n    }\n    _9343 = _9342 * _9354;\n    float _6265 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6265 != 0.0f)\n    {\n        float3 _6280 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6280;\n        if (dot(_6280, _6280) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6292 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6292.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6292.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6292.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6296 = t;\n        float3 _6297 = normalize(_6296);\n        t = _6297;\n        float3 _6322 = normalize((_6297 * cos(s.anisotropy_rotation)) + ((cross(n, _6297) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _9357 = _6322;\n        _9358 = cross(n, _6322);\n        float _6332 = roughness * roughness;\n        float _6338 = lerp(_6332, 1.0f, _6265 * _6265);\n        bool _6340 = _6265 > 0.0f;\n        _9359 = _6340 ? _6338 : _6332;\n        _9360 = _6340 ? _6332 : _6338;\n        _9356 = _6265;\n        _9340 = true;\n    }\n    float _6357 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6357 > 0.0f)\n    {\n        float3 _6372 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6372;\n        if (dot(_6372, _6372) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6383 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6383.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6383.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6383.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6387 = t_1;\n        float3 _6388 = normalize(_6387);\n        t_1 = _6388;\n        float3 _6397 = cross(n, _6388) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _9363 = normalize((t_1 * s.hair_flow.x) + (_6397 * s.hair_flow.y));\n        }\n        else\n        {\n            _9363 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6397 * sin(s.anisotropy_rotation)));\n        }\n        _9361 = true;\n        _9362 = _6357;\n        _9364 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _9365 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _9366 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _9367 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6357;\n        _9340 = true;\n    }\n    FaLayers _9396 = { _9340, _9341, _9342, _9343, _9344, _9345, _9346, _9347, i.world_normal, _9349, _9350, _9351, _9352, _9353, _9354, _9355, _9356, _9357, _9358, _9359, _9360, _9361, _9362, _9363, _9364, _9365, _9366, _9367 };\n    return _9396;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5920 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5923 = _5920.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5923 * _5923, exp2((-9.27999973297119140625f) * ndv)) * _5923) + _5920.y)) + _5920.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5501 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5508 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5515 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5521 = dot(bx.xyz, d);\n    float _5525 = dot(by.xyz, d);\n    float _5529 = dot(bz.xyz, d);\n    float _5535;\n    if (_5521 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5535 = (1.0f - _5501) / _5521;\n    }\n    else\n    {\n        float _5549;\n        if (_5521 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5549 = ((-1.0f) - _5501) / _5521;\n        }\n        else\n        {\n            _5549 = 1000000015047466219876688855040.0f;\n        }\n        _5535 = _5549;\n    }\n    float tx = _5535;\n    float _5566;\n    if (_5525 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5566 = (1.0f - _5508) / _5525;\n    }\n    else\n    {\n        float _5579;\n        if (_5525 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5579 = ((-1.0f) - _5508) / _5525;\n        }\n        else\n        {\n            _5579 = 1000000015047466219876688855040.0f;\n        }\n        _5566 = _5579;\n    }\n    float ty = _5566;\n    float _5595;\n    if (_5529 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5595 = (1.0f - _5515) / _5529;\n    }\n    else\n    {\n        float _5608;\n        if (_5529 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5608 = ((-1.0f) - _5515) / _5529;\n        }\n        else\n        {\n            _5608 = 1000000015047466219876688855040.0f;\n        }\n        _5595 = _5608;\n    }\n    float _5620 = tx;\n    float _5623 = (_5620 > 0.0f) ? _5620 : 1000000015047466219876688855040.0f;\n    tx = _5623;\n    float _5624 = ty;\n    float _5627 = (_5624 > 0.0f) ? _5624 : 1000000015047466219876688855040.0f;\n    ty = _5627;\n    float _5637 = min(_5623, min(_5627, (_5595 > 0.0f) ? _5595 : 1000000015047466219876688855040.0f));\n    if (_5637 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5653 = (fa_world_pos + (d * _5637)) - posw.xyz;\n    float3 _5658;\n    if (dot(_5653, _5653) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5658 = normalize(_5653);\n    }\n    else\n    {\n        _5658 = d;\n    }\n    return _5658;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5315 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5318 = _5315.x;\n    float _5320 = _5315.z;\n    float2 e = float2(_5318, _5320);\n    if (_5315.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5320)) * ((_5318 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5318)) * ((_5320 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5354_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5354_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5367;\n    if (lv == 0)\n    {\n        _5367 = 0.0f;\n    }\n    else\n    {\n        _5367 = res + 2.0f;\n    }\n    float _5377;\n    if (lv == 0)\n    {\n        _5377 = 0.0f;\n    }\n    else\n    {\n        _5377 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5367, _5377)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5423;\n    if (res > 64.5f)\n    {\n        _5423 = 5.0f;\n    }\n    else\n    {\n        _5423 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5438 = clamp(rough, 0.0f, 1.0f) * (_5423 - 1.0f);\n    int _5445 = int(min(floor(_5438), _5423 - 2.0f));\n    float _5450 = _5438 - float(_5445);\n    float3 param = d;\n    float2 _5454 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5445;\n    float2 param_4 = _5454;\n    float3 _5464 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5450 < 0.00200000009499490261077880859375f)\n    {\n        return _5464;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5445 + 1;\n    float2 param_8 = _5454;\n    return lerp(_5464, fa_probe_level(param_5, param_6, param_7, param_8), _5450.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_648_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5684 = (1.0f - _648_fa_rpa_tile.w) - _648_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5688 = _5684 > 0.0005000000237487256526947021484375f;\n    bool _5694;\n    if (_5688)\n    {\n        _5694 = _648_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5694 = _5688;\n    }\n    if (_5694)\n    {\n        float _5700 = rough * rough;\n        float _5729 = 0.60000002384185791015625f * _5700;\n        outc = lerp(lerp(_648_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_648_fa_env_horizon.xyz, _648_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5700)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5729, 0.0500000007450580596923828125f + _5729, d.y).xxx), ((_648_fa_env_sky.xyz + _648_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5700 * 0.60000002384185791015625f).xxx) * _5684;\n    }\n    float4 _5794;\n    float4 _5815;\n    float4 _5829;\n    float4 _5843;\n    float4 _5857;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _648_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5684;\n        bool _5784;\n        if (_5688)\n        {\n            _5784 = _648_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5784 = _5688;\n        }\n        bool run = _5784;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5794 = _648_fa_rpa_tile;\n            }\n            else\n            {\n                _5794 = _648_fa_rpb_tile;\n            }\n            origin = _5794.xy;\n            res = _5794.z;\n            wgt = _5794.w;\n            run = _5794.w > 0.0f;\n            if (t == 1)\n            {\n                _5815 = _648_fa_rpa_pos;\n            }\n            else\n            {\n                _5815 = _648_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5829 = _648_fa_rpa_bx;\n            }\n            else\n            {\n                _5829 = _648_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5843 = _648_fa_rpa_by;\n            }\n            else\n            {\n                _5843 = _648_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5857 = _648_fa_rpa_bz;\n            }\n            else\n            {\n                _5857 = _648_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5815;\n                float4 param_2 = _5829;\n                float4 param_3 = _5843;\n                float4 param_4 = _5857;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6476 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6476, _6476) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6476), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6504;\n            if (L.aniso >= 0.0f)\n            {\n                _6504 = L.b;\n            }\n            else\n            {\n                _6504 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6504, v), _6504), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6535 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6535.x) + (L.f90.xxx * _6535.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6605 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6605.x) + _6605.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6666 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6670 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6681 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6681;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6666;\n    float param_5 = _6670;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6666.xxx);\n    FaLayers _6698 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6698;\n    float3 param_8 = _6681;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6670;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7399 = fa_light_unshadowed(param, param_1);\n        float _7407 = dot(_7399.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7407 > bestPower)\n        {\n            bestPower = _7407;\n            best = n;\n        }\n    }\n    float3 lit = (_648_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7436 = fa_light(param_2, param_3);\n        float _7444;\n        if (dot(s.normal, _7436.direction) > 0.5f)\n        {\n            _7444 = 1.0f;\n        }\n        else\n        {\n            _7444 = _7450_dark;\n        }\n        lit += ((s.albedo * _7436.color) * _7444);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7450_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2328_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2328_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4612 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4615;\n            if (_4612 == 0)\n            {\n                _4615 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4623;\n                if (_4612 == 1)\n                {\n                    _4623 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4631;\n                    if (_4612 == 2)\n                    {\n                        _4631 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4639;\n                        if (_4612 == 3)\n                        {\n                            _4639 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4649 = (_4612 == 4).xxx;\n                            _4639 = float3(_4649.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4649.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4649.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4631 = _4639;\n                    }\n                    _4623 = _4631;\n                }\n                _4615 = _4623;\n            }\n            paint = lerp(_4615, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4671 = int(_2328_fa_shadow_cfg.x + 0.5f);\n    float _4681 = dot(world - _2328_fa_shadow_eye.xyz, _2328_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4684 = _4671 > 0;\n    bool _4693;\n    if (_4684)\n    {\n        int param = _4671 - 1;\n        _4693 = _4681 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4693 = _4684;\n    }\n    if (_4693)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4697 = _4671 > 1;\n        bool _4704;\n        if (_4697)\n        {\n            _4704 = _4681 > _2328_fa_shadow_split.x;\n        }\n        else\n        {\n            _4704 = _4697;\n        }\n        if (_4704)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4708 = _4671 > 2;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4681 > _2328_fa_shadow_split.y;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4719 = _4671 > 3;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4681 > _2328_fa_shadow_split.z;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7543 = int2(frag) & int2(3, 3);\n    int _7546 = _7543.x;\n    int _7549 = _7543.y;\n    int _7550 = _7549 & 1;\n    int _7563 = _7549 >> 1;\n    return (float((4 * ((2 * ((_7546 & 1) ^ _7550)) + _7550)) + ((2 * ((_7546 >> 1) ^ _7563)) + _7563)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7586 = _648_fa_retro.z > 0.5f;\n    if (_7586)\n    {\n        float3 param = c;\n        float3 _7591 = fa_linear_to_srgb(param);\n        c = _7591;\n    }\n    float _7596 = exp2(_648_fa_retro.x) - 1.0f;\n    float _7601;\n    if (_648_fa_retro.y > 0.5f)\n    {\n        float _7611;\n        if (gl_FragCoord.x >= _648_fa_stereo_px.x)\n        {\n            _7611 = _648_fa_stereo_px.x;\n        }\n        else\n        {\n            _7611 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7611, 0.0f);\n        _7601 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7601 = 0.5f;\n    }\n    c = floor((c * _7596) + _7601.xxx) / _7596.xxx;\n    if (_7586)\n    {\n        float3 param_2 = c;\n        float3 _7641 = fa_srgb_to_linear(param_2);\n        c = _7641;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9111 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9111 = -_9111;\n    }\n    float2 param = fa_uv;\n    float2 _8679 = fa_retro_uv(param);\n    bool _8686 = _648_fa_stereo_px.x > 0.0f;\n    bool _8694;\n    if (_8686)\n    {\n        _8694 = gl_FragCoord.x >= _648_fa_stereo_px.x;\n    }\n    else\n    {\n        _8694 = _8686;\n    }\n    float4 _8695;\n    if (_8694)\n    {\n        _8695 = _648_fa_camera_pos_r;\n    }\n    else\n    {\n        _8695 = _648_fa_camera_pos;\n    }\n    float3 _8707 = normalize(_8695.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9124 = { fa_world_pos, _9111, fa_world_tangent, _8679, fa_vertex_color, _8707, gl_FrontFacing };\n    SurfaceInput param_2 = _9124;\n    Surface _8715 = fa_standard_surface(param_2);\n    float3 _9142 = _8715.albedo;\n    float _9143 = _8715.alpha;\n    float3 _9144 = _8715.normal;\n    float _9145 = _8715.metallic;\n    float _9146 = _8715.roughness;\n    float _9147 = _8715.occlusion;\n    float3 _9148 = _8715.emission;\n    float _9149 = _8715.clearcoat;\n    float _9150 = _8715.clearcoat_roughness;\n    float3 _9151 = _8715.sheen_color;\n    float _9152 = _8715.sheen_roughness;\n    float _9153 = _8715.anisotropy;\n    float _9154 = _8715.anisotropy_rotation;\n    float _9155 = _8715.specular;\n    float _9156 = _8715.ior;\n    float3 _9157 = _8715.specular_color;\n    float _9158 = _8715.transmission;\n    float _9159 = _8715.thickness;\n    float3 _9160 = _8715.attenuation_color;\n    float _9161 = _8715.attenuation_distance;\n    float _9162 = _8715.hair;\n    float _9163 = _8715.hair_shift;\n    float _9164 = _8715.hair_secondary_shift;\n    float3 _9165 = _8715.hair_secondary_color;\n    float _9166 = _8715.hair_wrap;\n    float2 _9167 = _8715.hair_flow;\n    SurfaceInput _9132 = { fa_world_pos, _9111, fa_world_tangent, _8679, fa_vertex_color, _8707, gl_FrontFacing };\n    SurfaceInput param_3 = _9132;\n    Surface param_4 = _8715;\n    surface(param_3, param_4);\n    _9142 = param_4.albedo;\n    _9143 = param_4.alpha;\n    _9144 = param_4.normal;\n    _9145 = param_4.metallic;\n    _9146 = param_4.roughness;\n    _9147 = param_4.occlusion;\n    _9148 = param_4.emission;\n    _9149 = param_4.clearcoat;\n    _9150 = param_4.clearcoat_roughness;\n    _9151 = param_4.sheen_color;\n    _9152 = param_4.sheen_roughness;\n    _9153 = param_4.anisotropy;\n    _9154 = param_4.anisotropy_rotation;\n    _9155 = param_4.specular;\n    _9156 = param_4.ior;\n    _9157 = param_4.specular_color;\n    _9158 = param_4.transmission;\n    _9159 = param_4.thickness;\n    _9160 = param_4.attenuation_color;\n    _9161 = param_4.attenuation_distance;\n    _9162 = param_4.hair;\n    _9163 = param_4.hair_shift;\n    _9164 = param_4.hair_secondary_shift;\n    _9165 = param_4.hair_secondary_color;\n    _9166 = param_4.hair_wrap;\n    _9167 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9111;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9142 = param_7;\n    _9144 = param_8;\n    if (_648_fa_emissive.w < 0.5f)\n    {\n        Surface _9273 = { _9142, _9143, _9144, _9145, _9146, _9147, _9148, _9149, _9150, _9151, _9152, _9153, _9154, _9155, _9156, _9157, _9158, _9159, _9160, _9161, _9162, _9163, _9164, _9165, _9166, _9167 };\n        Surface param_9 = _9273;\n        float3 param_10 = _9111;\n        fa_apply_weather(param_9, param_10);\n        _9142 = param_9.albedo;\n        _9143 = param_9.alpha;\n        _9144 = param_9.normal;\n        _9145 = param_9.metallic;\n        _9146 = param_9.roughness;\n        _9147 = param_9.occlusion;\n        _9148 = param_9.emission;\n        _9149 = param_9.clearcoat;\n        _9150 = param_9.clearcoat_roughness;\n        _9151 = param_9.sheen_color;\n        _9152 = param_9.sheen_roughness;\n        _9153 = param_9.anisotropy;\n        _9154 = param_9.anisotropy_rotation;\n        _9155 = param_9.specular;\n        _9156 = param_9.ior;\n        _9157 = param_9.specular_color;\n        _9158 = param_9.transmission;\n        _9159 = param_9.thickness;\n        _9160 = param_9.attenuation_color;\n        _9161 = param_9.attenuation_distance;\n        _9162 = param_9.hair;\n        _9163 = param_9.hair_shift;\n        _9164 = param_9.hair_secondary_shift;\n        _9165 = param_9.hair_secondary_color;\n        _9166 = param_9.hair_wrap;\n        _9167 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_648_fa_emissive.w > 0.5f)\n    {\n        result = _9142;\n    }\n    else\n    {\n        float3 _8766 = _9144;\n        float3 _8767 = normalize(_8766);\n        _9144 = _8767;\n        SurfaceInput _9140 = { fa_world_pos, _9111, fa_world_tangent, _8679, fa_vertex_color, _8707, gl_FrontFacing };\n        SurfaceInput param_11 = _9140;\n        Surface _9326 = { _9142, _9143, _8767, _9145, _9146, _9147, _9148, _9149, _9150, _9151, _9152, _9153, _9154, _9155, _9156, _9157, _9158, _9159, _9160, _9161, _9162, _9163, _9164, _9165, _9166, _9167 };\n        Surface param_12 = _9326;\n        float3 _8778 = lighting(param_11, param_12);\n        result = _8778;\n    }\n    float3 _8782 = result;\n    float3 _8783 = _8782 + _9148;\n    result = _8783;\n    float3 param_13 = _8783;\n    float3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _8792 = _648_fa_fog.w > 0.0f;\n    bool _8799;\n    if (!_8792)\n    {\n        _8799 = _648_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _8799 = _8792;\n    }\n    if (_8799)\n    {\n        bool _8815;\n        if (_8686)\n        {\n            _8815 = gl_FragCoord.x >= _648_fa_stereo_px.x;\n        }\n        else\n        {\n            _8815 = _8686;\n        }\n        float4 _8816;\n        if (_8815)\n        {\n            _8816 = _648_fa_camera_pos_r;\n        }\n        else\n        {\n            _8816 = _648_fa_camera_pos;\n        }\n        float3 _8826 = fa_world_pos - _8816.xyz;\n        float _8832 = dot(_8826, _648_fa_fog_c.xyz);\n        bool _8836 = _648_fa_fog_c.w > 0.5f;\n        float _8837;\n        if (_8836)\n        {\n            _8837 = _8832;\n        }\n        else\n        {\n            _8837 = length(_8826);\n        }\n        float _8849 = _8837 - _648_fa_fog_b.x;\n        if (_8849 > 0.0f)\n        {\n            float _8858 = _648_fa_fog.w * _8849;\n            float tau = _8858 * _8858;\n            if (_648_fa_fog_b.y > 0.0f)\n            {\n                float _8874;\n                if (_8836)\n                {\n                    _8874 = fa_world_pos.y - (_648_fa_fog_c.y * _8832);\n                }\n                else\n                {\n                    bool _8894;\n                    if (_8686)\n                    {\n                        _8894 = gl_FragCoord.x >= _648_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8894 = _8686;\n                    }\n                    float4 _8895;\n                    if (_8894)\n                    {\n                        _8895 = _648_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8895 = _648_fa_camera_pos;\n                    }\n                    _8874 = _8895.y;\n                }\n                float _8914 = lerp(_8874, fa_world_pos.y, clamp(_648_fa_fog_b.x / _8837, 0.0f, 1.0f));\n                float _8918 = fa_world_pos.y - _8914;\n                float _8923 = _8914 - _648_fa_fog_b.z;\n                float _8928 = fa_world_pos.y - _648_fa_fog_b.z;\n                bool _8931 = _8923 <= 0.0f;\n                bool _8932 = !_8931;\n                bool _8938;\n                if (_8932)\n                {\n                    _8938 = _648_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8938 = _8931;\n                }\n                float _8939;\n                if (_8938)\n                {\n                    _8939 = _648_fa_fog_b.y;\n                }\n                else\n                {\n                    _8939 = _648_fa_fog_b.y * exp(-min(_648_fa_fog_b.w * _8923, 80.0f));\n                }\n                bool _8966;\n                if (_8932)\n                {\n                    _8966 = _648_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8966 = _8931;\n                }\n                float _8967;\n                if (_8966)\n                {\n                    _8967 = _648_fa_fog_b.y * _8923;\n                }\n                else\n                {\n                    _8967 = (_648_fa_fog_b.y * (1.0f - exp(-min(_648_fa_fog_b.w * _8923, 80.0f)))) / _648_fa_fog_b.w;\n                }\n                bool _8992 = _8928 <= 0.0f;\n                bool _8999;\n                if (!_8992)\n                {\n                    _8999 = _648_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8999 = _8992;\n                }\n                float _9000;\n                if (_8999)\n                {\n                    _9000 = _648_fa_fog_b.y * _8928;\n                }\n                else\n                {\n                    _9000 = (_648_fa_fog_b.y * (1.0f - exp(-min(_648_fa_fog_b.w * _8928, 80.0f)))) / _648_fa_fog_b.w;\n                }\n                float _9027;\n                if (abs(_8918) < 0.001000000047497451305389404296875f)\n                {\n                    _9027 = _8939;\n                }\n                else\n                {\n                    _9027 = (_9000 - _8967) / _8918;\n                }\n                tau += (_8849 * max(_9027, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_648_fa_retro.w > 0.5f)\n            {\n                f = clamp((_8837 - _648_fa_retro_b.x) / max(_648_fa_retro_b.y - _648_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _648_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_648_fa_retro.x > 0.0f)\n    {\n        float3 param_15 = result;\n        float3 _9097 = fa_retro_depth(param_15);\n        result = _9097;\n    }\n    fa_frag_color = float4(result, _9143);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_648",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2328",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7450",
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_648",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2328",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7450",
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
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_648",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2328",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7450",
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
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_648",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2328",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7450",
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
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    float4 _274 = (_1023 * _199_fa_base_color) * i.vertex_color;\n    float3 _966 = i.world_normal;\n    float2 _989 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = _199_fa_layers_a.x;\n    float _972 = _199_fa_layers_a.y;\n    float _975 = _199_fa_layers_a.z;\n    float _974 = _199_fa_layers_b.w;\n    float _977 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    Surface _1016 = { _274.xyz, _274.w, _966, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _971, _972, _199_fa_layers_b.xyz, _974, _975, _199_fa_layers_a.w, _977, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _989 };\n    return _1016;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _837 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _850 = { fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _850;\n    SurfaceInput _858 = { fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _858;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
    }
  }
}
