{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6073[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _9929 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _655_fa_camera_pos : packoffset(c0);\n    float4 _655_fa_ambient : packoffset(c1);\n    float4 _655_fa_base_color : packoffset(c2);\n    float4 _655_fa_emissive : packoffset(c3);\n    float4 _655_fa_model_emissive : packoffset(c4);\n    float4 _655_fa_pbr : packoffset(c5);\n    float4 _655_fa_maps : packoffset(c6);\n    float4 _655_fa_fog : packoffset(c7);\n    float4 _655_fa_fog_b : packoffset(c8);\n    float4 _655_fa_fog_c : packoffset(c9);\n    float4 _655_fa_counts : packoffset(c10);\n    float4 _655_fa_env_sky : packoffset(c11);\n    float4 _655_fa_env_horizon : packoffset(c12);\n    float4 _655_fa_time : packoffset(c13);\n    float4 _655_fa_cl_vpx : packoffset(c14);\n    float4 _655_fa_cl_vpy : packoffset(c15);\n    float4 _655_fa_cl_vpw : packoffset(c16);\n    float4 _655_fa_cl_fwd : packoffset(c17);\n    float4 _655_fa_cl_grid : packoffset(c18);\n    float4 _655_fa_cl_info : packoffset(c19);\n    float4 _655_fa_layers_a : packoffset(c20);\n    float4 _655_fa_layers_b : packoffset(c21);\n    float4 _655_fa_layers_c : packoffset(c22);\n    float4 _655_fa_layers_d : packoffset(c23);\n    float4 _655_fa_ct_a : packoffset(c24);\n    float4 _655_fa_ct_b : packoffset(c25);\n    float4 _655_fa_ct_vpx : packoffset(c26);\n    float4 _655_fa_ct_vpy : packoffset(c27);\n    float4 _655_fa_ct_vpw : packoffset(c28);\n    float4 _655_fa_ct_fwd : packoffset(c29);\n    float4 _655_fa_tr_a : packoffset(c30);\n    float4 _655_fa_tr_b : packoffset(c31);\n    float4 _655_fa_probe_sh[9] : packoffset(c32);\n    float4 _655_fa_atlas : packoffset(c41);\n    float4 _655_fa_rpa_tile : packoffset(c42);\n    float4 _655_fa_rpa_pos : packoffset(c43);\n    float4 _655_fa_rpa_bx : packoffset(c44);\n    float4 _655_fa_rpa_by : packoffset(c45);\n    float4 _655_fa_rpa_bz : packoffset(c46);\n    float4 _655_fa_rpb_tile : packoffset(c47);\n    float4 _655_fa_rpb_pos : packoffset(c48);\n    float4 _655_fa_rpb_bx : packoffset(c49);\n    float4 _655_fa_rpb_by : packoffset(c50);\n    float4 _655_fa_rpb_bz : packoffset(c51);\n    float4 _655_fa_gi : packoffset(c52);\n    float4 _655_fa_gi_px : packoffset(c53);\n    float4 _655_fa_retro : packoffset(c54);\n    float4 _655_fa_retro_b : packoffset(c55);\n    float4 _655_fa_layers_e : packoffset(c56);\n    float4 _655_fa_layers_f : packoffset(c57);\n    float4 _655_fa_leaf_a : packoffset(c58);\n    float4 _655_fa_leaf_b : packoffset(c59);\n    float4 _655_fa_weather : packoffset(c60);\n    float4 _655_fa_weather2 : packoffset(c61);\n    float4 _655_fa_weather3 : packoffset(c62);\n    float4 _655_fa_weather4 : packoffset(c63);\n    float4 _655_fa_camera_pos_r : packoffset(c64);\n    float4 _655_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2370_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2370_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2370_fa_shadow_info[4] : packoffset(c20);\n    float4 _2370_fa_shadow_split : packoffset(c24);\n    float4 _2370_fa_shadow_cfg : packoffset(c25);\n    float4 _2370_fa_shadow_bias : packoffset(c26);\n    float4 _2370_fa_shadow_eye : packoffset(c27);\n    float4 _2370_fa_shadow_fwd : packoffset(c28);\n    float4 _2370_fa_shadow_lcfg : packoffset(c29);\n    float4 _2370_fa_vsm_win[12] : packoffset(c30);\n    float4 _2370_fa_vsm_ax : packoffset(c42);\n    float4 _2370_fa_vsm_ay : packoffset(c43);\n    float4 _2370_fa_vsm_az : packoffset(c44);\n    float4 _2370_fa_vsm_sel : packoffset(c45);\n    float4 _2370_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7461_dark : packoffset(c0);\n    float _7461_fa_pad0 : packoffset(c0.y);\n    float _7461_fa_pad1 : packoffset(c0.z);\n    float _7461_fa_pad2 : packoffset(c0.w);\n    float _7461_skyAmount : packoffset(c1);\n    float _7461_fa_pad3 : packoffset(c1.y);\n    float _7461_fa_pad4 : packoffset(c1.z);\n    float _7461_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7538;\n    if (_655_fa_retro_b.z > 0.5f)\n    {\n        _7538 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7538 = uv;\n    }\n    return _7538;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1632 = _655_fa_cl_info.x < 0.0f;\n    bool _1639;\n    if (!_1632)\n    {\n        _1639 = _655_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1639 = _1632;\n    }\n    bool _1647;\n    if (!_1639)\n    {\n        _1647 = _655_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1647 = _1639;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _655_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = _655_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    if (_1661)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1671 = float4(world_pos, 1.0f);\n    float _1677 = dot(_655_fa_cl_vpw, _1671);\n    if (!(_1677 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1699 = float2(dot(_655_fa_cl_vpx, _1671), dot(_655_fa_cl_vpy, _1671)) / _1677.xx;\n    int _1703 = int(_655_fa_cl_grid.x);\n    int _1707 = int(_655_fa_cl_grid.y);\n    int param = (int(_655_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_655_fa_cl_fwd.xyz, world_pos) + _655_fa_cl_fwd.w, _655_fa_cl_grid.w) / _655_fa_cl_grid.w) * _655_fa_cl_grid.z)), 0, int(_655_fa_cl_info.y) - 1) * _1707) + clamp(int(floor(((_1699.y * 0.5f) + 0.5f) * _655_fa_cl_grid.y)), 0, _1707 - 1)) * _1703)) + clamp(int(floor(((_1699.x * 0.5f) + 0.5f) * _655_fa_cl_grid.x)), 0, _1703 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1783 = fa_cluster_texel(param);\n    return int2(int(_1783.x), int(_1783.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7070 = dot(_655_fa_ct_fwd.xyz, world_pos) + _655_fa_ct_fwd.w;\n    float _7073 = fwidth(_7070);\n    bool _7076 = _655_fa_ct_b.y > 0.5f;\n    bool _7083;\n    if (!_7076)\n    {\n        _7083 = _655_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7083 = _7076;\n    }\n    if (_7083)\n    {\n        fa_rt_slope = min(1.5f * _7073, 0.100000001490116119384765625f * _7070);\n    }\n    fa_cl_ndir = int(_655_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7098 = fa_cluster_lookup(param);\n    fa_cl_slot = _7098.x;\n    fa_cl_local = _7098.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7522 = fa_linear_to_srgb(param);\n        c = _7522;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7530 = fa_srgb_to_linear(param_1);\n            c = _7530;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _461;\n    if (i.front_facing)\n    {\n        _461 = i.world_normal;\n    }\n    else\n    {\n        _461 = -i.world_normal;\n    }\n    float3 _485 = normalize(i.world_tangent.xyz - (_461 * dot(_461, i.world_tangent.xyz)));\n    float3 _513 = normalize(((_485 * m.x) + ((cross(_461, _485) * i.world_tangent.w) * m.y)) + (_461 * m.z));\n    float3 _516;\n    if (i.front_facing)\n    {\n        _516 = _513;\n    }\n    else\n    {\n        _516 = -_513;\n    }\n    return _516;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    float param = _655_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7684 = fa_tex_fix(param_2, param_3);\n    float4 _9860 = base_t;\n    _9860.x = _7684.x;\n    _9860.y = _7684.y;\n    _9860.z = _7684.z;\n    base_t = _9860;\n    float4 _7698 = (_9860 * _655_fa_base_color) * i.vertex_color;\n    float3 _9568 = i.world_normal;\n    float2 _9591 = 0.0f.xx;\n    if (_655_fa_maps.z > 0.5f)\n    {\n        float param_4 = _655_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7733 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7733 * 2.0f) - 1.0f.xxx;\n        bool _7740 = _655_fa_layers_f.w > 0.5f;\n        bool _7747;\n        if (_7740)\n        {\n            _7747 = _655_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7747 = _7740;\n        }\n        if (_7747)\n        {\n            _9591 = m.xy;\n        }\n        else\n        {\n            float3 _7756 = m;\n            float2 _7758 = _7756.xy * _655_fa_maps.x;\n            float3 _9868 = _7756;\n            _9868.x = _7758.x;\n            _9868.y = _7758.y;\n            m = _9868;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9868;\n            _9568 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    float param_10 = _655_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7788 = fa_tex_fix(param_12, param_13);\n    float4 _9871 = mrt;\n    _9871.x = _7788.x;\n    _9871.y = _7788.y;\n    _9871.z = _7788.z;\n    mrt = _9871;\n    float4 _7818 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    float param_14 = _655_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7818.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7829 = fa_tex_fix(param_16, param_17);\n    float param_18 = _655_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7861 = fa_tex_fix(param_20, param_21);\n    float _9573 = _655_fa_layers_a.x;\n    float _9574 = _655_fa_layers_a.y;\n    float _9577 = _655_fa_layers_a.z;\n    float _9576 = _655_fa_layers_b.w;\n    float _9579 = _655_fa_layers_c.x;\n    if (_655_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_655_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9573 *= _7829.y;\n            _9574 *= _7829.z;\n            _9576 *= _7818.w;\n        }\n        if (_655_fa_layers_c.z > 1.5f)\n        {\n            _9577 *= mrt.x;\n            _9579 *= mrt.w;\n        }\n    }\n    Surface _9618 = { _7698.xyz, _7698.w, _9568, clamp(_655_fa_pbr.x * _7788.z, 0.0f, 1.0f), clamp(_655_fa_pbr.y * _7788.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_655_fa_maps.y * (_7829.x - 1.0f)), _655_fa_emissive.xyz + (_655_fa_model_emissive.xyz * _7861), _9573, _9574, _655_fa_layers_b.xyz, _9576, _9577, _655_fa_layers_a.w, _9579, _655_fa_layers_c.y, _655_fa_layers_d.xyz, _655_fa_tr_a.x, _655_fa_tr_a.y, _655_fa_tr_b.xyz, _655_fa_tr_a.z, _655_fa_layers_e.x, _655_fa_layers_e.y, _655_fa_layers_e.z, _655_fa_layers_f.xyz, _655_fa_layers_e.w, _9591 };\n    return _9618;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1863 = rect.zw - rect.xy;\n    float2 _1867 = _1863 * atlas;\n    float2 _1871 = ddx * _1867;\n    float2 _1875 = ddy * _1867;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1863), clamp(0.5f * log2(max(max(dot(_1871, _1871), dot(_1875, _1875)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1908 = _655_fa_counts.y < 0.5f;\n    bool _1915;\n    if (!_1908)\n    {\n        _1915 = _655_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1915 = _1908;\n    }\n    if (_1915)\n    {\n        return;\n    }\n    float3 _1921 = ddx(world_pos);\n    float3 _1924 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1928 = fa_cluster_texel(param);\n    int _1932 = int(_1928.w);\n    if (_1932 < 1)\n    {\n        return;\n    }\n    int _1942 = int(_655_fa_counts.y + 0.5f);\n    int param_1 = _1942;\n    float4 _1946 = fa_light_texel(param_1);\n    float2 _1949 = _1946.yz;\n    int _1953 = int(_1946.w);\n    int param_2 = _1942 + 1;\n    float4 _1958 = fa_light_texel(param_2);\n    float _1959 = _1958.x;\n    int _1965 = int(_655_fa_counts.w + 0.5f) - 1;\n    int _1969 = int(_1928.z);\n    float3 _2234;\n    for (int k = 0; k < _1932; k++)\n    {\n        int _1982 = _1969 + k;\n        int param_3 = _1953 + (_1982 >> 2);\n        int _1999 = (_1942 + 2) + (int(fa_light_texel(param_3)[_1982 & 3]) * 7);\n        int param_4 = _1999 + 6;\n        float4 _2004 = fa_light_texel(param_4);\n        if (((int(_2004.w + 0.5f) >> _1965) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1999;\n        float4 _2019 = fa_light_texel(param_5);\n        int param_6 = _1999 + 1;\n        float4 _2024 = fa_light_texel(param_6);\n        int param_7 = _1999 + 2;\n        float4 _2029 = fa_light_texel(param_7);\n        float3 _2032 = _2019.xyz;\n        float _2037 = dot(_2032, world_pos) + _2019.w;\n        float3 _2039 = _2024.xyz;\n        float _2044 = dot(_2039, world_pos) + _2024.w;\n        float3 _2046 = _2029.xyz;\n        float _2051 = dot(_2046, world_pos) + _2029.w;\n        bool _2056 = abs(_2037) > 0.5f;\n        bool _2064;\n        if (!_2056)\n        {\n            _2064 = abs(_2044) > 0.5f;\n        }\n        else\n        {\n            _2064 = _2056;\n        }\n        bool _2072;\n        if (!_2064)\n        {\n            _2072 = abs(_2051) > 0.5f;\n        }\n        else\n        {\n            _2072 = _2064;\n        }\n        if (_2072)\n        {\n            continue;\n        }\n        float _2087 = clamp(dot(geo_normal, normalize(_2046)) * _2004.z, 0.0f, 1.0f);\n        if (_2087 <= 0.0f)\n        {\n            continue;\n        }\n        float _2107 = (clamp((0.5f - abs(_2051)) * 10.0f, 0.0f, 1.0f) * _2087) * _2004.x;\n        float2 _2115 = float2(_2037 + 0.5f, 0.5f - _2044);\n        float2 _2125 = float2(dot(_2032, _1921), dot(_2039, _1921));\n        float2 _2135 = float2(dot(_2032, _1924), dot(_2039, _1924));\n        int param_8 = _1999 + 5;\n        float4 _2140 = fa_light_texel(param_8);\n        int param_9 = _1999 + 3;\n        float4 _2145 = fa_light_texel(param_9);\n        int param_10 = _1999 + 4;\n        float4 _2150 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2140.xyz;\n        bool _2160 = _2145.z > _2145.x;\n        if (_2160)\n        {\n            float4 param_11 = _2145;\n            float2 param_12 = _2115;\n            float2 param_13 = _1949;\n            float2 param_14 = _2125;\n            float2 param_15 = _2135;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1959 > 0.5f) && (_1959 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2186 = fa_dc_to_linear(param_16);\n                float4 _9669 = tx;\n                _9669.x = _2186.x;\n                _9669.y = _2186.y;\n                _9669.z = _2186.z;\n                tx = _9669;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2107 * tex_a) * _2140.w, 0.0f, 1.0f).xxx);\n        if (_2150.z > _2150.x)\n        {\n            float4 param_17 = _2150;\n            float2 param_18 = _2115;\n            float2 param_19 = _1949;\n            float2 param_20 = _2125;\n            float2 param_21 = _2135;\n            float4 _2230 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1959 > 1.5f)\n            {\n                float3 param_22 = _2230.xyz;\n                float3 _2240 = fa_dc_to_srgb(param_22);\n                _2234 = _2240;\n            }\n            else\n            {\n                _2234 = _2230.xyz;\n            }\n            float3 _2249 = (_2234 * 2.0f) - 1.0f.xxx;\n            float2 _2254 = _2249.xy * _2004.y;\n            float3 _2276 = (normalize(_2032) * _2254.x) + (normalize(_2039) * _2254.y);\n            float3 _2279 = normalize(normal);\n            normal = normalize(lerp(_2279, normalize((_2279 * max(_2249.z, 0.0500000007450580596923828125f)) + (_2276 - (_2279 * dot(_2279, _2276)))), clamp(_2107 * (_2160 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8192 = ix < org.x;\n    bool _8201;\n    if (!_8192)\n    {\n        _8201 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8201 = _8192;\n    }\n    bool _8209;\n    if (!_8201)\n    {\n        _8209 = iz < org.y;\n    }\n    else\n    {\n        _8209 = _8201;\n    }\n    bool _8218;\n    if (!_8209)\n    {\n        _8218 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8218 = _8209;\n    }\n    if (_8218)\n    {\n        return 0.0f;\n    }\n    int _8228 = ((ix & 31) * 32) + (iz & 31);\n    int _8233 = base + (_8228 >> 2);\n    float4 _8244 = fa_light_tex.Load(int3(int2(_8233 & 1023, _8233 >> 10), 0));\n    int _8247 = _8228 & 3;\n    float _8251;\n    if (_8247 == 0)\n    {\n        _8251 = _8244.x;\n    }\n    else\n    {\n        float _8259;\n        if (_8247 == 1)\n        {\n            _8259 = _8244.y;\n        }\n        else\n        {\n            float _8267;\n            if (_8247 == 2)\n            {\n                _8267 = _8244.z;\n            }\n            else\n            {\n                _8267 = _8244.w;\n            }\n            _8259 = _8267;\n        }\n        _8251 = _8259;\n    }\n    return float(y < (_8251 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_655_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8297 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8302 = _8297.xz - 0.5f.xx;\n    float2 _8305 = floor(_8302);\n    float2 _8309 = _8302 - _8305;\n    int _8313 = int(_8305.x);\n    int _8317 = int(_8305.y);\n    int _8321 = int(_655_fa_weather3.x);\n    int2 _8329 = int2(int(_655_fa_weather3.y), int(_655_fa_weather3.z));\n    int param = _8313;\n    int param_1 = _8317;\n    float _8337 = _8297.y;\n    float param_2 = _8337;\n    int param_3 = _8321;\n    int2 param_4 = _8329;\n    int _8345 = _8313 + 1;\n    int param_5 = _8345;\n    int param_6 = _8317;\n    float param_7 = _8337;\n    int param_8 = _8321;\n    int2 param_9 = _8329;\n    int _8359 = _8317 + 1;\n    int param_10 = _8313;\n    int param_11 = _8359;\n    float param_12 = _8337;\n    int param_13 = _8321;\n    int2 param_14 = _8329;\n    int param_15 = _8345;\n    int param_16 = _8359;\n    float param_17 = _8337;\n    int param_18 = _8321;\n    int2 param_19 = _8329;\n    float _8389 = _8309.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8389), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8389), _8309.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _655_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7979 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7989 = _7979 + dot(_7979, _7979.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7989.x + _7989.y) * _7989.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8003 = floor(p);\n    float2 _8006 = frac(p);\n    float2 _8014 = (_8006 * _8006) * (3.0f.xx - (_8006 * 2.0f));\n    float2 _8019 = mod(_8003, period.xx);\n    float2 _8026 = mod(_8003 + 1.0f.xx, period.xx);\n    float2 param = _8019;\n    float2 param_1 = float2(_8026.x, _8019.y);\n    float _8038 = _8014.x;\n    float2 param_2 = float2(_8019.x, _8026.y);\n    float2 param_3 = _8026;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8038), lerp(fa_hash21(param_2), fa_hash21(param_3), _8038), _8014.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8081 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8081 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8089 = xz * 3.0f;\n    float2 _8095 = mod(floor(_8089), 3840.0f.xx);\n    float2 param = _8095 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8113 = frac(_8089) - 0.5f.xx;\n    float2 param_1 = _8095 + 3.0f.xx;\n    float2 param_2 = _8095 + 29.0f.xx;\n    float2 _8131 = _8113 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8095 + 17.0f.xx;\n    float _8143 = frac((_655_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8146 = length(_8131);\n    float _8151 = _8146 - (_8143 * 0.3499999940395355224609375f);\n    return (_8131 / max(_8146, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8151 * 70.0f) * (((1.0f - _8143) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8151)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8113.x), abs(_8113.y))))) * _8081);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8405 = clamp(_655_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8405;\n    float _8409 = clamp(_655_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8409;\n    float _8413 = clamp(_655_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8413;\n    if (((_8405 <= 0.0f) && (_8409 <= 0.0f)) && (_8413 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8431 = 1.0f - fa_shelter(param);\n    float _8433 = wet;\n    float _8434 = _8433 * _8431;\n    wet = _8434;\n    float _8436 = snow;\n    float _8437 = _8436 * _8431;\n    snow = _8437;\n    float _8439 = pud;\n    float _8440 = _8439 * _8431;\n    pud = _8440;\n    if (((_8434 <= 0.0f) && (_8437 <= 0.0f)) && (_8440 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8455 = s.normal;\n    float _8459 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8455).y);\n    float _8462 = s.metallic;\n    float _8464 = 1.0f - clamp(_8462, 0.0f, 1.0f);\n    float _8468 = 1.0f - _8459;\n    float _8469 = wet * _8468;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8469) * _8464));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8469);\n    float _8492 = (0.300000011920928955078125f * _8469) * _8464;\n    if (_8492 > s.clearcoat)\n    {\n        s.clearcoat = _8492;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8505;\n    if (pud > 0.0f)\n    {\n        _8505 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8505 = 0.0f;\n    }\n    if (_8505 > 0.0f)\n    {\n        float2 _8523 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8523 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8523 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8557 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8505) * _8468;\n        if (_8557 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8557.xxx);\n            float _8572 = clamp(_655_fa_weather2.x, 0.0f, 1.0f);\n            if (_8572 > 0.0f)\n            {\n                float2 param_5 = _8523;\n                float param_6 = _8572;\n                float param_7 = fa_footprint;\n                float2 _8584 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8584.x, 0.0f, _8584.y) * _8557);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8557));\n            s.metallic *= (1.0f - _8557);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8557);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8557);\n            s.clearcoat = max(s.clearcoat, _8557);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_655_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8459 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8468;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8459);\n    s.clearcoat *= _8468;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _9929;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_655_fa_cl_info.x) + int(_655_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_655_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (_655_fa_gi_px.y < 0.5f)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5f) & (int(_655_fa_gi_px.y + 0.5f) - 1)) != 0;\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    int param = li;\n    if (!fa_light_reaches(param))\n    {\n        return 0.0f;\n    }\n    float _7041;\n    if (fa_lm.z > 0.5f)\n    {\n        _7041 = 0.0f;\n    }\n    else\n    {\n        _7041 = 1.0f - clamp(_655_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7051 = _7041 < 1.0f;\n    bool _7057;\n    if (_7051)\n    {\n        int param_1 = li;\n        _7057 = fa_light_baked(param_1);\n    }\n    else\n    {\n        _7057 = _7051;\n    }\n    return _7057 ? _7041 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _859 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _872 = (c - (ru * hx)) - p;\n        float3 _878 = ru * (2.0f * hx);\n        float _884 = max(dot(_878, _878), 9.9999999392252902907785028219223e-09f);\n        float _888 = dot(_872, _878);\n        float t = clamp((-_888) / _884, 0.0f, 1.0f);\n        if (_859)\n        {\n            float _903 = dot(r, _878);\n            float _909 = _884 - (_903 * _903);\n            if (abs(_909) > (9.9999997473787516355514526367188e-06f * _884))\n            {\n                t = clamp(((dot(r, _872) * _903) - _888) / _909, 0.0f, 1.0f);\n            }\n        }\n        return (p + _872) + (_878 * t);\n    }\n    float3 q = p;\n    float _941 = dot(r, axis);\n    bool _949;\n    if (_859)\n    {\n        _949 = abs(_941) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _949 = _859;\n    }\n    if (_949)\n    {\n        float _959 = dot(c - p, axis) / _941;\n        if (_959 > 0.0f)\n        {\n            q = p + (r * _959);\n        }\n    }\n    float3 _972 = q - c;\n    float2 xy = float2(dot(_972, ru), dot(_972, uu));\n    if (shape > 0.5f)\n    {\n        float _987 = length(xy);\n        if (_987 > hx)\n        {\n            xy *= (hx / _987);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _740_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _740_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _779 = dot(d, right);\n    float _783 = dot(d, up);\n    float _794;\n    if (((_779 * _779) + (_783 * _783)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _794 = atan2(_783, _779) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _794 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_794 - floor(_794)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _528 = abs(d);\n    float _530 = _528.x;\n    float _532 = _528.y;\n    bool _533 = _530 >= _532;\n    bool _541;\n    if (_533)\n    {\n        _541 = _530 >= _528.z;\n    }\n    else\n    {\n        _541 = _533;\n    }\n    int _542;\n    if (_541)\n    {\n        _542 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _556;\n        if (_532 >= _528.z)\n        {\n            _556 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _556 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _542 = _556;\n    }\n    return _542;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1025 = fa_light_base(param);\n    bool _1029 = _655_fa_ambient.w > 4.5f;\n    int param_1 = _1025;\n    float4 _1033 = fa_light_texel(param_1);\n    int param_2 = _1025 + 1;\n    float4 _1038 = fa_light_texel(param_2);\n    float _1041 = _1038.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1053 = _1029 && (_1041 > 2.5f);\n    fa_light_is_area = _1053;\n    bool _1055 = _1041 < 0.5f;\n    float3 l;\n    if (_1055)\n    {\n        l = normalize(_1033.xyz);\n        if (_1029)\n        {\n            int param_3 = _1025 + 6;\n            float4 _1069 = fa_light_texel(param_3);\n            if (_1069.z > 0.5f)\n            {\n                int param_4 = _1025 + 4;\n                float4 _1079 = fa_light_texel(param_4);\n                int param_5 = _1025 + 5;\n                float4 _1084 = fa_light_texel(param_5);\n                float2 param_6 = _1069.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1079.xyz) * _1079.w, (-dot(world_pos, _1084.xyz)) * _1084.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1114 = _1033.xyz;\n        float3 _1116 = _1114 - world_pos;\n        float3 to_light = _1116;\n        float _1119 = length(_1116);\n        float reach = _1119;\n        bool front = true;\n        if (_1053)\n        {\n            int param_8 = _1025 + 7;\n            reach = max(_1119 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1025 + 4;\n            float4 _1142 = fa_light_texel(param_9);\n            int param_10 = _1025 + 5;\n            float4 _1147 = fa_light_texel(param_10);\n            int param_11 = _1025 + 6;\n            float4 _1152 = fa_light_texel(param_11);\n            float _1153 = _1152.w;\n            int param_12 = _1025 + 2;\n            float3 _1160 = normalize(fa_light_texel(param_12).xyz);\n            bool _1162 = _1153 > 1.5f;\n            bool _1170;\n            if (!_1162)\n            {\n                _1170 = dot(_1160, to_light) < 0.0f;\n            }\n            else\n            {\n                _1170 = _1162;\n            }\n            front = _1170;\n            float3 r = 0.0f.xxx;\n            bool _1177 = _655_fa_stereo_px.x > 0.0f;\n            bool _1188;\n            if (_1177)\n            {\n                _1188 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n            }\n            else\n            {\n                _1188 = _1177;\n            }\n            float4 _1189;\n            if (_1188)\n            {\n                _1189 = _655_fa_camera_pos_r;\n            }\n            else\n            {\n                _1189 = _655_fa_camera_pos;\n            }\n            float3 _1202 = _1189.xyz - world_pos;\n            bool _1206 = dot(n, n) > 0.5f;\n            bool _1214;\n            if (_1206)\n            {\n                _1214 = dot(_1202, _1202) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            if (_1214)\n            {\n                r = reflect(-normalize(_1202), normalize(n));\n            }\n            float3 param_13 = _1114;\n            float3 param_14 = _1160;\n            float3 param_15 = _1142.xyz;\n            float3 param_16 = _1147.xyz;\n            float param_17 = _1142.w;\n            float param_18 = _1147.w;\n            float param_19 = _1153;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1250 = length(to_light);\n        dist = _1250;\n        l = to_light / max(_1250, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1264 = reach / max(_1033.w, 0.001000000047497451305389404296875f);\n        float _1270 = clamp(1.0f - (_1264 * _1264), 0.0f, 1.0f);\n        float _1272;\n        if (front)\n        {\n            _1272 = _1270 * _1270;\n        }\n        else\n        {\n            _1272 = 0.0f;\n        }\n        atten = _1272;\n        bool _1283 = _1041 < 2.5f;\n        if ((_1041 > 1.5f) && _1283)\n        {\n            int param_22 = _1025 + 2;\n            float4 _1291 = fa_light_texel(param_22);\n            float _1301 = _1291.w;\n            int param_23 = _1025 + 3;\n            float4 _1306 = fa_light_texel(param_23);\n            float _1307 = _1306.x;\n            float cos_inner = _1307;\n            if (_1307 > 1.5f)\n            {\n                cos_inner = lerp(_1301, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1301, cos_inner, dot(-l, normalize(_1291.xyz)));\n        }\n        if (_1029 && (_1041 < 1.5f))\n        {\n            int param_24 = _1025 + 6;\n            float4 _1331 = fa_light_texel(param_24);\n            if (_1331.z > 0.5f)\n            {\n                float3 _1339 = -to_light;\n                int param_25 = _1025 + 4;\n                int param_26 = _1025 + 5;\n                float3 _1353 = fa_light_texel(param_25).xyz;\n                float3 _1357 = fa_light_texel(param_26).xyz;\n                float3 _1366 = float3(dot(_1339, _1353), dot(_1339, _1357), dot(_1339, cross(_1353, _1357)));\n                float3 param_27 = _1366;\n                int _1370 = fa_cube_face(param_27);\n                int param_28 = _1370;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1397 = float2(dot(_1366, cross(param_29, param_30)), dot(_1366, param_30)) / max(dot(_1366, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1401 = _1370 / 3;\n                float2 param_31 = _1331.xy + (float2(float(_1370 - (_1401 * 3)), float(_1401)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1397.x), 0.5f - (0.5f * _1397.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1025 + 7;\n            float4 _1431 = fa_light_texel(param_33);\n            if (_1431.z > 0.5f)\n            {\n                int param_34 = _1025 + 2;\n                int param_35 = _1025 + 4;\n                int param_36 = _1025 + 5;\n                float2 param_37 = _1431.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1029 && _1283)\n            {\n                int param_42 = _1025 + 6;\n                float4 _1478 = fa_light_texel(param_42);\n                int param_43 = _1025 + 7;\n                float4 _1483 = fa_light_texel(param_43);\n                bool _1486 = _1478.z > 0.5f;\n                bool _1493;\n                if (!_1486)\n                {\n                    _1493 = _1483.z > 0.5f;\n                }\n                else\n                {\n                    _1493 = _1486;\n                }\n                if (_1493)\n                {\n                    int param_44 = _1025 + 2;\n                    float4 _1500 = fa_light_texel(param_44);\n                    float3 _1504 = normalize(_1500.xyz);\n                    int param_45 = _1025 + 4;\n                    float4 _1509 = fa_light_texel(param_45);\n                    int param_46 = _1025 + 5;\n                    float4 _1514 = fa_light_texel(param_46);\n                    if (_1486)\n                    {\n                        float3 _1522 = -to_light;\n                        float _1529 = _1500.w;\n                        float _1545 = 0.5f / max(dot(_1522, _1504) * (sqrt(max(1.0f - (_1529 * _1529), 0.0f)) / max(_1529, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1478.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1522, _1509.xyz) * _1545), 0.5f - (dot(_1522, _1514.xyz) * _1545));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1483.z > 0.5f)\n                    {\n                        float2 param_49 = _1483.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1504;\n                        float3 param_52 = _1509.xyz;\n                        float3 param_53 = _1514.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9339 = _1038.xyz * atten;\n    if (_1029)\n    {\n        _9339 *= fa_light_tint;\n    }\n    int _1614;\n    if (_1055)\n    {\n        _1614 = 0;\n    }\n    else\n    {\n        _1614 = ((_1041 > 1.5f) && (_1041 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9350 = { l, _9339, atten, 1.0f, dist, _1614 };\n    return _9350;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7345 = n < 0;\n    bool _7352;\n    if (!_7345)\n    {\n        _7352 = n >= fa_light_count();\n    }\n    else\n    {\n        _7352 = _7345;\n    }\n    if (_7352)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7360 = fa_cl_light(param);\n    int param_1 = _7360;\n    float _7364 = fa_baked_keep(param_1);\n    if (_7364 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7360;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7380 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _9556 = { _7380.direction, _7380.color * _7364, _7380.attenuation * _7364, _7380.shadow, _7380._distance, _7380.type };\n    return _9556;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4975 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4978 = _4975.w > 0.5f;\n    bool _4988;\n    if (_4978)\n    {\n        _4988 = abs(d - _4975.x) <= tol;\n    }\n    else\n    {\n        _4988 = _4978;\n    }\n    if (_4988)\n    {\n        best = min(best, mod(floor(_4975.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3205 = int(face.y + 0.5f);\n    int _3216 = 32 >> _3205;\n    int _3219 = 32 >> ((want < _3205) ? _3205 : want);\n    int n = _3219;\n    float2 _3231 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3243 = int2(clamp(floor(_3231 * float(_3219)), 0.0f.xx, float(_3219 - 1).xx));\n    int2 page = _3243;\n    int _3261 = (((((_3216 * _3216) - (_3219 * _3219)) * 4) / 3) + (_3243.y * _3219)) + _3243.x;\n    int param = int(face.x + 0.5f) + (_3261 >> 2);\n    float4 _3271 = fa_light_texel(param);\n    int _3274 = _3261 & 3;\n    float _3278;\n    if (_3274 == 0)\n    {\n        _3278 = _3271.x;\n    }\n    else\n    {\n        float _3286;\n        if (_3274 == 1)\n        {\n            _3286 = _3271.y;\n        }\n        else\n        {\n            float _3294;\n            if (_3274 == 2)\n            {\n                _3294 = _3271.z;\n            }\n            else\n            {\n                _3294 = _3271.w;\n            }\n            _3286 = _3294;\n        }\n        _3278 = _3286;\n    }\n    if (_3278 < 0.5f)\n    {\n        return -1;\n    }\n    int _3313 = int(_3278 + 0.5f);\n    int _3317 = (_3313 >> 14) & 15;\n    int _3319 = 32 >> _3317;\n    n = _3319;\n    float _3322 = float(_3319);\n    page = int2(clamp(floor(_3231 * _3322), 0.0f.xx, float(_3319 - 1).xx));\n    int _3334 = (_3313 & 16383) - 1;\n    int _3339 = int(_2370_fa_vsm_az.w + 0.5f);\n    float _3350 = ((2.0f * face.z) * q.z) / (_3322 * 128.0f);\n    float _3355;\n    if (biases.y > 0.0f)\n    {\n        _3355 = biases.y;\n    }\n    else\n    {\n        _3355 = 1.5f * _3350;\n    }\n    float3 _3369 = q + (dq * _3355);\n    float _3377 = _3369.z;\n    int _3397 = _3334 / _3339;\n    float2 _3407 = float2(float(_3334 - (_3397 * _3339)), float(_3397)) * 136.0f;\n    uv = ((_3407 + 4.0f.xx) + clamp(((((_3369.xy / ((2.0f * face.z) * max(_3377, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2370_fa_vsm_atlas.xy;\n    rect = float4((_3407 + 0.5f.xx) / _2370_fa_vsm_atlas.xy, (_3407 + 135.5f.xx) / _2370_fa_vsm_atlas.xy);\n    float _3437;\n    if (biases.x > 0.0f)\n    {\n        _3437 = biases.x;\n    }\n    else\n    {\n        _3437 = 1.5f * _3350;\n    }\n    z = float4(_3377 - (_3437 * (1.0f + (0.5f * biases.z))), _3350, (_3350 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3313 >> 18);\n    return _3317;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1);\n    float _2421;\n    if (conv.x < 0.5f)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2319;\n    if (gl_FragCoord.x >= _655_fa_stereo_px.x)\n    {\n        _2319 = _655_fa_stereo_px.x;\n    }\n    else\n    {\n        _2319 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2319, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2467 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2473 = float2(cos(_2467), sin(_2467));\n    float2 dir = _2473;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0f)\n        {\n            _2482 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2505 = clamp((_2482 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2523 = sqrt((float(i) + 0.5f) * 0.0625f) * _2505;\n            float2 param_3 = uv + (dir * (_2370_fa_shadow_bias.zw * _2523));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2537 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2537 < (zr - (_2523 * plane)))\n            {\n                sum += _2537;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2565 = sum / cnt;\n        float _2575;\n        if (k < 0.0f)\n        {\n            _2575 = (-k) / max(_2565, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2575 = k;\n        }\n        fa_shadow_want = ((max(zr - _2565, 0.0f) * unit) * _2575) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2473;\n    }\n    float lit = 0.0f;\n    int _2609 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2609; i_1++)\n    {\n        float _2628 = sqrt((float(i_1) + 0.5f) / float(_2609)) * radius;\n        float2 param_7 = uv + (dir * (_2370_fa_shadow_bias.zw * _2628));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2628 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2609);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3471 = _655_fa_pbr.z < 0.5f;\n    bool _3478;\n    if (!_3471)\n    {\n        _3478 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3478 = _3471;\n    }\n    if (_3478)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3491 = fa_light_texel(param);\n    float _3492 = _3491.x;\n    if (_3492 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3501 = int(_3492 + 0.5f);\n    int param_1 = _3501;\n    float4 _3505 = fa_light_texel(param_1);\n    int param_2 = _3501 + 1;\n    float4 _3510 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3513 = _3505.y;\n    if (_3513 > 0.0f)\n    {\n        float _3530 = 1.0f - smoothstep(0.75f * _3513, _3513, length(world - _2370_fa_shadow_eye.xyz));\n        fade = _3530;\n        if (_3530 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3538 = _3505.x;\n    bool _3539 = _3538 > 2.5f;\n    int face = 0;\n    bool _3543 = _3538 > 3.5f;\n    bool _3555;\n    if (!_3543)\n    {\n        bool _3548 = !_3539;\n        bool _3554;\n        if (_3548)\n        {\n            _3554 = _3538 > 1.5f;\n        }\n        else\n        {\n            _3554 = _3548;\n        }\n        _3555 = _3554;\n    }\n    else\n    {\n        _3555 = _3543;\n    }\n    if (_3555)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3569 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3575 = sqrt(1.0f - (_3569 * _3569));\n    int _3580 = int(_3505.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3539)\n    {\n        int param_4 = _3501 + 2;\n        float4 _3599 = fa_light_texel(param_4);\n        int param_5 = (_3501 + 3) + face;\n        float4 _3606 = fa_light_texel(param_5);\n        if (_3606.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3617 = world - lpos;\n        float3 axis;\n        if (_3543)\n        {\n            int param_6 = face;\n            float3 param_7 = _3617;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3575;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3501 + 4;\n            float3 _3647 = fa_light_texel(param_12).xyz;\n            int param_13 = _3501 + 5;\n            float3 _3653 = fa_light_texel(param_13).xyz;\n            int param_14 = _3501 + 6;\n            float3 _3659 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3617, _3647), dot(_3617, _3653), dot(_3617, _3659));\n            float3 _3679 = float3(dot(n, _3647), dot(n, _3653), dot(n, _3659));\n            axis = _3679;\n            dq = _3679 * _3575;\n        }\n        planes = _3599.xy;\n        bool _3689 = q.z < _3599.x;\n        bool _3698;\n        if (!_3689)\n        {\n            _3698 = q.z > planes.y;\n        }\n        else\n        {\n            _3698 = _3689;\n        }\n        bool _3711;\n        if (!_3698)\n        {\n            _3711 = abs(q.x) > (_3599.w * q.z);\n        }\n        else\n        {\n            _3711 = _3698;\n        }\n        bool _3724;\n        if (!_3711)\n        {\n            _3724 = abs(q.y) > (_3599.w * q.z);\n        }\n        else\n        {\n            _3724 = _3711;\n        }\n        if (_3724)\n        {\n            return 1.0f;\n        }\n        float _3731 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3510.xy, min(sqrt(1.0f - (_3731 * _3731)) / max(abs(dot(n, _3617)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3606.xy, _3599.w, 0.0f);\n        int _3804 = clamp(int(floor(log2(max(max((_2370_fa_vsm_sel.x * dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz)) + _2370_fa_vsm_sel.y, 0.0f) / max(_3599.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3510.z)), int(_3606.z + 0.5f), 5);\n        own = _3804;\n        bool _3809 = (_3580 == 2) && (_3804 < 5);\n        wide = _3809;\n        tries = _3809 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3818 = (_3501 + 2) + (face * 6);\n        int param_15 = _3818;\n        int param_16 = _3818 + 1;\n        int param_17 = _3818 + 3;\n        float4 _3832 = fa_light_texel(param_17);\n        int param_18 = _3818 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3818 + 5;\n        float4 _3841 = fa_light_texel(param_19);\n        float _3853 = _3841.x * max(dot(_3832, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3870 = clamp(dot(n, _3832.xyz), -1.0f, 1.0f);\n        float _3889 = min(sqrt(1.0f - (_3870 * _3870)) / max(abs(dot(n, world - lpos)) / max(dot(_3832, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3892 = _3510.y;\n        float _3894;\n        if (_3892 > 0.0f)\n        {\n            _3894 = _3892;\n        }\n        else\n        {\n            _3894 = 1.5f * _3853;\n        }\n        float4 _3914 = float4(world + (n * (_3894 * _3575)), 1.0f);\n        float _3918 = dot(_3832, _3914);\n        if (_3918 < _3841.y)\n        {\n            return 1.0f;\n        }\n        float2 _3935 = float2(dot(fa_light_texel(param_15), _3914), dot(fa_light_texel(param_16), _3914)) / _3918.xx;\n        uv = _3935;\n        bool _3940 = _3935.x < rect.x;\n        bool _3949;\n        if (!_3940)\n        {\n            _3949 = uv.x > rect.z;\n        }\n        else\n        {\n            _3949 = _3940;\n        }\n        bool _3958;\n        if (!_3949)\n        {\n            _3958 = uv.y < rect.y;\n        }\n        else\n        {\n            _3958 = _3949;\n        }\n        bool _3967;\n        if (!_3958)\n        {\n            _3967 = uv.y > rect.w;\n        }\n        else\n        {\n            _3967 = _3958;\n        }\n        if (_3967)\n        {\n            return 1.0f;\n        }\n        float _3973 = _3510.x;\n        float _3975;\n        if (_3973 > 0.0f)\n        {\n            _3975 = _3973;\n        }\n        else\n        {\n            _3975 = 1.5f * _3853;\n        }\n        z = float4(_3918 - (_3975 * (1.0f + (0.5f * _3889))), _3853, (_3853 * min(_3889, 3.0f)) * 0.5f, 0.0f);\n        planes = _3841.yz;\n    }\n    float s = -1.0f;\n    int _4015;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4047;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3539)\n        {\n            if (wide)\n            {\n                _4015 = min((own + 2), 5);\n            }\n            else\n            {\n                _4015 = own;\n            }\n            int param_20 = _4015;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4036 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4036;\n            if (_4036 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4047 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4047 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3580;\n        float param_37 = _3505.w;\n        float param_38 = _4047;\n        float _4090 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4090 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4090;\n        if (_3539)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4110;\n    if (s < 0.0f)\n    {\n        _4110 = 1.0f;\n    }\n    else\n    {\n        _4110 = lerp(1.0f, s, fade);\n    }\n    return _4110;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5008 = _655_fa_ct_b.w > 0.5f;\n    bool _5014;\n    if (_5008)\n    {\n        _5014 = _655_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5014 = _5008;\n    }\n    bool _5020;\n    if (_5014)\n    {\n        _5020 = _2370_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5020 = _5014;\n    }\n    if (_5020)\n    {\n        int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5032 = fa_light_texel(param);\n        float _5033 = _5032.z;\n        if (_5033 > 0.5f)\n        {\n            traced = true;\n            float _5046 = dot(_655_fa_ct_fwd.xyz, world) + _655_fa_ct_fwd.w;\n            float _5052 = ((0.00200000009499490261077880859375f * _5046) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5058 = float4(world, 1.0f);\n            float _5063 = dot(_655_fa_ct_vpw, _5058);\n            if (_5063 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5080 = float2(dot(_655_fa_ct_vpx, _5058), dot(_655_fa_ct_vpy, _5058)) / _5063.xx;\n                float _5085 = (_5080.x * 0.5f) + 0.5f;\n                float _5089;\n                if (_655_fa_ct_a.y > 0.5f)\n                {\n                    _5089 = (_5080.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5089 = 0.5f - (_5080.y * 0.5f);\n                }\n                bool _5105 = _5085 >= 0.0f;\n                bool _5111;\n                if (_5105)\n                {\n                    _5111 = _5085 < 1.0f;\n                }\n                else\n                {\n                    _5111 = _5105;\n                }\n                bool _5117;\n                if (_5111)\n                {\n                    _5117 = _5089 >= 0.0f;\n                }\n                else\n                {\n                    _5117 = _5111;\n                }\n                bool _5123;\n                if (_5117)\n                {\n                    _5123 = _5089 < 1.0f;\n                }\n                else\n                {\n                    _5123 = _5117;\n                }\n                if (_5123)\n                {\n                    int2 _5130 = int2(_655_fa_ct_a.zw);\n                    int2 _5141 = clamp(int2(float2(_5085, _5089) * _655_fa_ct_a.zw), int2(0, 0), _5130 - int2(1, 1));\n                    float _5145;\n                    if (_5033 < 1.5f)\n                    {\n                        _5145 = 1.0f;\n                    }\n                    else\n                    {\n                        _5145 = (_5033 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5160 = fa_screen_tex.Load(int3(_5141, 0));\n                    bool _5163 = _5160.w > 0.5f;\n                    bool _5173;\n                    if (_5163)\n                    {\n                        _5173 = abs(_5046 - _5160.x) <= _5052;\n                    }\n                    else\n                    {\n                        _5173 = _5163;\n                    }\n                    if (_5173)\n                    {\n                        best = mod(floor(_5160.z / _5145), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5141 + int2(-1, -1);\n                        int2 param_2 = _5130;\n                        float param_3 = _5046;\n                        float param_4 = _5052;\n                        float param_5 = _5145;\n                        float param_6 = best;\n                        float _5198 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5198;\n                        int2 param_7 = _5141 + int2(0, -1);\n                        int2 param_8 = _5130;\n                        float param_9 = _5046;\n                        float param_10 = _5052;\n                        float param_11 = _5145;\n                        float param_12 = _5198;\n                        float _5213 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5213;\n                        int2 param_13 = _5141 + int2(1, -1);\n                        int2 param_14 = _5130;\n                        float param_15 = _5046;\n                        float param_16 = _5052;\n                        float param_17 = _5145;\n                        float param_18 = _5213;\n                        float _5228 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5228;\n                        int2 param_19 = _5141 + int2(-1, 0);\n                        int2 param_20 = _5130;\n                        float param_21 = _5046;\n                        float param_22 = _5052;\n                        float param_23 = _5145;\n                        float param_24 = _5228;\n                        float _5243 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5243;\n                        int2 param_25 = _5141 + int2(1, 0);\n                        int2 param_26 = _5130;\n                        float param_27 = _5046;\n                        float param_28 = _5052;\n                        float param_29 = _5145;\n                        float param_30 = _5243;\n                        float _5258 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5258;\n                        int2 param_31 = _5141 + int2(-1, 1);\n                        int2 param_32 = _5130;\n                        float param_33 = _5046;\n                        float param_34 = _5052;\n                        float param_35 = _5145;\n                        float param_36 = _5258;\n                        float _5273 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5273;\n                        int2 param_37 = _5141 + int2(0, 1);\n                        int2 param_38 = _5130;\n                        float param_39 = _5046;\n                        float param_40 = _5052;\n                        float param_41 = _5145;\n                        float param_42 = _5273;\n                        float _5288 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5288;\n                        int2 param_43 = _5141 + int2(1, 1);\n                        int2 param_44 = _5130;\n                        float param_45 = _5046;\n                        float param_46 = _5052;\n                        float param_47 = _5145;\n                        float param_48 = _5288;\n                        float _5303 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5303;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5306 = !traced;\n    bool _5313;\n    if (!_5306)\n    {\n        _5313 = _655_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5313 = _5306;\n    }\n    if (_5313)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5326 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5326;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2358;\n    if (i == 0)\n    {\n        _2358 = _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = _2370_fa_shadow_split.z;\n            }\n            else\n            {\n                _2384 = _2370_fa_shadow_split.w;\n            }\n            _2376 = _2384;\n        }\n        _2358 = _2376;\n    }\n    return _2358;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2674 = max(_2370_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2679 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2685 = sqrt(1.0f - (_2679 * _2679));\n    float _2693 = min(_2685 / max(_2679, 0.20000000298023223876953125f), 4.0f);\n    float _2698;\n    if (_2370_fa_shadow_bias.y > 0.0f)\n    {\n        _2698 = _2370_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2698 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float4 _2723 = mul(float4(world + (n * (_2698 * _2685)), 1.0f), _2370_fa_shadow_mat[ci]);\n    rect = _2370_fa_shadow_rect[ci];\n    uv = _2723.xy;\n    z = 0.0f.xxxx;\n    float _2731 = _2723.x;\n    bool _2734 = _2731 < rect.x;\n    bool _2743;\n    if (!_2734)\n    {\n        _2743 = _2731 > rect.z;\n    }\n    else\n    {\n        _2743 = _2734;\n    }\n    bool _2752;\n    if (!_2743)\n    {\n        _2752 = _2723.y < rect.y;\n    }\n    else\n    {\n        _2752 = _2743;\n    }\n    bool _2761;\n    if (!_2752)\n    {\n        _2761 = _2723.y > rect.w;\n    }\n    else\n    {\n        _2761 = _2752;\n    }\n    bool _2768;\n    if (!_2761)\n    {\n        _2768 = _2723.z > 1.0f;\n    }\n    else\n    {\n        _2768 = _2761;\n    }\n    if (_2768)\n    {\n        return false;\n    }\n    float _2777;\n    if (_2370_fa_shadow_bias.x > 0.0f)\n    {\n        _2777 = _2370_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2777 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    z = float4(_2723.z - ((_2777 * (1.0f + (0.5f * _2693))) / _2674), _2370_fa_shadow_info[ci].x, _2674, ((_2370_fa_shadow_info[ci].x * min(_2693, 3.0f)) * 0.5f) / _2674);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2370_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2827 = fa_vsm_texel(param);\n    int _2830 = entry & 3;\n    float _2833;\n    if (_2830 == 0)\n    {\n        _2833 = _2827.x;\n    }\n    else\n    {\n        float _2841;\n        if (_2830 == 1)\n        {\n            _2841 = _2827.y;\n        }\n        else\n        {\n            float _2849;\n            if (_2830 == 2)\n            {\n                _2849 = _2827.z;\n            }\n            else\n            {\n                _2849 = _2827.w;\n            }\n            _2841 = _2849;\n        }\n        _2833 = _2841;\n    }\n    return _2833;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2876 = 0.125f * exp2(float(level));\n    float _2882 = exp2(float(got - level));\n    float _2905 = _2876 * _2882;\n    return float4(_2370_fa_vsm_win[got].xy + (floor((page + floor(((_2370_fa_vsm_win[level].xy - _2370_fa_vsm_win[got].xy) / _2876.xx) + 0.5f.xx)) / _2882.xx) * _2905), _2905, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2924 = 0.125f * exp2(float(level));\n    float2 _2933 = floor((at - _2370_fa_vsm_win[level].xy) / _2924.xx);\n    float _2935 = _2933.x;\n    bool _2936 = _2935 < 0.0f;\n    bool _2943;\n    if (!_2936)\n    {\n        _2943 = _2933.y < 0.0f;\n    }\n    else\n    {\n        _2943 = _2936;\n    }\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = _2935 >= 64.0f;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    bool _2957;\n    if (!_2950)\n    {\n        _2957 = _2933.y >= 64.0f;\n    }\n    else\n    {\n        _2957 = _2950;\n    }\n    if (_2957)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2973 = (int2(_2370_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2933)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2973.y * 64) + _2973.x;\n    float _2985 = fa_vsm_entry(param, param_1);\n    if (_2985 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2997 = (int(_2985 + 0.5f) >> 14) & 15;\n    if (_2997 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2997;\n        float2 param_4 = _2933;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2985);\n    }\n    return float4(_2370_fa_vsm_win[level].xy + (_2933 * _2924), _2924, _2985);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3034 = int(found.w + 0.5f);\n    int _3042 = (_3034 & 16383) - 1;\n    int _3048 = int(_2370_fa_vsm_az.w + 0.5f);\n    float _3052 = found.z * 0.0078125f;\n    float _3057;\n    if (_2370_fa_shadow_bias.y > 0.0f)\n    {\n        _3057 = _2370_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3057 = found.z * 0.01171875f;\n    }\n    float _3070 = _3057 * b.z;\n    int _3096 = _3042 / _3048;\n    float2 _3107 = float2(float(_3042 - (_3096 * _3048)), float(_3096)) * 136.0f;\n    uv = ((_3107 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3070)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2370_fa_vsm_atlas.xy;\n    rect = float4((_3107 + 0.5f.xx) / _2370_fa_vsm_atlas.xy, (_3107 + 135.5f.xx) / _2370_fa_vsm_atlas.xy);\n    float _3141 = max(_2370_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3146;\n    if (_2370_fa_shadow_bias.x > 0.0f)\n    {\n        _3146 = _2370_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3146 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3070)) - _2370_fa_vsm_ax.w) * _2370_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3146 * (1.0f + (0.5f * b.w))) / _3141), _3052, _3141, ((_3052 * min(b.w, 3.0f)) * 0.5f) / _3141);\n    fa_vsm_fresh = float(_3034 >> 18);\n    return (_3034 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_655_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4130 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    if (_4130 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4139 = _2370_fa_shadow_lcfg.y > 0.5f;\n    float _4149 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    float _4152;\n    if (_4139)\n    {\n        _4152 = _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4130 - 1;\n        _4152 = fa_shadow_split_at(param);\n    }\n    if (_4149 > _4152)\n    {\n        return 1.0f;\n    }\n    int _4174 = int(_2370_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4139)\n    {\n        int _4191 = int(_2370_fa_vsm_sel.w + 0.5f);\n        float _4206 = log2(max(((_2370_fa_vsm_sel.x * _4149) + _2370_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2370_fa_vsm_sel.z;\n        int _4211 = clamp(int(floor(_4206)), 0, _4191);\n        own = _4211;\n        if (((_2370_fa_shadow_cfg.y > 0.0f) && (_4206 > 0.0f)) && (_4211 < _4191))\n        {\n            t = clamp((frac(_4206) - (1.0f - _2370_fa_shadow_cfg.y)) / _2370_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4236 = (_4174 == 2) && (own < _4191);\n        wide = _4236;\n        int _4238;\n        if (_4236)\n        {\n            _4238 = min((own + 2), _4191);\n        }\n        else\n        {\n            _4238 = own;\n        }\n        m = _4238;\n        end = _4191 + 1;\n        tries = _4191 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4254 = _4130 > 1;\n        bool _4261;\n        if (_4254)\n        {\n            _4261 = _4149 > _2370_fa_shadow_split.x;\n        }\n        else\n        {\n            _4261 = _4254;\n        }\n        if (_4261)\n        {\n            m = 1;\n        }\n        bool _4265 = _4130 > 2;\n        bool _4272;\n        if (_4265)\n        {\n            _4272 = _4149 > _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            _4272 = _4265;\n        }\n        if (_4272)\n        {\n            m = 2;\n        }\n        bool _4276 = _4130 > 3;\n        bool _4283;\n        if (_4276)\n        {\n            _4283 = _4149 > _2370_fa_shadow_split.z;\n        }\n        else\n        {\n            _4283 = _4276;\n        }\n        if (_4283)\n        {\n            m = 3;\n        }\n        int _4287 = min(_4130, 4);\n        end = _4287;\n        tries = _4287;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4139)\n    {\n        pa = float4(dot(world, _2370_fa_vsm_ax.xyz), dot(world, _2370_fa_vsm_ay.xyz), dot(n, _2370_fa_vsm_ax.xyz), dot(n, _2370_fa_vsm_ay.xyz));\n        float _4323 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4329 = sqrt(1.0f - (_4323 * _4323));\n        pb = float4(dot(world, _2370_fa_vsm_az.xyz), dot(n, _2370_fa_vsm_az.xyz), _4329, min(_4329 / max(_4323, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4422;\n    int _4493;\n    float _4521;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4139)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4376 = fa_vsm_page_at(param_1, param_2);\n            float _4378 = _4376.w;\n            bool _4379 = _4378 >= 0.0f;\n            has = _4379;\n            none = (_4378 > (-1.5f)) && (!_4379);\n            if (_4379)\n            {\n                float4 param_3 = _4376;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4399 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4399;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4415 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4415;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4422 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4422 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4174;\n            float param_25 = _2370_fa_shadow_cfg.w;\n            float param_26 = _4422;\n            float _4464 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4464;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4493 = end;\n            }\n            else\n            {\n                _4493 = m + 1;\n            }\n            m = _4493;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4139)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2370_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4521 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4521 = _2370_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4540 = _2370_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4521, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4149 - (fa_shadow_split_at(param_29) - _4540)) / _4540, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4139)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4139)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4589 = max(_2370_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2370_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4149 - (_2370_fa_shadow_split.x - _4589)) / _4589, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4610;\n        if ((found + 1) < _4130)\n        {\n            _4610 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4610 = 1.0f;\n        }\n        s = lerp(s, _4610, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4782 = _655_fa_ct_b.y > 0.5f;\n    bool _4788;\n    if (_4782)\n    {\n        _4788 = _655_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4788 = _4782;\n    }\n    if (_4788)\n    {\n        float _4802 = dot(_655_fa_ct_fwd.xyz, fa_world_pos) + _655_fa_ct_fwd.w;\n        float4 _4810 = float4(fa_world_pos, 1.0f);\n        float _4816 = dot(_655_fa_ct_vpw, _4810);\n        if (_4816 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4835 = float2(dot(_655_fa_ct_vpx, _4810), dot(_655_fa_ct_vpy, _4810)) / _4816.xx;\n            float _4840 = (_4835.x * 0.5f) + 0.5f;\n            float _4844;\n            if (_655_fa_ct_a.y > 0.5f)\n            {\n                _4844 = (_4835.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4844 = 0.5f - (_4835.y * 0.5f);\n            }\n            bool _4860 = _4840 >= 0.0f;\n            bool _4866;\n            if (_4860)\n            {\n                _4866 = _4840 < 1.0f;\n            }\n            else\n            {\n                _4866 = _4860;\n            }\n            bool _4872;\n            if (_4866)\n            {\n                _4872 = _4844 >= 0.0f;\n            }\n            else\n            {\n                _4872 = _4866;\n            }\n            bool _4878;\n            if (_4872)\n            {\n                _4878 = _4844 < 1.0f;\n            }\n            else\n            {\n                _4878 = _4872;\n            }\n            if (_4878)\n            {\n                float4 _4903 = fa_screen_tex.Load(int3(clamp(int2(float2(_4840, _4844) * _655_fa_ct_a.zw), int2(0, 0), int2(_655_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4906 = _4903.w > 0.5f;\n                bool _4922;\n                if (_4906)\n                {\n                    _4922 = abs(_4802 - _4903.x) <= (((0.00200000009499490261077880859375f * _4802) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4922 = _4906;\n                }\n                if (_4922)\n                {\n                    rt_hit = true;\n                    rt_vis = _4903.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4929 = !rt_hit;\n    bool _4936;\n    if (!_4929)\n    {\n        _4936 = _655_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4936 = _4929;\n    }\n    if (_4936)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4945 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4945;\n    }\n    if (rt_hit)\n    {\n        float _4952;\n        if (_655_fa_ct_b.z > 0.5f)\n        {\n            _4952 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4952 = rt_vis;\n        }\n        return _4952;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6761 = _655_fa_ct_a.x < 0.5f;\n    bool _6768;\n    if (!_6761)\n    {\n        _6768 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6768 = _6761;\n    }\n    if (_6768)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6781 = fa_light_texel(param);\n    float _6782 = _6781.y;\n    float len = _6782;\n    if (_6782 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6792 = _655_fa_stereo_px.x > 0.0f;\n    bool _6800;\n    if (_6792)\n    {\n        _6800 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n    }\n    else\n    {\n        _6800 = _6792;\n    }\n    float4 _6801;\n    if (_6800)\n    {\n        _6801 = _655_fa_camera_pos_r;\n    }\n    else\n    {\n        _6801 = _655_fa_camera_pos;\n    }\n    float _6812 = length(world - _6801.xyz);\n    float _6821 = 1.0f - smoothstep(0.5f * _655_fa_ct_b.x, _655_fa_ct_b.x, _6812);\n    if (_6821 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6827 = len;\n    float _6830 = min(_6827, 0.89999997615814208984375f * dist);\n    len = _6830;\n    float _6835 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6812);\n    float _6840 = _6835 + (0.5f * _6830);\n    float3 _6846 = world + (gn * _6835);\n    float _6848 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6909;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6863 = (float(k) + _6848) * 0.083333335816860198974609375f;\n        float3 _6871 = _6846 + (l * (_6863 * len));\n        float4 _6877 = float4(_6871, 1.0f);\n        float _6882 = dot(_655_fa_ct_vpw, _6877);\n        if (_6882 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6900 = float2(dot(_655_fa_ct_vpx, _6877), dot(_655_fa_ct_vpy, _6877)) / _6882.xx;\n        float _6904 = _6900.x * 0.5f;\n        float _6905 = _6904 + 0.5f;\n        if (_655_fa_ct_a.y > 0.5f)\n        {\n            _6909 = (_6900.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6909 = 0.5f - (_6900.y * 0.5f);\n        }\n        bool _6925 = _6905 < 0.0f;\n        bool _6932;\n        if (!_6925)\n        {\n            _6932 = _6905 >= 1.0f;\n        }\n        else\n        {\n            _6932 = _6925;\n        }\n        bool _6939;\n        if (!_6932)\n        {\n            _6939 = _6909 < 0.0f;\n        }\n        else\n        {\n            _6939 = _6932;\n        }\n        bool _6946;\n        if (!_6939)\n        {\n            _6946 = _6909 >= 1.0f;\n        }\n        else\n        {\n            _6946 = _6939;\n        }\n        if (_6946)\n        {\n            break;\n        }\n        float4 _6970 = fa_screen_tex.Load(int3(clamp(int2(float2(_6905, _6909) * _655_fa_ct_a.zw), int2(0, 0), int2(_655_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6970.w < 0.5f)\n        {\n            continue;\n        }\n        float _6988 = (dot(_655_fa_ct_fwd.xyz, _6871) + _655_fa_ct_fwd.w) - _6970.x;\n        if ((_6988 > _6835) && (_6988 < _6840))\n        {\n            occ = max(occ, (1.0f - (_6863 * _6863)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6905, 0.5f - _6904), min(_6909, 1.0f - _6909))));\n        }\n    }\n    return 1.0f - (occ * _6821);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7124 = fa_baked_keep(param);\n    if (_7124 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9518 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9518;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7150 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9520 = _7150.color;\n    float _9521 = _7150.attenuation;\n    float _9522 = _7150.shadow;\n    bool _7154 = shadow_always || fa_light_is_area;\n    bool _7161;\n    if (!_7154)\n    {\n        _7161 = _2370_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7161 = _7154;\n    }\n    bool _7170;\n    if (!_7161)\n    {\n        _7170 = dot(seen, _7150.direction) > 0.0f;\n    }\n    else\n    {\n        _7170 = _7161;\n    }\n    bool _7179;\n    if (!_7170)\n    {\n        _7179 = dot(coat, _7150.direction) > 0.0f;\n    }\n    else\n    {\n        _7179 = _7170;\n    }\n    bool _7186;\n    if (_7179)\n    {\n        _7186 = _7150.type == 0;\n    }\n    else\n    {\n        _7186 = _7179;\n    }\n    if (_7186 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7150.direction;\n        float _7197 = fa_shadow_factor(param_5, param_6);\n        _9522 = _7197;\n        _9520 *= _7197;\n    }\n    else\n    {\n        bool _7212;\n        if (_7179)\n        {\n            _7212 = _7150.type != 0;\n        }\n        else\n        {\n            _7212 = _7179;\n        }\n        bool _7218;\n        if (_7212)\n        {\n            _7218 = _9521 > 0.0f;\n        }\n        else\n        {\n            _7218 = _7212;\n        }\n        if (_7218)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7150.direction;\n            float _7237 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9522 = _7237;\n            _9520 *= _7237;\n        }\n    }\n    bool _7251;\n    if (_7179)\n    {\n        _7251 = _655_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7251 = _7179;\n    }\n    bool _7257;\n    if (_7251)\n    {\n        _7257 = _9521 > 0.0f;\n    }\n    else\n    {\n        _7257 = _7251;\n    }\n    if (_7257)\n    {\n        float _7264;\n        if (_7150.type == 0)\n        {\n            _7264 = 1000000000.0f;\n        }\n        else\n        {\n            _7264 = _7150._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7150.direction;\n        float param_18 = _7264;\n        float _7282 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9522 *= _7282;\n        _9520 *= _7282;\n    }\n    float _7295 = _9521;\n    float _7296 = _7295 * _7124;\n    _9521 = _7296;\n    float3 _7300 = _9520;\n    float3 _7301 = _7300 * _7124;\n    _9520 = _7301;\n    LightSample _9537 = { _7150.direction, _7301, _7296, _9522, _7150._distance, _7150.type };\n    return _9537;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7312 = n < 0;\n    bool _7319;\n    if (!_7312)\n    {\n        _7319 = n >= fa_light_count();\n    }\n    else\n    {\n        _7319 = _7312;\n    }\n    if (_7319)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7341 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7341;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5998 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6006 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6009 = int(_5998);\n    int _6012 = int(_6006);\n    float _6022 = _6006 - float(_6012);\n    int _6077 = (_6009 * 9) + _6012;\n    int _6097 = ((_6009 + 1) * 9) + _6012;\n    return lerp(lerp(_6073[_6077], _6073[_6077 + 1], _6022), lerp(_6073[_6097], _6073[_6097 + 1], _6022), _5998 - float(_6009));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _9351 = false;\n    float _9352 = 1.0f;\n    float _9353 = 1.0f;\n    float _9354 = 1.0f;\n    float _9355 = 0.0f;\n    float _9356 = 0.0f;\n    float _9357 = 0.0f;\n    float _9358 = 0.0f;\n    float _9360 = 1.0f;\n    bool _9361 = false;\n    float3 _9362 = 0.0f.xxx;\n    float _9363 = 1.0f;\n    float _9364 = 1.0f;\n    float _9365 = 1.0f;\n    float _9366 = 0.0f;\n    float _9367 = 0.0f;\n    float3 _9368 = float3(1.0f, 0.0f, 0.0f);\n    float3 _9369 = float3(0.0f, 0.0f, 1.0f);\n    float _9370 = 1.0f;\n    float _9371 = 1.0f;\n    bool _9372 = false;\n    float _9373 = 0.0f;\n    float3 _9374 = float3(1.0f, 0.0f, 0.0f);\n    float _9375 = 0.0f;\n    float _9376 = 0.0f;\n    float3 _9377 = 1.0f.xxx;\n    float _9378 = 0.0f;\n    float _6156 = clamp(s.specular, 0.0f, 1.0f);\n    float _6160 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6165 = (_6156 != 1.0f) || (_6160 != 1.5f);\n    bool _6173;\n    if (!_6165)\n    {\n        _6173 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6173 = _6165;\n    }\n    if (_6173)\n    {\n        float _6181 = (_6160 - 1.0f) / (_6160 + 1.0f);\n        f0 = lerp(min((_6181 * _6181).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6156, s.albedo, metallic.xxx);\n        _9352 = lerp(_6156, 1.0f, metallic);\n        _9351 = true;\n    }\n    float _6208 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6208 > 0.0f)\n    {\n        float _6216 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _9355 = _6208;\n        _9356 = _6216;\n        float _6223 = _6216 * _6216;\n        _9357 = _6223;\n        _9358 = _6223 * _6223;\n        float _6235 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _9360 = _6235;\n        _9353 = 1.0f - (_6208 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6235, 0.0f, 1.0f), 5.0f))));\n        _9351 = true;\n    }\n    float3 _6254 = max(s.sheen_color, 0.0f.xxx);\n    float _6263 = max(_6254.x, max(_6254.y, _6254.z));\n    if (_6263 > 0.0f)\n    {\n        float _6271 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _9361 = true;\n        _9362 = _6254;\n        _9363 = _6271;\n        _9364 = _6271 * _6271;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6271;\n        float _6288 = fa_sheen_albedo(param, param_1);\n        _9366 = _6288;\n        _9365 = 1.0f - min(_6263 * _6288, 1.0f);\n        _9351 = true;\n    }\n    _9354 = _9353 * _9365;\n    float _6307 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6307 != 0.0f)\n    {\n        float3 _6322 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6322;\n        if (dot(_6322, _6322) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6334 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6334.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6334.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6334.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6338 = t;\n        float3 _6339 = normalize(_6338);\n        t = _6339;\n        float3 _6364 = normalize((_6339 * cos(s.anisotropy_rotation)) + ((cross(n, _6339) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _9368 = _6364;\n        _9369 = cross(n, _6364);\n        float _6374 = roughness * roughness;\n        float _6380 = lerp(_6374, 1.0f, _6307 * _6307);\n        bool _6382 = _6307 > 0.0f;\n        _9370 = _6382 ? _6380 : _6374;\n        _9371 = _6382 ? _6374 : _6380;\n        _9367 = _6307;\n        _9351 = true;\n    }\n    float _6399 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6399 > 0.0f)\n    {\n        float3 _6414 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6414;\n        if (dot(_6414, _6414) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6425 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6425.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6425.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6425.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6429 = t_1;\n        float3 _6430 = normalize(_6429);\n        t_1 = _6430;\n        float3 _6439 = cross(n, _6430) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _9374 = normalize((t_1 * s.hair_flow.x) + (_6439 * s.hair_flow.y));\n        }\n        else\n        {\n            _9374 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6439 * sin(s.anisotropy_rotation)));\n        }\n        _9372 = true;\n        _9373 = _6399;\n        _9375 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _9376 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _9377 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _9378 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6399;\n        _9351 = true;\n    }\n    FaLayers _9407 = { _9351, _9352, _9353, _9354, _9355, _9356, _9357, _9358, i.world_normal, _9360, _9361, _9362, _9363, _9364, _9365, _9366, _9367, _9368, _9369, _9370, _9371, _9372, _9373, _9374, _9375, _9376, _9377, _9378 };\n    return _9407;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5962 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5965 = _5962.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5965 * _5965, exp2((-9.27999973297119140625f) * ndv)) * _5965) + _5962.y)) + _5962.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5543 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5550 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5557 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5563 = dot(bx.xyz, d);\n    float _5567 = dot(by.xyz, d);\n    float _5571 = dot(bz.xyz, d);\n    float _5577;\n    if (_5563 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5577 = (1.0f - _5543) / _5563;\n    }\n    else\n    {\n        float _5591;\n        if (_5563 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5591 = ((-1.0f) - _5543) / _5563;\n        }\n        else\n        {\n            _5591 = 1000000015047466219876688855040.0f;\n        }\n        _5577 = _5591;\n    }\n    float tx = _5577;\n    float _5608;\n    if (_5567 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5608 = (1.0f - _5550) / _5567;\n    }\n    else\n    {\n        float _5621;\n        if (_5567 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5621 = ((-1.0f) - _5550) / _5567;\n        }\n        else\n        {\n            _5621 = 1000000015047466219876688855040.0f;\n        }\n        _5608 = _5621;\n    }\n    float ty = _5608;\n    float _5637;\n    if (_5571 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5637 = (1.0f - _5557) / _5571;\n    }\n    else\n    {\n        float _5650;\n        if (_5571 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5650 = ((-1.0f) - _5557) / _5571;\n        }\n        else\n        {\n            _5650 = 1000000015047466219876688855040.0f;\n        }\n        _5637 = _5650;\n    }\n    float _5662 = tx;\n    float _5665 = (_5662 > 0.0f) ? _5662 : 1000000015047466219876688855040.0f;\n    tx = _5665;\n    float _5666 = ty;\n    float _5669 = (_5666 > 0.0f) ? _5666 : 1000000015047466219876688855040.0f;\n    ty = _5669;\n    float _5679 = min(_5665, min(_5669, (_5637 > 0.0f) ? _5637 : 1000000015047466219876688855040.0f));\n    if (_5679 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5695 = (fa_world_pos + (d * _5679)) - posw.xyz;\n    float3 _5700;\n    if (dot(_5695, _5695) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5700 = normalize(_5695);\n    }\n    else\n    {\n        _5700 = d;\n    }\n    return _5700;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5357 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5360 = _5357.x;\n    float _5362 = _5357.z;\n    float2 e = float2(_5360, _5362);\n    if (_5357.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5362)) * ((_5360 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5360)) * ((_5362 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5396_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5396_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5409;\n    if (lv == 0)\n    {\n        _5409 = 0.0f;\n    }\n    else\n    {\n        _5409 = res + 2.0f;\n    }\n    float _5419;\n    if (lv == 0)\n    {\n        _5419 = 0.0f;\n    }\n    else\n    {\n        _5419 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5409, _5419)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5465;\n    if (res > 64.5f)\n    {\n        _5465 = 5.0f;\n    }\n    else\n    {\n        _5465 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5480 = clamp(rough, 0.0f, 1.0f) * (_5465 - 1.0f);\n    int _5487 = int(min(floor(_5480), _5465 - 2.0f));\n    float _5492 = _5480 - float(_5487);\n    float3 param = d;\n    float2 _5496 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5487;\n    float2 param_4 = _5496;\n    float3 _5506 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5492 < 0.00200000009499490261077880859375f)\n    {\n        return _5506;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5487 + 1;\n    float2 param_8 = _5496;\n    return lerp(_5506, fa_probe_level(param_5, param_6, param_7, param_8), _5492.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_655_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5726 = (1.0f - _655_fa_rpa_tile.w) - _655_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5730 = _5726 > 0.0005000000237487256526947021484375f;\n    bool _5736;\n    if (_5730)\n    {\n        _5736 = _655_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5736 = _5730;\n    }\n    if (_5736)\n    {\n        float _5742 = rough * rough;\n        float _5771 = 0.60000002384185791015625f * _5742;\n        outc = lerp(lerp(_655_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_655_fa_env_horizon.xyz, _655_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5742)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5771, 0.0500000007450580596923828125f + _5771, d.y).xxx), ((_655_fa_env_sky.xyz + _655_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5742 * 0.60000002384185791015625f).xxx) * _5726;\n    }\n    float4 _5836;\n    float4 _5857;\n    float4 _5871;\n    float4 _5885;\n    float4 _5899;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _655_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5726;\n        bool _5826;\n        if (_5730)\n        {\n            _5826 = _655_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5826 = _5730;\n        }\n        bool run = _5826;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5836 = _655_fa_rpa_tile;\n            }\n            else\n            {\n                _5836 = _655_fa_rpb_tile;\n            }\n            origin = _5836.xy;\n            res = _5836.z;\n            wgt = _5836.w;\n            run = _5836.w > 0.0f;\n            if (t == 1)\n            {\n                _5857 = _655_fa_rpa_pos;\n            }\n            else\n            {\n                _5857 = _655_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5871 = _655_fa_rpa_bx;\n            }\n            else\n            {\n                _5871 = _655_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5885 = _655_fa_rpa_by;\n            }\n            else\n            {\n                _5885 = _655_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5899 = _655_fa_rpa_bz;\n            }\n            else\n            {\n                _5899 = _655_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5857;\n                float4 param_2 = _5871;\n                float4 param_3 = _5885;\n                float4 param_4 = _5899;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6518 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6518, _6518) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6518), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6546;\n            if (L.aniso >= 0.0f)\n            {\n                _6546 = L.b;\n            }\n            else\n            {\n                _6546 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6546, v), _6546), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6577 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6577.x) + (L.f90.xxx * _6577.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6647 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6647.x) + _6647.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6708 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6712 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6723 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6723;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6708;\n    float param_5 = _6712;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6708.xxx);\n    FaLayers _6740 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6740;\n    float3 param_8 = _6723;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6712;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7410 = fa_light_unshadowed(param, param_1);\n        float _7418 = dot(_7410.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7418 > bestPower)\n        {\n            bestPower = _7418;\n            best = n;\n        }\n    }\n    float3 lit = (_655_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7447 = fa_light(param_2, param_3);\n        float _7455;\n        if (dot(s.normal, _7447.direction) > 0.5f)\n        {\n            _7455 = 1.0f;\n        }\n        else\n        {\n            _7455 = _7461_dark;\n        }\n        lit += ((s.albedo * _7447.color) * _7455);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7461_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2370_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2370_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4654 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4657;\n            if (_4654 == 0)\n            {\n                _4657 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4665;\n                if (_4654 == 1)\n                {\n                    _4665 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4673;\n                    if (_4654 == 2)\n                    {\n                        _4673 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4681;\n                        if (_4654 == 3)\n                        {\n                            _4681 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4691 = (_4654 == 4).xxx;\n                            _4681 = float3(_4691.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4691.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4691.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4673 = _4681;\n                    }\n                    _4665 = _4673;\n                }\n                _4657 = _4665;\n            }\n            paint = lerp(_4657, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4713 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    float _4723 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4726 = _4713 > 0;\n    bool _4735;\n    if (_4726)\n    {\n        int param = _4713 - 1;\n        _4735 = _4723 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4735 = _4726;\n    }\n    if (_4735)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4739 = _4713 > 1;\n        bool _4746;\n        if (_4739)\n        {\n            _4746 = _4723 > _2370_fa_shadow_split.x;\n        }\n        else\n        {\n            _4746 = _4739;\n        }\n        if (_4746)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4750 = _4713 > 2;\n        bool _4757;\n        if (_4750)\n        {\n            _4757 = _4723 > _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            _4757 = _4750;\n        }\n        if (_4757)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4761 = _4713 > 3;\n        bool _4768;\n        if (_4761)\n        {\n            _4768 = _4723 > _2370_fa_shadow_split.z;\n        }\n        else\n        {\n            _4768 = _4761;\n        }\n        if (_4768)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7554 = int2(frag) & int2(3, 3);\n    int _7557 = _7554.x;\n    int _7560 = _7554.y;\n    int _7561 = _7560 & 1;\n    int _7574 = _7560 >> 1;\n    return (float((4 * ((2 * ((_7557 & 1) ^ _7561)) + _7561)) + ((2 * ((_7557 >> 1) ^ _7574)) + _7574)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7597 = _655_fa_retro.z > 0.5f;\n    if (_7597)\n    {\n        float3 param = c;\n        float3 _7602 = fa_linear_to_srgb(param);\n        c = _7602;\n    }\n    float _7607 = exp2(_655_fa_retro.x) - 1.0f;\n    float _7612;\n    if (_655_fa_retro.y > 0.5f)\n    {\n        float _7622;\n        if (gl_FragCoord.x >= _655_fa_stereo_px.x)\n        {\n            _7622 = _655_fa_stereo_px.x;\n        }\n        else\n        {\n            _7622 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7622, 0.0f);\n        _7612 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7612 = 0.5f;\n    }\n    c = floor((c * _7607) + _7612.xxx) / _7607.xxx;\n    if (_7597)\n    {\n        float3 param_2 = c;\n        float3 _7652 = fa_srgb_to_linear(param_2);\n        c = _7652;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9122 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9122 = -_9122;\n    }\n    float2 param = fa_uv;\n    float2 _8690 = fa_retro_uv(param);\n    bool _8697 = _655_fa_stereo_px.x > 0.0f;\n    bool _8705;\n    if (_8697)\n    {\n        _8705 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n    }\n    else\n    {\n        _8705 = _8697;\n    }\n    float4 _8706;\n    if (_8705)\n    {\n        _8706 = _655_fa_camera_pos_r;\n    }\n    else\n    {\n        _8706 = _655_fa_camera_pos;\n    }\n    float3 _8718 = normalize(_8706.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9135 = { fa_world_pos, _9122, fa_world_tangent, _8690, fa_vertex_color, _8718, gl_FrontFacing };\n    SurfaceInput param_2 = _9135;\n    Surface _8726 = fa_standard_surface(param_2);\n    float3 _9153 = _8726.albedo;\n    float _9154 = _8726.alpha;\n    float3 _9155 = _8726.normal;\n    float _9156 = _8726.metallic;\n    float _9157 = _8726.roughness;\n    float _9158 = _8726.occlusion;\n    float3 _9159 = _8726.emission;\n    float _9160 = _8726.clearcoat;\n    float _9161 = _8726.clearcoat_roughness;\n    float3 _9162 = _8726.sheen_color;\n    float _9163 = _8726.sheen_roughness;\n    float _9164 = _8726.anisotropy;\n    float _9165 = _8726.anisotropy_rotation;\n    float _9166 = _8726.specular;\n    float _9167 = _8726.ior;\n    float3 _9168 = _8726.specular_color;\n    float _9169 = _8726.transmission;\n    float _9170 = _8726.thickness;\n    float3 _9171 = _8726.attenuation_color;\n    float _9172 = _8726.attenuation_distance;\n    float _9173 = _8726.hair;\n    float _9174 = _8726.hair_shift;\n    float _9175 = _8726.hair_secondary_shift;\n    float3 _9176 = _8726.hair_secondary_color;\n    float _9177 = _8726.hair_wrap;\n    float2 _9178 = _8726.hair_flow;\n    SurfaceInput _9143 = { fa_world_pos, _9122, fa_world_tangent, _8690, fa_vertex_color, _8718, gl_FrontFacing };\n    SurfaceInput param_3 = _9143;\n    Surface param_4 = _8726;\n    surface(param_3, param_4);\n    _9153 = param_4.albedo;\n    _9154 = param_4.alpha;\n    _9155 = param_4.normal;\n    _9156 = param_4.metallic;\n    _9157 = param_4.roughness;\n    _9158 = param_4.occlusion;\n    _9159 = param_4.emission;\n    _9160 = param_4.clearcoat;\n    _9161 = param_4.clearcoat_roughness;\n    _9162 = param_4.sheen_color;\n    _9163 = param_4.sheen_roughness;\n    _9164 = param_4.anisotropy;\n    _9165 = param_4.anisotropy_rotation;\n    _9166 = param_4.specular;\n    _9167 = param_4.ior;\n    _9168 = param_4.specular_color;\n    _9169 = param_4.transmission;\n    _9170 = param_4.thickness;\n    _9171 = param_4.attenuation_color;\n    _9172 = param_4.attenuation_distance;\n    _9173 = param_4.hair;\n    _9174 = param_4.hair_shift;\n    _9175 = param_4.hair_secondary_shift;\n    _9176 = param_4.hair_secondary_color;\n    _9177 = param_4.hair_wrap;\n    _9178 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9122;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9153 = param_7;\n    _9155 = param_8;\n    if (_655_fa_emissive.w < 0.5f)\n    {\n        Surface _9284 = { _9153, _9154, _9155, _9156, _9157, _9158, _9159, _9160, _9161, _9162, _9163, _9164, _9165, _9166, _9167, _9168, _9169, _9170, _9171, _9172, _9173, _9174, _9175, _9176, _9177, _9178 };\n        Surface param_9 = _9284;\n        float3 param_10 = _9122;\n        fa_apply_weather(param_9, param_10);\n        _9153 = param_9.albedo;\n        _9154 = param_9.alpha;\n        _9155 = param_9.normal;\n        _9156 = param_9.metallic;\n        _9157 = param_9.roughness;\n        _9158 = param_9.occlusion;\n        _9159 = param_9.emission;\n        _9160 = param_9.clearcoat;\n        _9161 = param_9.clearcoat_roughness;\n        _9162 = param_9.sheen_color;\n        _9163 = param_9.sheen_roughness;\n        _9164 = param_9.anisotropy;\n        _9165 = param_9.anisotropy_rotation;\n        _9166 = param_9.specular;\n        _9167 = param_9.ior;\n        _9168 = param_9.specular_color;\n        _9169 = param_9.transmission;\n        _9170 = param_9.thickness;\n        _9171 = param_9.attenuation_color;\n        _9172 = param_9.attenuation_distance;\n        _9173 = param_9.hair;\n        _9174 = param_9.hair_shift;\n        _9175 = param_9.hair_secondary_shift;\n        _9176 = param_9.hair_secondary_color;\n        _9177 = param_9.hair_wrap;\n        _9178 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_655_fa_emissive.w > 0.5f)\n    {\n        result = _9153;\n    }\n    else\n    {\n        float3 _8777 = _9155;\n        float3 _8778 = normalize(_8777);\n        _9155 = _8778;\n        SurfaceInput _9151 = { fa_world_pos, _9122, fa_world_tangent, _8690, fa_vertex_color, _8718, gl_FrontFacing };\n        SurfaceInput param_11 = _9151;\n        Surface _9337 = { _9153, _9154, _8778, _9156, _9157, _9158, _9159, _9160, _9161, _9162, _9163, _9164, _9165, _9166, _9167, _9168, _9169, _9170, _9171, _9172, _9173, _9174, _9175, _9176, _9177, _9178 };\n        Surface param_12 = _9337;\n        float3 _8789 = lighting(param_11, param_12);\n        result = _8789;\n    }\n    float3 _8793 = result;\n    float3 _8794 = _8793 + _9159;\n    result = _8794;\n    float3 param_13 = _8794;\n    float3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _8803 = _655_fa_fog.w > 0.0f;\n    bool _8810;\n    if (!_8803)\n    {\n        _8810 = _655_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _8810 = _8803;\n    }\n    if (_8810)\n    {\n        bool _8826;\n        if (_8697)\n        {\n            _8826 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n        }\n        else\n        {\n            _8826 = _8697;\n        }\n        float4 _8827;\n        if (_8826)\n        {\n            _8827 = _655_fa_camera_pos_r;\n        }\n        else\n        {\n            _8827 = _655_fa_camera_pos;\n        }\n        float3 _8837 = fa_world_pos - _8827.xyz;\n        float _8843 = dot(_8837, _655_fa_fog_c.xyz);\n        bool _8847 = _655_fa_fog_c.w > 0.5f;\n        float _8848;\n        if (_8847)\n        {\n            _8848 = _8843;\n        }\n        else\n        {\n            _8848 = length(_8837);\n        }\n        float _8860 = _8848 - _655_fa_fog_b.x;\n        if (_8860 > 0.0f)\n        {\n            float _8869 = _655_fa_fog.w * _8860;\n            float tau = _8869 * _8869;\n            if (_655_fa_fog_b.y > 0.0f)\n            {\n                float _8885;\n                if (_8847)\n                {\n                    _8885 = fa_world_pos.y - (_655_fa_fog_c.y * _8843);\n                }\n                else\n                {\n                    bool _8905;\n                    if (_8697)\n                    {\n                        _8905 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8905 = _8697;\n                    }\n                    float4 _8906;\n                    if (_8905)\n                    {\n                        _8906 = _655_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8906 = _655_fa_camera_pos;\n                    }\n                    _8885 = _8906.y;\n                }\n                float _8925 = lerp(_8885, fa_world_pos.y, clamp(_655_fa_fog_b.x / _8848, 0.0f, 1.0f));\n                float _8929 = fa_world_pos.y - _8925;\n                float _8934 = _8925 - _655_fa_fog_b.z;\n                float _8939 = fa_world_pos.y - _655_fa_fog_b.z;\n                bool _8942 = _8934 <= 0.0f;\n                bool _8943 = !_8942;\n                bool _8949;\n                if (_8943)\n                {\n                    _8949 = _655_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8949 = _8942;\n                }\n                float _8950;\n                if (_8949)\n                {\n                    _8950 = _655_fa_fog_b.y;\n                }\n                else\n                {\n                    _8950 = _655_fa_fog_b.y * exp(-min(_655_fa_fog_b.w * _8934, 80.0f));\n                }\n                bool _8977;\n                if (_8943)\n                {\n                    _8977 = _655_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8977 = _8942;\n                }\n                float _8978;\n                if (_8977)\n                {\n                    _8978 = _655_fa_fog_b.y * _8934;\n                }\n                else\n                {\n                    _8978 = (_655_fa_fog_b.y * (1.0f - exp(-min(_655_fa_fog_b.w * _8934, 80.0f)))) / _655_fa_fog_b.w;\n                }\n                bool _9003 = _8939 <= 0.0f;\n                bool _9010;\n                if (!_9003)\n                {\n                    _9010 = _655_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9010 = _9003;\n                }\n                float _9011;\n                if (_9010)\n                {\n                    _9011 = _655_fa_fog_b.y * _8939;\n                }\n                else\n                {\n                    _9011 = (_655_fa_fog_b.y * (1.0f - exp(-min(_655_fa_fog_b.w * _8939, 80.0f)))) / _655_fa_fog_b.w;\n                }\n                float _9038;\n                if (abs(_8929) < 0.001000000047497451305389404296875f)\n                {\n                    _9038 = _8950;\n                }\n                else\n                {\n                    _9038 = (_9011 - _8978) / _8929;\n                }\n                tau += (_8860 * max(_9038, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_655_fa_retro.w > 0.5f)\n            {\n                f = clamp((_8848 - _655_fa_retro_b.x) / max(_655_fa_retro_b.y - _655_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _655_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_655_fa_retro.x > 0.0f)\n    {\n        float3 param_15 = result;\n        float3 _9108 = fa_retro_depth(param_15);\n        result = _9108;\n    }\n    fa_frag_color = float4(result, _9154);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_655",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7461",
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
            "inst_name": "_655",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7461",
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
            "inst_name": "_655",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7461",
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
            "inst_name": "_655",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7461",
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
