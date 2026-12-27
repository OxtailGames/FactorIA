{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6089[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _11276 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _698_fa_camera_pos : packoffset(c0);\n    float4 _698_fa_ambient : packoffset(c1);\n    float4 _698_fa_base_color : packoffset(c2);\n    float4 _698_fa_emissive : packoffset(c3);\n    float4 _698_fa_model_emissive : packoffset(c4);\n    float4 _698_fa_pbr : packoffset(c5);\n    float4 _698_fa_maps : packoffset(c6);\n    float4 _698_fa_fog : packoffset(c7);\n    float4 _698_fa_fog_b : packoffset(c8);\n    float4 _698_fa_fog_c : packoffset(c9);\n    float4 _698_fa_counts : packoffset(c10);\n    float4 _698_fa_env_sky : packoffset(c11);\n    float4 _698_fa_env_horizon : packoffset(c12);\n    float4 _698_fa_time : packoffset(c13);\n    float4 _698_fa_cl_vpx : packoffset(c14);\n    float4 _698_fa_cl_vpy : packoffset(c15);\n    float4 _698_fa_cl_vpw : packoffset(c16);\n    float4 _698_fa_cl_fwd : packoffset(c17);\n    float4 _698_fa_cl_grid : packoffset(c18);\n    float4 _698_fa_cl_info : packoffset(c19);\n    float4 _698_fa_layers_a : packoffset(c20);\n    float4 _698_fa_layers_b : packoffset(c21);\n    float4 _698_fa_layers_c : packoffset(c22);\n    float4 _698_fa_layers_d : packoffset(c23);\n    float4 _698_fa_ct_a : packoffset(c24);\n    float4 _698_fa_ct_b : packoffset(c25);\n    float4 _698_fa_ct_vpx : packoffset(c26);\n    float4 _698_fa_ct_vpy : packoffset(c27);\n    float4 _698_fa_ct_vpw : packoffset(c28);\n    float4 _698_fa_ct_fwd : packoffset(c29);\n    float4 _698_fa_tr_a : packoffset(c30);\n    float4 _698_fa_tr_b : packoffset(c31);\n    float4 _698_fa_probe_sh[9] : packoffset(c32);\n    float4 _698_fa_atlas : packoffset(c41);\n    float4 _698_fa_rpa_tile : packoffset(c42);\n    float4 _698_fa_rpa_pos : packoffset(c43);\n    float4 _698_fa_rpa_bx : packoffset(c44);\n    float4 _698_fa_rpa_by : packoffset(c45);\n    float4 _698_fa_rpa_bz : packoffset(c46);\n    float4 _698_fa_rpb_tile : packoffset(c47);\n    float4 _698_fa_rpb_pos : packoffset(c48);\n    float4 _698_fa_rpb_bx : packoffset(c49);\n    float4 _698_fa_rpb_by : packoffset(c50);\n    float4 _698_fa_rpb_bz : packoffset(c51);\n    float4 _698_fa_gi : packoffset(c52);\n    float4 _698_fa_gi_px : packoffset(c53);\n    float4 _698_fa_retro : packoffset(c54);\n    float4 _698_fa_retro_b : packoffset(c55);\n    float4 _698_fa_layers_e : packoffset(c56);\n    float4 _698_fa_layers_f : packoffset(c57);\n    float4 _698_fa_leaf_a : packoffset(c58);\n    float4 _698_fa_leaf_b : packoffset(c59);\n    float4 _698_fa_weather : packoffset(c60);\n    float4 _698_fa_weather2 : packoffset(c61);\n    float4 _698_fa_weather3 : packoffset(c62);\n    float4 _698_fa_weather4 : packoffset(c63);\n    float4 _698_fa_camera_pos_r : packoffset(c64);\n    float4 _698_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2386_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2386_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2386_fa_shadow_info[4] : packoffset(c20);\n    float4 _2386_fa_shadow_split : packoffset(c24);\n    float4 _2386_fa_shadow_cfg : packoffset(c25);\n    float4 _2386_fa_shadow_bias : packoffset(c26);\n    float4 _2386_fa_shadow_eye : packoffset(c27);\n    float4 _2386_fa_shadow_fwd : packoffset(c28);\n    float4 _2386_fa_shadow_lcfg : packoffset(c29);\n    float4 _2386_fa_vsm_win[12] : packoffset(c30);\n    float4 _2386_fa_vsm_ax : packoffset(c42);\n    float4 _2386_fa_vsm_ay : packoffset(c43);\n    float4 _2386_fa_vsm_az : packoffset(c44);\n    float4 _2386_fa_vsm_sel : packoffset(c45);\n    float4 _2386_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7473_dark : packoffset(c0);\n    float _7473_fa_pad0 : packoffset(c0.y);\n    float _7473_fa_pad1 : packoffset(c0.z);\n    float _7473_fa_pad2 : packoffset(c0.w);\n    float _7473_skyAmount : packoffset(c1);\n    float _7473_fa_pad3 : packoffset(c1.y);\n    float _7473_fa_pad4 : packoffset(c1.z);\n    float _7473_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7550;\n    if (_698_fa_retro_b.z > 0.5f)\n    {\n        _7550 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7550 = uv;\n    }\n    return _7550;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1648 = _698_fa_cl_info.x < 0.0f;\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = _698_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1663;\n    if (!_1655)\n    {\n        _1663 = _698_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1663 = _1655;\n    }\n    bool _1670;\n    if (!_1663)\n    {\n        _1670 = _698_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = _698_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1687 = float4(world_pos, 1.0f);\n    float _1693 = dot(_698_fa_cl_vpw, _1687);\n    if (!(_1693 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1715 = float2(dot(_698_fa_cl_vpx, _1687), dot(_698_fa_cl_vpy, _1687)) / _1693.xx;\n    int _1719 = int(_698_fa_cl_grid.x);\n    int _1723 = int(_698_fa_cl_grid.y);\n    int param = (int(_698_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_698_fa_cl_fwd.xyz, world_pos) + _698_fa_cl_fwd.w, _698_fa_cl_grid.w) / _698_fa_cl_grid.w) * _698_fa_cl_grid.z)), 0, int(_698_fa_cl_info.y) - 1) * _1723) + clamp(int(floor(((_1715.y * 0.5f) + 0.5f) * _698_fa_cl_grid.y)), 0, _1723 - 1)) * _1719)) + clamp(int(floor(((_1715.x * 0.5f) + 0.5f) * _698_fa_cl_grid.x)), 0, _1719 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1799 = fa_cluster_texel(param);\n    return int2(int(_1799.x), int(_1799.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7082 = dot(_698_fa_ct_fwd.xyz, world_pos) + _698_fa_ct_fwd.w;\n    float _7085 = fwidth(_7082);\n    bool _7088 = _698_fa_ct_b.y > 0.5f;\n    bool _7095;\n    if (!_7088)\n    {\n        _7095 = _698_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7095 = _7088;\n    }\n    if (_7095)\n    {\n        fa_rt_slope = min(1.5f * _7085, 0.100000001490116119384765625f * _7082);\n    }\n    fa_cl_ndir = int(_698_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7110 = fa_cluster_lookup(param);\n    fa_cl_slot = _7110.x;\n    fa_cl_local = _7110.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7534 = fa_linear_to_srgb(param);\n        c = _7534;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7542 = fa_srgb_to_linear(param_1);\n            c = _7542;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _504;\n    if (i.front_facing)\n    {\n        _504 = i.world_normal;\n    }\n    else\n    {\n        _504 = -i.world_normal;\n    }\n    float3 _528 = normalize(i.world_tangent.xyz - (_504 * dot(_504, i.world_tangent.xyz)));\n    float3 _556 = normalize(((_528 * m.x) + ((cross(_504, _528) * i.world_tangent.w) * m.y)) + (_504 * m.z));\n    float3 _559;\n    if (i.front_facing)\n    {\n        _559 = _556;\n    }\n    else\n    {\n        _559 = -_556;\n    }\n    return _559;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _698_fa_env_horizon.w);\n    float param = _698_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7696 = fa_tex_fix(param_2, param_3);\n    float4 _11170 = base_t;\n    _11170.x = _7696.x;\n    _11170.y = _7696.y;\n    _11170.z = _7696.z;\n    base_t = _11170;\n    float4 _7710 = (_11170 * _698_fa_base_color) * i.vertex_color;\n    float3 _10878 = i.world_normal;\n    float2 _10901 = 0.0f.xx;\n    if (_698_fa_maps.z > 0.5f)\n    {\n        float param_4 = _698_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _698_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7745 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7745 * 2.0f) - 1.0f.xxx;\n        bool _7752 = _698_fa_layers_f.w > 0.5f;\n        bool _7759;\n        if (_7752)\n        {\n            _7759 = _698_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7759 = _7752;\n        }\n        if (_7759)\n        {\n            _10901 = m.xy;\n        }\n        else\n        {\n            float3 _7768 = m;\n            float2 _7770 = _7768.xy * _698_fa_maps.x;\n            float3 _11178 = _7768;\n            _11178.x = _7770.x;\n            _11178.y = _7770.y;\n            m = _11178;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11178;\n            _10878 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _698_fa_env_horizon.w);\n    float param_10 = _698_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7800 = fa_tex_fix(param_12, param_13);\n    float4 _11181 = mrt;\n    _11181.x = _7800.x;\n    _11181.y = _7800.y;\n    _11181.z = _7800.z;\n    mrt = _11181;\n    float4 _7830 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _698_fa_env_horizon.w);\n    float param_14 = _698_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7830.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7841 = fa_tex_fix(param_16, param_17);\n    float param_18 = _698_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _698_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7873 = fa_tex_fix(param_20, param_21);\n    float _10883 = _698_fa_layers_a.x;\n    float _10884 = _698_fa_layers_a.y;\n    float _10887 = _698_fa_layers_a.z;\n    float _10886 = _698_fa_layers_b.w;\n    float _10889 = _698_fa_layers_c.x;\n    if (_698_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_698_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10883 *= _7841.y;\n            _10884 *= _7841.z;\n            _10886 *= _7830.w;\n        }\n        if (_698_fa_layers_c.z > 1.5f)\n        {\n            _10887 *= mrt.x;\n            _10889 *= mrt.w;\n        }\n    }\n    Surface _10928 = { _7710.xyz, _7710.w, _10878, clamp(_698_fa_pbr.x * _7800.z, 0.0f, 1.0f), clamp(_698_fa_pbr.y * _7800.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_698_fa_maps.y * (_7841.x - 1.0f)), _698_fa_emissive.xyz + (_698_fa_model_emissive.xyz * _7873), _10883, _10884, _698_fa_layers_b.xyz, _10886, _10887, _698_fa_layers_a.w, _10889, _698_fa_layers_c.y, _698_fa_layers_d.xyz, _698_fa_tr_a.x, _698_fa_tr_a.y, _698_fa_tr_b.xyz, _698_fa_tr_a.z, _698_fa_layers_e.x, _698_fa_layers_e.y, _698_fa_layers_e.z, _698_fa_layers_f.xyz, _698_fa_layers_e.w, _10901 };\n    return _10928;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1879 = rect.zw - rect.xy;\n    float2 _1883 = _1879 * atlas;\n    float2 _1887 = ddx * _1883;\n    float2 _1891 = ddy * _1883;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1879), clamp(0.5f * log2(max(max(dot(_1887, _1887), dot(_1891, _1891)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1924 = _698_fa_counts.y < 0.5f;\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = _698_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    if (_1931)\n    {\n        return;\n    }\n    float3 _1937 = ddx(world_pos);\n    float3 _1940 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1944 = fa_cluster_texel(param);\n    int _1948 = int(_1944.w);\n    if (_1948 < 1)\n    {\n        return;\n    }\n    int _1958 = int(_698_fa_counts.y + 0.5f);\n    int param_1 = _1958;\n    float4 _1962 = fa_light_texel(param_1);\n    float2 _1965 = _1962.yz;\n    int _1969 = int(_1962.w);\n    int param_2 = _1958 + 1;\n    float4 _1974 = fa_light_texel(param_2);\n    float _1975 = _1974.x;\n    int _1981 = int(_698_fa_counts.w + 0.5f) - 1;\n    int _1985 = int(_1944.z);\n    float3 _2250;\n    for (int k = 0; k < _1948; k++)\n    {\n        int _1998 = _1985 + k;\n        int param_3 = _1969 + (_1998 >> 2);\n        int _2015 = (_1958 + 2) + (int(fa_light_texel(param_3)[_1998 & 3]) * 7);\n        int param_4 = _2015 + 6;\n        float4 _2020 = fa_light_texel(param_4);\n        if (((int(_2020.w + 0.5f) >> _1981) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2015;\n        float4 _2035 = fa_light_texel(param_5);\n        int param_6 = _2015 + 1;\n        float4 _2040 = fa_light_texel(param_6);\n        int param_7 = _2015 + 2;\n        float4 _2045 = fa_light_texel(param_7);\n        float3 _2048 = _2035.xyz;\n        float _2053 = dot(_2048, world_pos) + _2035.w;\n        float3 _2055 = _2040.xyz;\n        float _2060 = dot(_2055, world_pos) + _2040.w;\n        float3 _2062 = _2045.xyz;\n        float _2067 = dot(_2062, world_pos) + _2045.w;\n        bool _2072 = abs(_2053) > 0.5f;\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2060) > 0.5f;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        bool _2088;\n        if (!_2080)\n        {\n            _2088 = abs(_2067) > 0.5f;\n        }\n        else\n        {\n            _2088 = _2080;\n        }\n        if (_2088)\n        {\n            continue;\n        }\n        float _2103 = clamp(dot(geo_normal, normalize(_2062)) * _2020.z, 0.0f, 1.0f);\n        if (_2103 <= 0.0f)\n        {\n            continue;\n        }\n        float _2123 = (clamp((0.5f - abs(_2067)) * 10.0f, 0.0f, 1.0f) * _2103) * _2020.x;\n        float2 _2131 = float2(_2053 + 0.5f, 0.5f - _2060);\n        float2 _2141 = float2(dot(_2048, _1937), dot(_2055, _1937));\n        float2 _2151 = float2(dot(_2048, _1940), dot(_2055, _1940));\n        int param_8 = _2015 + 5;\n        float4 _2156 = fa_light_texel(param_8);\n        int param_9 = _2015 + 3;\n        float4 _2161 = fa_light_texel(param_9);\n        int param_10 = _2015 + 4;\n        float4 _2166 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2156.xyz;\n        bool _2176 = _2161.z > _2161.x;\n        if (_2176)\n        {\n            float4 param_11 = _2161;\n            float2 param_12 = _2131;\n            float2 param_13 = _1965;\n            float2 param_14 = _2141;\n            float2 param_15 = _2151;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1975 > 0.5f) && (_1975 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2202 = fa_dc_to_linear(param_16);\n                float4 _10979 = tx;\n                _10979.x = _2202.x;\n                _10979.y = _2202.y;\n                _10979.z = _2202.z;\n                tx = _10979;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2123 * tex_a) * _2156.w, 0.0f, 1.0f).xxx);\n        if (_2166.z > _2166.x)\n        {\n            float4 param_17 = _2166;\n            float2 param_18 = _2131;\n            float2 param_19 = _1965;\n            float2 param_20 = _2141;\n            float2 param_21 = _2151;\n            float4 _2246 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1975 > 1.5f)\n            {\n                float3 param_22 = _2246.xyz;\n                float3 _2256 = fa_dc_to_srgb(param_22);\n                _2250 = _2256;\n            }\n            else\n            {\n                _2250 = _2246.xyz;\n            }\n            float3 _2265 = (_2250 * 2.0f) - 1.0f.xxx;\n            float2 _2270 = _2265.xy * _2020.y;\n            float3 _2292 = (normalize(_2048) * _2270.x) + (normalize(_2055) * _2270.y);\n            float3 _2295 = normalize(normal);\n            normal = normalize(lerp(_2295, normalize((_2295 * max(_2265.z, 0.0500000007450580596923828125f)) + (_2292 - (_2295 * dot(_2295, _2292)))), clamp(_2123 * (_2176 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8204 = ix < org.x;\n    bool _8213;\n    if (!_8204)\n    {\n        _8213 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8213 = _8204;\n    }\n    bool _8221;\n    if (!_8213)\n    {\n        _8221 = iz < org.y;\n    }\n    else\n    {\n        _8221 = _8213;\n    }\n    bool _8230;\n    if (!_8221)\n    {\n        _8230 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8230 = _8221;\n    }\n    if (_8230)\n    {\n        return 0.0f;\n    }\n    int _8240 = ((ix & 31) * 32) + (iz & 31);\n    int _8245 = base + (_8240 >> 2);\n    float4 _8256 = fa_light_tex.Load(int3(int2(_8245 & 1023, _8245 >> 10), 0));\n    int _8259 = _8240 & 3;\n    float _8263;\n    if (_8259 == 0)\n    {\n        _8263 = _8256.x;\n    }\n    else\n    {\n        float _8271;\n        if (_8259 == 1)\n        {\n            _8271 = _8256.y;\n        }\n        else\n        {\n            float _8279;\n            if (_8259 == 2)\n            {\n                _8279 = _8256.z;\n            }\n            else\n            {\n                _8279 = _8256.w;\n            }\n            _8271 = _8279;\n        }\n        _8263 = _8271;\n    }\n    return float(y < (_8263 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_698_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8309 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8314 = _8309.xz - 0.5f.xx;\n    float2 _8317 = floor(_8314);\n    float2 _8321 = _8314 - _8317;\n    int _8325 = int(_8317.x);\n    int _8329 = int(_8317.y);\n    int _8333 = int(_698_fa_weather3.x);\n    int2 _8341 = int2(int(_698_fa_weather3.y), int(_698_fa_weather3.z));\n    int param = _8325;\n    int param_1 = _8329;\n    float _8349 = _8309.y;\n    float param_2 = _8349;\n    int param_3 = _8333;\n    int2 param_4 = _8341;\n    int _8357 = _8325 + 1;\n    int param_5 = _8357;\n    int param_6 = _8329;\n    float param_7 = _8349;\n    int param_8 = _8333;\n    int2 param_9 = _8341;\n    int _8371 = _8329 + 1;\n    int param_10 = _8325;\n    int param_11 = _8371;\n    float param_12 = _8349;\n    int param_13 = _8333;\n    int2 param_14 = _8341;\n    int param_15 = _8357;\n    int param_16 = _8371;\n    float param_17 = _8349;\n    int param_18 = _8333;\n    int2 param_19 = _8341;\n    float _8401 = _8321.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8401), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8401), _8321.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _698_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7991 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8001 = _7991 + dot(_7991, _7991.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8001.x + _8001.y) * _8001.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8015 = floor(p);\n    float2 _8018 = frac(p);\n    float2 _8026 = (_8018 * _8018) * (3.0f.xx - (_8018 * 2.0f));\n    float2 _8031 = mod(_8015, period.xx);\n    float2 _8038 = mod(_8015 + 1.0f.xx, period.xx);\n    float2 param = _8031;\n    float2 param_1 = float2(_8038.x, _8031.y);\n    float _8050 = _8026.x;\n    float2 param_2 = float2(_8031.x, _8038.y);\n    float2 param_3 = _8038;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8050), lerp(fa_hash21(param_2), fa_hash21(param_3), _8050), _8026.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8093 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8093 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8101 = xz * 3.0f;\n    float2 _8107 = mod(floor(_8101), 3840.0f.xx);\n    float2 param = _8107 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8125 = frac(_8101) - 0.5f.xx;\n    float2 param_1 = _8107 + 3.0f.xx;\n    float2 param_2 = _8107 + 29.0f.xx;\n    float2 _8143 = _8125 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8107 + 17.0f.xx;\n    float _8155 = frac((_698_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8158 = length(_8143);\n    float _8163 = _8158 - (_8155 * 0.3499999940395355224609375f);\n    return (_8143 / max(_8158, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8163 * 70.0f) * (((1.0f - _8155) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8163)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8125.x), abs(_8125.y))))) * _8093);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8417 = clamp(_698_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8417;\n    float _8421 = clamp(_698_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8421;\n    float _8425 = clamp(_698_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8425;\n    if (((_8417 <= 0.0f) && (_8421 <= 0.0f)) && (_8425 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8443 = 1.0f - fa_shelter(param);\n    float _8445 = wet;\n    float _8446 = _8445 * _8443;\n    wet = _8446;\n    float _8448 = snow;\n    float _8449 = _8448 * _8443;\n    snow = _8449;\n    float _8451 = pud;\n    float _8452 = _8451 * _8443;\n    pud = _8452;\n    if (((_8446 <= 0.0f) && (_8449 <= 0.0f)) && (_8452 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8467 = s.normal;\n    float _8471 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8467).y);\n    float _8474 = s.metallic;\n    float _8476 = 1.0f - clamp(_8474, 0.0f, 1.0f);\n    float _8480 = 1.0f - _8471;\n    float _8481 = wet * _8480;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8481) * _8476));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8481);\n    float _8504 = (0.300000011920928955078125f * _8481) * _8476;\n    if (_8504 > s.clearcoat)\n    {\n        s.clearcoat = _8504;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8517;\n    if (pud > 0.0f)\n    {\n        _8517 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8517 = 0.0f;\n    }\n    if (_8517 > 0.0f)\n    {\n        float2 _8535 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8535 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8535 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8569 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8517) * _8480;\n        if (_8569 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8569.xxx);\n            float _8584 = clamp(_698_fa_weather2.x, 0.0f, 1.0f);\n            if (_8584 > 0.0f)\n            {\n                float2 param_5 = _8535;\n                float param_6 = _8584;\n                float param_7 = fa_footprint;\n                float2 _8596 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8596.x, 0.0f, _8596.y) * _8569);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8569));\n            s.metallic *= (1.0f - _8569);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8569);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8569);\n            s.clearcoat = max(s.clearcoat, _8569);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_698_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8471 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8480;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8471);\n    s.clearcoat *= _8480;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8685 = float(3 << rootLevel);\n    float span = _8685;\n    float3 _8691 = floor(rel / _8685.xxx);\n    bool _8694 = any(bool3(_8691.x < 0.0f.xxx.x, _8691.y < 0.0f.xxx.y, _8691.z < 0.0f.xxx.z));\n    bool _8702;\n    if (!_8694)\n    {\n        _8702 = any(bool3(_8691.x >= dims.x, _8691.y >= dims.y, _8691.z >= dims.z));\n    }\n    else\n    {\n        _8702 = _8694;\n    }\n    if (_8702)\n    {\n        return 0;\n    }\n    int _8722 = int((_8691.x + (dims.x * (_8691.y + (dims.y * _8691.z)))) + 0.5f);\n    int param = base + (_8722 / 4);\n    int code = int(fa_light_texel(param)[_8722 & 3]);\n    float3 org = _8691 * span;\n    int _8740 = rootLevel + 2;\n    for (int k = 0; (k < _8740) && (code > 0); k++)\n    {\n        float _8753 = span;\n        float _8754 = _8753 * 0.5f;\n        span = _8754;\n        float3 _8756 = org;\n        float3 _8761 = step(_8756 + _8754.xxx, rel);\n        org = _8756 + (_8761 * _8754);\n        int _8779 = int(((_8761.x + (2.0f * _8761.y)) + (4.0f * _8761.z)) + 0.5f);\n        int param_1 = (base + code) + (_8779 / 4);\n        code = int(fa_light_texel(param_1)[_8779 & 3]);\n    }\n    int _8796;\n    if (code < 0)\n    {\n        _8796 = -code;\n    }\n    else\n    {\n        _8796 = 0;\n    }\n    return _8796;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5412_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5412_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5373 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5376 = _5373.x;\n    float _5378 = _5373.z;\n    float2 e = float2(_5376, _5378);\n    if (_5373.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5378)) * ((_5376 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5376)) * ((_5378 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8811 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8819 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8827 = fa_light_texel(param_2);\n    float _8831 = max(_8811.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8839 = (fa_world_pos - _8811.xyz) / _8831.xxx;\n    int _8846 = region + int(_8827.x + 0.5f);\n    int param_3 = _8846;\n    float3 param_4 = _8839;\n    float3 param_5 = _8819.xyz;\n    int param_6 = int(_8819.w + 0.5f);\n    int _8860 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8860 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8874 = _8839 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8878 = _8846 + _8860;\n    int param_7 = _8878;\n    float4 _8880 = fa_light_texel(param_7);\n    bool _8884 = _8880.x < 0.0f;\n    int _8887;\n    if (_8884)\n    {\n        _8887 = min(int(_8880.y + 0.5f), 8);\n    }\n    else\n    {\n        _8887 = 1;\n    }\n    float _8903 = 0.3257350027561187744140625f * n.y;\n    float _8907 = 0.3257350027561187744140625f * n.z;\n    float _8911 = 0.3257350027561187744140625f * n.x;\n    float _8919 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8926 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8936 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8943 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8957 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8967 = 8 + int(_8827.w);\n    int _8979;\n    float _9136;\n    float _9149;\n    float _9163;\n    for (int i = 0; i < _8887; i++)\n    {\n        if (_8884)\n        {\n            int param_8 = (_8878 + 1) + (i / 4);\n            _8979 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8979 = _8860;\n        }\n        float4 brick = _8880;\n        if (_8884)\n        {\n            int param_9 = _8846 + _8979;\n            brick = fa_light_texel(param_9);\n        }\n        int _9012 = int(brick.x + 0.5f);\n        int _9015 = _9012 & 15;\n        float _9019 = float(1 << _9015);\n        bool _9022 = !_8884;\n        bool _9028;\n        if (_9022)\n        {\n            _9028 = (_9012 & 16) != 0;\n        }\n        else\n        {\n            _9028 = _9022;\n        }\n        bool _9032 = (_9012 & 32) != 0;\n        float3 spot = _8839;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8884)\n        {\n            float3 _9041 = spot;\n            float3 _9050 = clamp(_9041, brick.yzw, brick.yzw + (3.0f * _9019).xxx);\n            float _9057 = 1.0f - (length(_9041 - _9050) / _9019);\n            within = _9057;\n            spot = _9050;\n            if (!(_9057 > 0.0f))\n            {\n                continue;\n            }\n            float _9067 = 1.0f - within;\n            pull = within / max(_9067 * _9067, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8831 * _9019;\n            info.x = float(_9015);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9094 = (spot - brick.yzw) / _9019.xxx;\n        float3 _9097 = floor(_9094);\n        float3 _9099 = clamp(_9097, 0.0f.xxx, 2.0f.xxx);\n        float3 _9104 = clamp(_9094 - _9099, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _8967; k++)\n        {\n            float _9122 = float(k & 1);\n            float _9126 = float((k >> 1) & 1);\n            float _9130 = float((k >> 2) & 1);\n            if (_9122 > 0.5f)\n            {\n                _9136 = _9104.x;\n            }\n            else\n            {\n                _9136 = 1.0f - _9104.x;\n            }\n            if (_9126 > 0.5f)\n            {\n                _9149 = _9104.y;\n            }\n            else\n            {\n                _9149 = 1.0f - _9104.y;\n            }\n            if (_9130 > 0.5f)\n            {\n                _9163 = _9104.z;\n            }\n            else\n            {\n                _9163 = 1.0f - _9104.z;\n            }\n            float w = (_9136 * _9149) * _9163;\n            float3 _9177 = _9099 + float3(_9122, _9126, _9130);\n            int _9190 = int(((_9177.x + (4.0f * _9177.y)) + (16.0f * _9177.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8846 + _8979) + 1) + (_9190 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9210 = int(blocks[_9190 & 3]);\n            if (_9210 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9210 < 0))\n            {\n                continue;\n            }\n            float2 _9238 = float2(float(_9210 % 102) * 10.0f, 1024.0f + (float(_9210 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9032)\n            {\n                float2 param_11 = _9238 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9264 = ((_8874 - (brick.yzw + (_9177 * _9019))) * _8831) - moved;\n            float _9267 = length(_9264);\n            if (_9267 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9276 = _9264 / _9267.xxx;\n                float _9283 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9276, n)) * 0.5f);\n                w *= (_9283 * _9283);\n                if (!_9028)\n                {\n                    float3 param_12 = _9276;\n                    float2 param_13 = (_9238 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9304 = fa_gi_fetch(param_13);\n                    float _9311 = min(_9267 / _8827.y, 1.0f);\n                    float _9314 = _9304.x;\n                    if (_9311 > _9314)\n                    {\n                        float _9327 = max(_9304.y - (_9314 * _9314), 0.0f);\n                        float _9332 = _9311 - _9314;\n                        float _9341 = _9327 / max(_9327 + (_9332 * _9332), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9341 * _9341) * _9341);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9238 + float2(0.5f, 10.5f);\n            float4 _9362 = fa_gi_fetch(param_14);\n            float2 param_15 = _9238 + float2(1.5f, 10.5f);\n            float4 _9368 = fa_gi_fetch(param_15);\n            float2 param_16 = _9238 + float2(2.5f, 10.5f);\n            float4 _9374 = fa_gi_fetch(param_16);\n            float2 param_17 = _9238 + float2(3.5f, 10.5f);\n            float4 _9380 = fa_gi_fetch(param_17);\n            float2 param_18 = _9238 + float2(4.5f, 10.5f);\n            float4 _9386 = fa_gi_fetch(param_18);\n            float2 param_19 = _9238 + float2(5.5f, 10.5f);\n            float4 _9392 = fa_gi_fetch(param_19);\n            float2 param_20 = _9238 + float2(6.5f, 10.5f);\n            here += ((((((((((_9362.xyz * 0.2820948064327239990234375f) + (float3(_9362.w, _9368.xy) * _8903)) + (float3(_9368.zw, _9374.x) * _8907)) + (_9374.yzw * _8911)) + (_9380.xyz * _8919)) + (float3(_9380.w, _9386.xy) * _8926)) + (float3(_9386.zw, _9392.x) * _8936)) + (_9392.yzw * _8943)) + (fa_gi_fetch(param_20).xyz * _8957)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9484 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9484 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9484 / total));\n        weights += _9484;\n        if (_9022 || (_9484 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9097, 1.0f.xxx), 2.0f);\n        }\n        if (_8884 && (_9484 > strongest))\n        {\n            strongest = _9484;\n            spacing = _8831 * _9019;\n            info.x = float(_9015);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8827.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9558 = !moving;\n    bool _9565;\n    if (_9558)\n    {\n        _9565 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9565 = _9558;\n    }\n    if (_9565)\n    {\n        return;\n    }\n    float4 _9570 = slot;\n    float _9572 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9570;\n    spacing = _9572;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9581 = left * layer.w;\n    bool _9584 = !(left > 0.001000000047497451305389404296875f);\n    bool _9591;\n    if (!_9584)\n    {\n        _9591 = !(_9581 > 0.0f);\n    }\n    else\n    {\n        _9591 = _9584;\n    }\n    if (_9591)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9581);\n    left -= _9581;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9609 = int(_698_fa_gi_px.y + 0.5f);\n    int _9614 = int(_698_fa_gi_px.z + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9614) && (i < 8); i++)\n    {\n        int param = _9609;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9656 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _9656;\n        if (!(_9656.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9614 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _11276;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_698_fa_cl_info.x) + int(_698_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_698_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7050;\n    if (fa_lm.z > 0.5f)\n    {\n        _7050 = 0.0f;\n    }\n    else\n    {\n        _7050 = (1.0f - clamp(_698_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7063 = _7050 < 1.0f;\n    bool _7069;\n    if (_7063)\n    {\n        int param = li;\n        _7069 = fa_light_baked(param);\n    }\n    else\n    {\n        _7069 = _7063;\n    }\n    return _7069 ? _7050 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _876 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _889 = (c - (ru * hx)) - p;\n        float3 _895 = ru * (2.0f * hx);\n        float _901 = max(dot(_895, _895), 9.9999999392252902907785028219223e-09f);\n        float _905 = dot(_889, _895);\n        float t = clamp((-_905) / _901, 0.0f, 1.0f);\n        if (_876)\n        {\n            float _920 = dot(r, _895);\n            float _926 = _901 - (_920 * _920);\n            if (abs(_926) > (9.9999997473787516355514526367188e-06f * _901))\n            {\n                t = clamp(((dot(r, _889) * _920) - _905) / _926, 0.0f, 1.0f);\n            }\n        }\n        return (p + _889) + (_895 * t);\n    }\n    float3 q = p;\n    float _958 = dot(r, axis);\n    bool _966;\n    if (_876)\n    {\n        _966 = abs(_958) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _966 = _876;\n    }\n    if (_966)\n    {\n        float _976 = dot(c - p, axis) / _958;\n        if (_976 > 0.0f)\n        {\n            q = p + (r * _976);\n        }\n    }\n    float3 _989 = q - c;\n    float2 xy = float2(dot(_989, ru), dot(_989, uu));\n    if (shape > 0.5f)\n    {\n        float _1004 = length(xy);\n        if (_1004 > hx)\n        {\n            xy *= (hx / _1004);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _757_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _757_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _796 = dot(d, right);\n    float _800 = dot(d, up);\n    float _811;\n    if (((_796 * _796) + (_800 * _800)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _811 = atan2(_800, _796) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _811 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_811 - floor(_811)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _571 = abs(d);\n    float _573 = _571.x;\n    float _575 = _571.y;\n    bool _576 = _573 >= _575;\n    bool _584;\n    if (_576)\n    {\n        _584 = _573 >= _571.z;\n    }\n    else\n    {\n        _584 = _576;\n    }\n    int _585;\n    if (_584)\n    {\n        _585 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _599;\n        if (_575 >= _571.z)\n        {\n            _599 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _599 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _585 = _599;\n    }\n    return _585;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1042 = fa_light_base(param);\n    bool _1046 = _698_fa_ambient.w > 4.5f;\n    int param_1 = _1042;\n    float4 _1050 = fa_light_texel(param_1);\n    int param_2 = _1042 + 1;\n    float4 _1055 = fa_light_texel(param_2);\n    float _1058 = _1055.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1069 = _1046 && (_1058 > 2.5f);\n    fa_light_is_area = _1069;\n    bool _1071 = _1058 < 0.5f;\n    float3 l;\n    if (_1071)\n    {\n        l = normalize(_1050.xyz);\n        if (_1046)\n        {\n            int param_3 = _1042 + 6;\n            float4 _1085 = fa_light_texel(param_3);\n            if (_1085.z > 0.5f)\n            {\n                int param_4 = _1042 + 4;\n                float4 _1095 = fa_light_texel(param_4);\n                int param_5 = _1042 + 5;\n                float4 _1100 = fa_light_texel(param_5);\n                float2 param_6 = _1085.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1095.xyz) * _1095.w, (-dot(world_pos, _1100.xyz)) * _1100.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1130 = _1050.xyz;\n        float3 _1132 = _1130 - world_pos;\n        float3 to_light = _1132;\n        float _1135 = length(_1132);\n        float reach = _1135;\n        bool front = true;\n        if (_1069)\n        {\n            int param_8 = _1042 + 7;\n            reach = max(_1135 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1042 + 4;\n            float4 _1159 = fa_light_texel(param_9);\n            int param_10 = _1042 + 5;\n            float4 _1164 = fa_light_texel(param_10);\n            int param_11 = _1042 + 6;\n            float4 _1169 = fa_light_texel(param_11);\n            float _1170 = _1169.w;\n            int param_12 = _1042 + 2;\n            float3 _1177 = normalize(fa_light_texel(param_12).xyz);\n            bool _1179 = _1170 > 1.5f;\n            bool _1187;\n            if (!_1179)\n            {\n                _1187 = dot(_1177, to_light) < 0.0f;\n            }\n            else\n            {\n                _1187 = _1179;\n            }\n            front = _1187;\n            float3 r = 0.0f.xxx;\n            bool _1193 = _698_fa_stereo_px.x > 0.0f;\n            bool _1204;\n            if (_1193)\n            {\n                _1204 = gl_FragCoord.x >= _698_fa_stereo_px.x;\n            }\n            else\n            {\n                _1204 = _1193;\n            }\n            float4 _1205;\n            if (_1204)\n            {\n                _1205 = _698_fa_camera_pos_r;\n            }\n            else\n            {\n                _1205 = _698_fa_camera_pos;\n            }\n            float3 _1218 = _1205.xyz - world_pos;\n            bool _1222 = dot(n, n) > 0.5f;\n            bool _1230;\n            if (_1222)\n            {\n                _1230 = dot(_1218, _1218) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1230 = _1222;\n            }\n            if (_1230)\n            {\n                r = reflect(-normalize(_1218), normalize(n));\n            }\n            float3 param_13 = _1130;\n            float3 param_14 = _1177;\n            float3 param_15 = _1159.xyz;\n            float3 param_16 = _1164.xyz;\n            float param_17 = _1159.w;\n            float param_18 = _1164.w;\n            float param_19 = _1170;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1266 = length(to_light);\n        dist = _1266;\n        l = to_light / max(_1266, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1280 = reach / max(_1050.w, 0.001000000047497451305389404296875f);\n        float _1286 = clamp(1.0f - (_1280 * _1280), 0.0f, 1.0f);\n        float _1288;\n        if (front)\n        {\n            _1288 = _1286 * _1286;\n        }\n        else\n        {\n            _1288 = 0.0f;\n        }\n        atten = _1288;\n        bool _1299 = _1058 < 2.5f;\n        if ((_1058 > 1.5f) && _1299)\n        {\n            int param_22 = _1042 + 2;\n            float4 _1307 = fa_light_texel(param_22);\n            float _1317 = _1307.w;\n            int param_23 = _1042 + 3;\n            float4 _1322 = fa_light_texel(param_23);\n            float _1323 = _1322.x;\n            float cos_inner = _1323;\n            if (_1323 > 1.5f)\n            {\n                cos_inner = lerp(_1317, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1317, cos_inner, dot(-l, normalize(_1307.xyz)));\n        }\n        if (_1046 && (_1058 < 1.5f))\n        {\n            int param_24 = _1042 + 6;\n            float4 _1347 = fa_light_texel(param_24);\n            if (_1347.z > 0.5f)\n            {\n                float3 _1355 = -to_light;\n                int param_25 = _1042 + 4;\n                int param_26 = _1042 + 5;\n                float3 _1369 = fa_light_texel(param_25).xyz;\n                float3 _1373 = fa_light_texel(param_26).xyz;\n                float3 _1382 = float3(dot(_1355, _1369), dot(_1355, _1373), dot(_1355, cross(_1369, _1373)));\n                float3 param_27 = _1382;\n                int _1386 = fa_cube_face(param_27);\n                int param_28 = _1386;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1413 = float2(dot(_1382, cross(param_29, param_30)), dot(_1382, param_30)) / max(dot(_1382, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1417 = _1386 / 3;\n                float2 param_31 = _1347.xy + (float2(float(_1386 - (_1417 * 3)), float(_1417)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1413.x), 0.5f - (0.5f * _1413.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1042 + 7;\n            float4 _1447 = fa_light_texel(param_33);\n            if (_1447.z > 0.5f)\n            {\n                int param_34 = _1042 + 2;\n                int param_35 = _1042 + 4;\n                int param_36 = _1042 + 5;\n                float2 param_37 = _1447.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1046 && _1299)\n            {\n                int param_42 = _1042 + 6;\n                float4 _1494 = fa_light_texel(param_42);\n                int param_43 = _1042 + 7;\n                float4 _1499 = fa_light_texel(param_43);\n                bool _1502 = _1494.z > 0.5f;\n                bool _1509;\n                if (!_1502)\n                {\n                    _1509 = _1499.z > 0.5f;\n                }\n                else\n                {\n                    _1509 = _1502;\n                }\n                if (_1509)\n                {\n                    int param_44 = _1042 + 2;\n                    float4 _1516 = fa_light_texel(param_44);\n                    float3 _1520 = normalize(_1516.xyz);\n                    int param_45 = _1042 + 4;\n                    float4 _1525 = fa_light_texel(param_45);\n                    int param_46 = _1042 + 5;\n                    float4 _1530 = fa_light_texel(param_46);\n                    if (_1502)\n                    {\n                        float3 _1538 = -to_light;\n                        float _1545 = _1516.w;\n                        float _1561 = 0.5f / max(dot(_1538, _1520) * (sqrt(max(1.0f - (_1545 * _1545), 0.0f)) / max(_1545, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1494.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1538, _1525.xyz) * _1561), 0.5f - (dot(_1538, _1530.xyz) * _1561));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1499.z > 0.5f)\n                    {\n                        float2 param_49 = _1499.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1520;\n                        float3 param_52 = _1525.xyz;\n                        float3 param_53 = _1530.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10649 = _1055.xyz * atten;\n    if (_1046)\n    {\n        _10649 *= fa_light_tint;\n    }\n    int _1630;\n    if (_1071)\n    {\n        _1630 = 0;\n    }\n    else\n    {\n        _1630 = ((_1058 > 1.5f) && (_1058 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10660 = { l, _10649, atten, 1.0f, dist, _1630 };\n    return _10660;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7357 = n < 0;\n    bool _7364;\n    if (!_7357)\n    {\n        _7364 = n >= fa_light_count();\n    }\n    else\n    {\n        _7364 = _7357;\n    }\n    if (_7364)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7372 = fa_cl_light(param);\n    int param_1 = _7372;\n    float _7376 = fa_baked_keep(param_1);\n    if (_7376 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7372;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7392 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _10866 = { _7392.direction, _7392.color * _7376, _7392.attenuation * _7376, _7392.shadow, _7392._distance, _7392.type };\n    return _10866;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4991 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4994 = _4991.w > 0.5f;\n    bool _5004;\n    if (_4994)\n    {\n        _5004 = abs(d - _4991.x) <= tol;\n    }\n    else\n    {\n        _5004 = _4994;\n    }\n    if (_5004)\n    {\n        best = min(best, mod(floor(_4991.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3221 = int(face.y + 0.5f);\n    int _3232 = 32 >> _3221;\n    int _3235 = 32 >> ((want < _3221) ? _3221 : want);\n    int n = _3235;\n    float2 _3247 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3259 = int2(clamp(floor(_3247 * float(_3235)), 0.0f.xx, float(_3235 - 1).xx));\n    int2 page = _3259;\n    int _3277 = (((((_3232 * _3232) - (_3235 * _3235)) * 4) / 3) + (_3259.y * _3235)) + _3259.x;\n    int param = int(face.x + 0.5f) + (_3277 >> 2);\n    float4 _3287 = fa_light_texel(param);\n    int _3290 = _3277 & 3;\n    float _3294;\n    if (_3290 == 0)\n    {\n        _3294 = _3287.x;\n    }\n    else\n    {\n        float _3302;\n        if (_3290 == 1)\n        {\n            _3302 = _3287.y;\n        }\n        else\n        {\n            float _3310;\n            if (_3290 == 2)\n            {\n                _3310 = _3287.z;\n            }\n            else\n            {\n                _3310 = _3287.w;\n            }\n            _3302 = _3310;\n        }\n        _3294 = _3302;\n    }\n    if (_3294 < 0.5f)\n    {\n        return -1;\n    }\n    int _3329 = int(_3294 + 0.5f);\n    int _3333 = (_3329 >> 14) & 15;\n    int _3335 = 32 >> _3333;\n    n = _3335;\n    float _3338 = float(_3335);\n    page = int2(clamp(floor(_3247 * _3338), 0.0f.xx, float(_3335 - 1).xx));\n    int _3350 = (_3329 & 16383) - 1;\n    int _3355 = int(_2386_fa_vsm_az.w + 0.5f);\n    float _3366 = ((2.0f * face.z) * q.z) / (_3338 * 128.0f);\n    float _3371;\n    if (biases.y > 0.0f)\n    {\n        _3371 = biases.y;\n    }\n    else\n    {\n        _3371 = 1.5f * _3366;\n    }\n    float3 _3385 = q + (dq * _3371);\n    float _3393 = _3385.z;\n    int _3413 = _3350 / _3355;\n    float2 _3423 = float2(float(_3350 - (_3413 * _3355)), float(_3413)) * 136.0f;\n    uv = ((_3423 + 4.0f.xx) + clamp(((((_3385.xy / ((2.0f * face.z) * max(_3393, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2386_fa_vsm_atlas.xy;\n    rect = float4((_3423 + 0.5f.xx) / _2386_fa_vsm_atlas.xy, (_3423 + 135.5f.xx) / _2386_fa_vsm_atlas.xy);\n    float _3453;\n    if (biases.x > 0.0f)\n    {\n        _3453 = biases.x;\n    }\n    else\n    {\n        _3453 = 1.5f * _3366;\n    }\n    z = float4(_3393 - (_3453 * (1.0f + (0.5f * biases.z))), _3366, (_3366 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return _3333;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2433 = fa_shadow_depth(param, param_1);\n    float _2437;\n    if (conv.x < 0.5f)\n    {\n        _2437 = _2433;\n    }\n    else\n    {\n        _2437 = (conv.y * conv.z) / (conv.z - (_2433 * (conv.z - conv.y)));\n    }\n    return _2437;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2335;\n    if (gl_FragCoord.x >= _698_fa_stereo_px.x)\n    {\n        _2335 = _698_fa_stereo_px.x;\n    }\n    else\n    {\n        _2335 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2335, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2483 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2489 = float2(cos(_2483), sin(_2483));\n    float2 dir = _2489;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2498;\n        if (k < 0.0f)\n        {\n            _2498 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2498 = k;\n        }\n        float _2521 = clamp((_2498 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2539 = sqrt((float(i) + 0.5f) * 0.0625f) * _2521;\n            float2 param_3 = uv + (dir * (_2386_fa_shadow_bias.zw * _2539));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2553 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2553 < (zr - (_2539 * plane)))\n            {\n                sum += _2553;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2581 = sum / cnt;\n        float _2591;\n        if (k < 0.0f)\n        {\n            _2591 = (-k) / max(_2581, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2591 = k;\n        }\n        fa_shadow_want = ((max(zr - _2581, 0.0f) * unit) * _2591) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2489;\n    }\n    float lit = 0.0f;\n    int _2625 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2625; i_1++)\n    {\n        float _2644 = sqrt((float(i_1) + 0.5f) / float(_2625)) * radius;\n        float2 param_7 = uv + (dir * (_2386_fa_shadow_bias.zw * _2644));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2644 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2625);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3487 = _698_fa_pbr.z < 0.5f;\n    bool _3494;\n    if (!_3487)\n    {\n        _3494 = _2386_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3494 = _3487;\n    }\n    if (_3494)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3507 = fa_light_texel(param);\n    float _3508 = _3507.x;\n    if (_3508 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3517 = int(_3508 + 0.5f);\n    int param_1 = _3517;\n    float4 _3521 = fa_light_texel(param_1);\n    int param_2 = _3517 + 1;\n    float4 _3526 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3529 = _3521.y;\n    if (_3529 > 0.0f)\n    {\n        float _3546 = 1.0f - smoothstep(0.75f * _3529, _3529, length(world - _2386_fa_shadow_eye.xyz));\n        fade = _3546;\n        if (_3546 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3554 = _3521.x;\n    bool _3555 = _3554 > 2.5f;\n    int face = 0;\n    bool _3559 = _3554 > 3.5f;\n    bool _3571;\n    if (!_3559)\n    {\n        bool _3564 = !_3555;\n        bool _3570;\n        if (_3564)\n        {\n            _3570 = _3554 > 1.5f;\n        }\n        else\n        {\n            _3570 = _3564;\n        }\n        _3571 = _3570;\n    }\n    else\n    {\n        _3571 = _3559;\n    }\n    if (_3571)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3585 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3591 = sqrt(1.0f - (_3585 * _3585));\n    int _3596 = int(_3521.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3555)\n    {\n        int param_4 = _3517 + 2;\n        float4 _3615 = fa_light_texel(param_4);\n        int param_5 = (_3517 + 3) + face;\n        float4 _3622 = fa_light_texel(param_5);\n        if (_3622.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3633 = world - lpos;\n        float3 axis;\n        if (_3559)\n        {\n            int param_6 = face;\n            float3 param_7 = _3633;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3591;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3517 + 4;\n            float3 _3663 = fa_light_texel(param_12).xyz;\n            int param_13 = _3517 + 5;\n            float3 _3669 = fa_light_texel(param_13).xyz;\n            int param_14 = _3517 + 6;\n            float3 _3675 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3633, _3663), dot(_3633, _3669), dot(_3633, _3675));\n            float3 _3695 = float3(dot(n, _3663), dot(n, _3669), dot(n, _3675));\n            axis = _3695;\n            dq = _3695 * _3591;\n        }\n        planes = _3615.xy;\n        bool _3705 = q.z < _3615.x;\n        bool _3714;\n        if (!_3705)\n        {\n            _3714 = q.z > planes.y;\n        }\n        else\n        {\n            _3714 = _3705;\n        }\n        bool _3727;\n        if (!_3714)\n        {\n            _3727 = abs(q.x) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3727 = _3714;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.y) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        if (_3740)\n        {\n            return 1.0f;\n        }\n        float _3747 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3526.xy, min(sqrt(1.0f - (_3747 * _3747)) / max(abs(dot(n, _3633)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3622.xy, _3615.w, 0.0f);\n        int _3820 = clamp(int(floor(log2(max(max((_2386_fa_vsm_sel.x * dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz)) + _2386_fa_vsm_sel.y, 0.0f) / max(_3615.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3526.z)), int(_3622.z + 0.5f), 5);\n        own = _3820;\n        bool _3825 = (_3596 == 2) && (_3820 < 5);\n        wide = _3825;\n        tries = _3825 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3834 = (_3517 + 2) + (face * 6);\n        int param_15 = _3834;\n        int param_16 = _3834 + 1;\n        int param_17 = _3834 + 3;\n        float4 _3848 = fa_light_texel(param_17);\n        int param_18 = _3834 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3834 + 5;\n        float4 _3857 = fa_light_texel(param_19);\n        float _3869 = _3857.x * max(dot(_3848, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3886 = clamp(dot(n, _3848.xyz), -1.0f, 1.0f);\n        float _3905 = min(sqrt(1.0f - (_3886 * _3886)) / max(abs(dot(n, world - lpos)) / max(dot(_3848, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3908 = _3526.y;\n        float _3910;\n        if (_3908 > 0.0f)\n        {\n            _3910 = _3908;\n        }\n        else\n        {\n            _3910 = 1.5f * _3869;\n        }\n        float4 _3930 = float4(world + (n * (_3910 * _3591)), 1.0f);\n        float _3934 = dot(_3848, _3930);\n        if (_3934 < _3857.y)\n        {\n            return 1.0f;\n        }\n        float2 _3951 = float2(dot(fa_light_texel(param_15), _3930), dot(fa_light_texel(param_16), _3930)) / _3934.xx;\n        uv = _3951;\n        bool _3956 = _3951.x < rect.x;\n        bool _3965;\n        if (!_3956)\n        {\n            _3965 = uv.x > rect.z;\n        }\n        else\n        {\n            _3965 = _3956;\n        }\n        bool _3974;\n        if (!_3965)\n        {\n            _3974 = uv.y < rect.y;\n        }\n        else\n        {\n            _3974 = _3965;\n        }\n        bool _3983;\n        if (!_3974)\n        {\n            _3983 = uv.y > rect.w;\n        }\n        else\n        {\n            _3983 = _3974;\n        }\n        if (_3983)\n        {\n            return 1.0f;\n        }\n        float _3989 = _3526.x;\n        float _3991;\n        if (_3989 > 0.0f)\n        {\n            _3991 = _3989;\n        }\n        else\n        {\n            _3991 = 1.5f * _3869;\n        }\n        z = float4(_3934 - (_3991 * (1.0f + (0.5f * _3905))), _3869, (_3869 * min(_3905, 3.0f)) * 0.5f, 0.0f);\n        planes = _3857.yz;\n    }\n    float s = -1.0f;\n    int _4031;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4063;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3555)\n        {\n            if (wide)\n            {\n                _4031 = min((own + 2), 5);\n            }\n            else\n            {\n                _4031 = own;\n            }\n            int param_20 = _4031;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4052 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4052;\n            if (_4052 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4063 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4063 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3596;\n        float param_37 = _3521.w;\n        float param_38 = _4063;\n        float _4106 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4106 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4106;\n        if (_3555)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4126;\n    if (s < 0.0f)\n    {\n        _4126 = 1.0f;\n    }\n    else\n    {\n        _4126 = lerp(1.0f, s, fade);\n    }\n    return _4126;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5024 = _698_fa_ct_b.w > 0.5f;\n    bool _5030;\n    if (_5024)\n    {\n        _5030 = _698_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5030 = _5024;\n    }\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = _2386_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    if (_5036)\n    {\n        int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5048 = fa_light_texel(param);\n        float _5049 = _5048.z;\n        if (_5049 > 0.5f)\n        {\n            traced = true;\n            float _5062 = dot(_698_fa_ct_fwd.xyz, world) + _698_fa_ct_fwd.w;\n            float _5068 = ((0.00200000009499490261077880859375f * _5062) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5074 = float4(world, 1.0f);\n            float _5079 = dot(_698_fa_ct_vpw, _5074);\n            if (_5079 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5096 = float2(dot(_698_fa_ct_vpx, _5074), dot(_698_fa_ct_vpy, _5074)) / _5079.xx;\n                float _5101 = (_5096.x * 0.5f) + 0.5f;\n                float _5105;\n                if (_698_fa_ct_a.y > 0.5f)\n                {\n                    _5105 = (_5096.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5105 = 0.5f - (_5096.y * 0.5f);\n                }\n                bool _5121 = _5101 >= 0.0f;\n                bool _5127;\n                if (_5121)\n                {\n                    _5127 = _5101 < 1.0f;\n                }\n                else\n                {\n                    _5127 = _5121;\n                }\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5105 >= 0.0f;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5105 < 1.0f;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                if (_5139)\n                {\n                    int2 _5146 = int2(_698_fa_ct_a.zw);\n                    int2 _5157 = clamp(int2(float2(_5101, _5105) * _698_fa_ct_a.zw), int2(0, 0), _5146 - int2(1, 1));\n                    float _5161;\n                    if (_5049 < 1.5f)\n                    {\n                        _5161 = 1.0f;\n                    }\n                    else\n                    {\n                        _5161 = (_5049 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5176 = fa_screen_tex.Load(int3(_5157, 0));\n                    bool _5179 = _5176.w > 0.5f;\n                    bool _5189;\n                    if (_5179)\n                    {\n                        _5189 = abs(_5062 - _5176.x) <= _5068;\n                    }\n                    else\n                    {\n                        _5189 = _5179;\n                    }\n                    if (_5189)\n                    {\n                        best = mod(floor(_5176.z / _5161), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5157 + int2(-1, -1);\n                        int2 param_2 = _5146;\n                        float param_3 = _5062;\n                        float param_4 = _5068;\n                        float param_5 = _5161;\n                        float param_6 = best;\n                        float _5214 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5214;\n                        int2 param_7 = _5157 + int2(0, -1);\n                        int2 param_8 = _5146;\n                        float param_9 = _5062;\n                        float param_10 = _5068;\n                        float param_11 = _5161;\n                        float param_12 = _5214;\n                        float _5229 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5229;\n                        int2 param_13 = _5157 + int2(1, -1);\n                        int2 param_14 = _5146;\n                        float param_15 = _5062;\n                        float param_16 = _5068;\n                        float param_17 = _5161;\n                        float param_18 = _5229;\n                        float _5244 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5244;\n                        int2 param_19 = _5157 + int2(-1, 0);\n                        int2 param_20 = _5146;\n                        float param_21 = _5062;\n                        float param_22 = _5068;\n                        float param_23 = _5161;\n                        float param_24 = _5244;\n                        float _5259 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5259;\n                        int2 param_25 = _5157 + int2(1, 0);\n                        int2 param_26 = _5146;\n                        float param_27 = _5062;\n                        float param_28 = _5068;\n                        float param_29 = _5161;\n                        float param_30 = _5259;\n                        float _5274 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5274;\n                        int2 param_31 = _5157 + int2(-1, 1);\n                        int2 param_32 = _5146;\n                        float param_33 = _5062;\n                        float param_34 = _5068;\n                        float param_35 = _5161;\n                        float param_36 = _5274;\n                        float _5289 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5289;\n                        int2 param_37 = _5157 + int2(0, 1);\n                        int2 param_38 = _5146;\n                        float param_39 = _5062;\n                        float param_40 = _5068;\n                        float param_41 = _5161;\n                        float param_42 = _5289;\n                        float _5304 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5304;\n                        int2 param_43 = _5157 + int2(1, 1);\n                        int2 param_44 = _5146;\n                        float param_45 = _5062;\n                        float param_46 = _5068;\n                        float param_47 = _5161;\n                        float param_48 = _5304;\n                        float _5319 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5319;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5322 = !traced;\n    bool _5329;\n    if (!_5322)\n    {\n        _5329 = _698_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5329 = _5322;\n    }\n    if (_5329)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5342 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5342;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2374;\n    if (i == 0)\n    {\n        _2374 = _2386_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2392;\n        if (i == 1)\n        {\n            _2392 = _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2400;\n            if (i == 2)\n            {\n                _2400 = _2386_fa_shadow_split.z;\n            }\n            else\n            {\n                _2400 = _2386_fa_shadow_split.w;\n            }\n            _2392 = _2400;\n        }\n        _2374 = _2392;\n    }\n    return _2374;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2690 = max(_2386_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2695 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2701 = sqrt(1.0f - (_2695 * _2695));\n    float _2709 = min(_2701 / max(_2695, 0.20000000298023223876953125f), 4.0f);\n    float _2714;\n    if (_2386_fa_shadow_bias.y > 0.0f)\n    {\n        _2714 = _2386_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2714 = 1.5f * _2386_fa_shadow_info[ci].x;\n    }\n    float4 _2739 = mul(float4(world + (n * (_2714 * _2701)), 1.0f), _2386_fa_shadow_mat[ci]);\n    rect = _2386_fa_shadow_rect[ci];\n    uv = _2739.xy;\n    z = 0.0f.xxxx;\n    float _2747 = _2739.x;\n    bool _2750 = _2747 < rect.x;\n    bool _2759;\n    if (!_2750)\n    {\n        _2759 = _2747 > rect.z;\n    }\n    else\n    {\n        _2759 = _2750;\n    }\n    bool _2768;\n    if (!_2759)\n    {\n        _2768 = _2739.y < rect.y;\n    }\n    else\n    {\n        _2768 = _2759;\n    }\n    bool _2777;\n    if (!_2768)\n    {\n        _2777 = _2739.y > rect.w;\n    }\n    else\n    {\n        _2777 = _2768;\n    }\n    bool _2784;\n    if (!_2777)\n    {\n        _2784 = _2739.z > 1.0f;\n    }\n    else\n    {\n        _2784 = _2777;\n    }\n    if (_2784)\n    {\n        return false;\n    }\n    float _2793;\n    if (_2386_fa_shadow_bias.x > 0.0f)\n    {\n        _2793 = _2386_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2793 = 1.5f * _2386_fa_shadow_info[ci].x;\n    }\n    z = float4(_2739.z - ((_2793 * (1.0f + (0.5f * _2709))) / _2690), _2386_fa_shadow_info[ci].x, _2690, ((_2386_fa_shadow_info[ci].x * min(_2709, 3.0f)) * 0.5f) / _2690);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2386_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2843 = fa_vsm_texel(param);\n    int _2846 = entry & 3;\n    float _2849;\n    if (_2846 == 0)\n    {\n        _2849 = _2843.x;\n    }\n    else\n    {\n        float _2857;\n        if (_2846 == 1)\n        {\n            _2857 = _2843.y;\n        }\n        else\n        {\n            float _2865;\n            if (_2846 == 2)\n            {\n                _2865 = _2843.z;\n            }\n            else\n            {\n                _2865 = _2843.w;\n            }\n            _2857 = _2865;\n        }\n        _2849 = _2857;\n    }\n    return _2849;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2892 = 0.125f * exp2(float(level));\n    float _2898 = exp2(float(got - level));\n    float _2921 = _2892 * _2898;\n    return float4(_2386_fa_vsm_win[got].xy + (floor((page + floor(((_2386_fa_vsm_win[level].xy - _2386_fa_vsm_win[got].xy) / _2892.xx) + 0.5f.xx)) / _2898.xx) * _2921), _2921, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2940 = 0.125f * exp2(float(level));\n    float2 _2949 = floor((at - _2386_fa_vsm_win[level].xy) / _2940.xx);\n    float _2951 = _2949.x;\n    bool _2952 = _2951 < 0.0f;\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2949.y < 0.0f;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2951 >= 64.0f;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2949.y >= 64.0f;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2989 = (int2(_2386_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2949)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2989.y * 64) + _2989.x;\n    float _3001 = fa_vsm_entry(param, param_1);\n    if (_3001 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3013 = (int(_3001 + 0.5f) >> 14) & 15;\n    if (_3013 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3013;\n        float2 param_4 = _2949;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3001);\n    }\n    return float4(_2386_fa_vsm_win[level].xy + (_2949 * _2940), _2940, _3001);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3050 = int(found.w + 0.5f);\n    int _3058 = (_3050 & 16383) - 1;\n    int _3064 = int(_2386_fa_vsm_az.w + 0.5f);\n    float _3068 = found.z * 0.0078125f;\n    float _3073;\n    if (_2386_fa_shadow_bias.y > 0.0f)\n    {\n        _3073 = _2386_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3073 = found.z * 0.01171875f;\n    }\n    float _3086 = _3073 * b.z;\n    int _3112 = _3058 / _3064;\n    float2 _3123 = float2(float(_3058 - (_3112 * _3064)), float(_3112)) * 136.0f;\n    uv = ((_3123 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3086)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2386_fa_vsm_atlas.xy;\n    rect = float4((_3123 + 0.5f.xx) / _2386_fa_vsm_atlas.xy, (_3123 + 135.5f.xx) / _2386_fa_vsm_atlas.xy);\n    float _3157 = max(_2386_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3162;\n    if (_2386_fa_shadow_bias.x > 0.0f)\n    {\n        _3162 = _2386_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3162 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3086)) - _2386_fa_vsm_ax.w) * _2386_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3162 * (1.0f + (0.5f * b.w))) / _3157), _3068, _3157, ((_3068 * min(b.w, 3.0f)) * 0.5f) / _3157);\n    fa_vsm_fresh = float(_3050 >> 18);\n    return (_3050 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_698_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4146 = int(_2386_fa_shadow_cfg.x + 0.5f);\n    if (_4146 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4155 = _2386_fa_shadow_lcfg.y > 0.5f;\n    float _4165 = dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz);\n    float _4168;\n    if (_4155)\n    {\n        _4168 = _2386_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4146 - 1;\n        _4168 = fa_shadow_split_at(param);\n    }\n    if (_4165 > _4168)\n    {\n        return 1.0f;\n    }\n    int _4190 = int(_2386_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4155)\n    {\n        int _4207 = int(_2386_fa_vsm_sel.w + 0.5f);\n        float _4222 = log2(max(((_2386_fa_vsm_sel.x * _4165) + _2386_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2386_fa_vsm_sel.z;\n        int _4227 = clamp(int(floor(_4222)), 0, _4207);\n        own = _4227;\n        if (((_2386_fa_shadow_cfg.y > 0.0f) && (_4222 > 0.0f)) && (_4227 < _4207))\n        {\n            t = clamp((frac(_4222) - (1.0f - _2386_fa_shadow_cfg.y)) / _2386_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4252 = (_4190 == 2) && (own < _4207);\n        wide = _4252;\n        int _4254;\n        if (_4252)\n        {\n            _4254 = min((own + 2), _4207);\n        }\n        else\n        {\n            _4254 = own;\n        }\n        m = _4254;\n        end = _4207 + 1;\n        tries = _4207 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4270 = _4146 > 1;\n        bool _4277;\n        if (_4270)\n        {\n            _4277 = _4165 > _2386_fa_shadow_split.x;\n        }\n        else\n        {\n            _4277 = _4270;\n        }\n        if (_4277)\n        {\n            m = 1;\n        }\n        bool _4281 = _4146 > 2;\n        bool _4288;\n        if (_4281)\n        {\n            _4288 = _4165 > _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            _4288 = _4281;\n        }\n        if (_4288)\n        {\n            m = 2;\n        }\n        bool _4292 = _4146 > 3;\n        bool _4299;\n        if (_4292)\n        {\n            _4299 = _4165 > _2386_fa_shadow_split.z;\n        }\n        else\n        {\n            _4299 = _4292;\n        }\n        if (_4299)\n        {\n            m = 3;\n        }\n        int _4303 = min(_4146, 4);\n        end = _4303;\n        tries = _4303;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4155)\n    {\n        pa = float4(dot(world, _2386_fa_vsm_ax.xyz), dot(world, _2386_fa_vsm_ay.xyz), dot(n, _2386_fa_vsm_ax.xyz), dot(n, _2386_fa_vsm_ay.xyz));\n        float _4339 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4345 = sqrt(1.0f - (_4339 * _4339));\n        pb = float4(dot(world, _2386_fa_vsm_az.xyz), dot(n, _2386_fa_vsm_az.xyz), _4345, min(_4345 / max(_4339, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4438;\n    int _4509;\n    float _4537;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4155)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4392 = fa_vsm_page_at(param_1, param_2);\n            float _4394 = _4392.w;\n            bool _4395 = _4394 >= 0.0f;\n            has = _4395;\n            none = (_4394 > (-1.5f)) && (!_4395);\n            if (_4395)\n            {\n                float4 param_3 = _4392;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4415 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4415;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4431 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4431;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4438 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4438 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4190;\n            float param_25 = _2386_fa_shadow_cfg.w;\n            float param_26 = _4438;\n            float _4480 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4480;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4509 = end;\n            }\n            else\n            {\n                _4509 = m + 1;\n            }\n            m = _4509;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4155)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2386_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4537 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4537 = _2386_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4556 = _2386_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4537, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4165 - (fa_shadow_split_at(param_29) - _4556)) / _4556, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4155)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4155)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4605 = max(_2386_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2386_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4165 - (_2386_fa_shadow_split.x - _4605)) / _4605, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4626;\n        if ((found + 1) < _4146)\n        {\n            _4626 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4626 = 1.0f;\n        }\n        s = lerp(s, _4626, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4798 = _698_fa_ct_b.y > 0.5f;\n    bool _4804;\n    if (_4798)\n    {\n        _4804 = _698_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4804 = _4798;\n    }\n    if (_4804)\n    {\n        float _4818 = dot(_698_fa_ct_fwd.xyz, fa_world_pos) + _698_fa_ct_fwd.w;\n        float4 _4826 = float4(fa_world_pos, 1.0f);\n        float _4832 = dot(_698_fa_ct_vpw, _4826);\n        if (_4832 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4851 = float2(dot(_698_fa_ct_vpx, _4826), dot(_698_fa_ct_vpy, _4826)) / _4832.xx;\n            float _4856 = (_4851.x * 0.5f) + 0.5f;\n            float _4860;\n            if (_698_fa_ct_a.y > 0.5f)\n            {\n                _4860 = (_4851.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4860 = 0.5f - (_4851.y * 0.5f);\n            }\n            bool _4876 = _4856 >= 0.0f;\n            bool _4882;\n            if (_4876)\n            {\n                _4882 = _4856 < 1.0f;\n            }\n            else\n            {\n                _4882 = _4876;\n            }\n            bool _4888;\n            if (_4882)\n            {\n                _4888 = _4860 >= 0.0f;\n            }\n            else\n            {\n                _4888 = _4882;\n            }\n            bool _4894;\n            if (_4888)\n            {\n                _4894 = _4860 < 1.0f;\n            }\n            else\n            {\n                _4894 = _4888;\n            }\n            if (_4894)\n            {\n                float4 _4919 = fa_screen_tex.Load(int3(clamp(int2(float2(_4856, _4860) * _698_fa_ct_a.zw), int2(0, 0), int2(_698_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4922 = _4919.w > 0.5f;\n                bool _4938;\n                if (_4922)\n                {\n                    _4938 = abs(_4818 - _4919.x) <= (((0.00200000009499490261077880859375f * _4818) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4938 = _4922;\n                }\n                if (_4938)\n                {\n                    rt_hit = true;\n                    rt_vis = _4919.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4945 = !rt_hit;\n    bool _4952;\n    if (!_4945)\n    {\n        _4952 = _698_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4952 = _4945;\n    }\n    if (_4952)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4961 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4961;\n    }\n    if (rt_hit)\n    {\n        float _4968;\n        if (_698_fa_ct_b.z > 0.5f)\n        {\n            _4968 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4968 = rt_vis;\n        }\n        return _4968;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6777 = _698_fa_ct_a.x < 0.5f;\n    bool _6784;\n    if (!_6777)\n    {\n        _6784 = _2386_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6784 = _6777;\n    }\n    if (_6784)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6797 = fa_light_texel(param);\n    float _6798 = _6797.y;\n    float len = _6798;\n    if (_6798 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6808 = _698_fa_stereo_px.x > 0.0f;\n    bool _6816;\n    if (_6808)\n    {\n        _6816 = gl_FragCoord.x >= _698_fa_stereo_px.x;\n    }\n    else\n    {\n        _6816 = _6808;\n    }\n    float4 _6817;\n    if (_6816)\n    {\n        _6817 = _698_fa_camera_pos_r;\n    }\n    else\n    {\n        _6817 = _698_fa_camera_pos;\n    }\n    float _6828 = length(world - _6817.xyz);\n    float _6837 = 1.0f - smoothstep(0.5f * _698_fa_ct_b.x, _698_fa_ct_b.x, _6828);\n    if (_6837 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6843 = len;\n    float _6846 = min(_6843, 0.89999997615814208984375f * dist);\n    len = _6846;\n    float _6851 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6828);\n    float _6856 = _6851 + (0.5f * _6846);\n    float3 _6862 = world + (gn * _6851);\n    float _6864 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6925;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6879 = (float(k) + _6864) * 0.083333335816860198974609375f;\n        float3 _6887 = _6862 + (l * (_6879 * len));\n        float4 _6893 = float4(_6887, 1.0f);\n        float _6898 = dot(_698_fa_ct_vpw, _6893);\n        if (_6898 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6916 = float2(dot(_698_fa_ct_vpx, _6893), dot(_698_fa_ct_vpy, _6893)) / _6898.xx;\n        float _6920 = _6916.x * 0.5f;\n        float _6921 = _6920 + 0.5f;\n        if (_698_fa_ct_a.y > 0.5f)\n        {\n            _6925 = (_6916.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6925 = 0.5f - (_6916.y * 0.5f);\n        }\n        bool _6941 = _6921 < 0.0f;\n        bool _6948;\n        if (!_6941)\n        {\n            _6948 = _6921 >= 1.0f;\n        }\n        else\n        {\n            _6948 = _6941;\n        }\n        bool _6955;\n        if (!_6948)\n        {\n            _6955 = _6925 < 0.0f;\n        }\n        else\n        {\n            _6955 = _6948;\n        }\n        bool _6962;\n        if (!_6955)\n        {\n            _6962 = _6925 >= 1.0f;\n        }\n        else\n        {\n            _6962 = _6955;\n        }\n        if (_6962)\n        {\n            break;\n        }\n        float4 _6986 = fa_screen_tex.Load(int3(clamp(int2(float2(_6921, _6925) * _698_fa_ct_a.zw), int2(0, 0), int2(_698_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6986.w < 0.5f)\n        {\n            continue;\n        }\n        float _7004 = (dot(_698_fa_ct_fwd.xyz, _6887) + _698_fa_ct_fwd.w) - _6986.x;\n        if ((_7004 > _6851) && (_7004 < _6856))\n        {\n            occ = max(occ, (1.0f - (_6879 * _6879)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6921, 0.5f - _6920), min(_6925, 1.0f - _6925))));\n        }\n    }\n    return 1.0f - (occ * _6837);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7136 = fa_baked_keep(param);\n    if (_7136 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10828 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10828;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7162 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10830 = _7162.color;\n    float _10831 = _7162.attenuation;\n    float _10832 = _7162.shadow;\n    bool _7166 = shadow_always || fa_light_is_area;\n    bool _7173;\n    if (!_7166)\n    {\n        _7173 = _2386_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7173 = _7166;\n    }\n    bool _7182;\n    if (!_7173)\n    {\n        _7182 = dot(seen, _7162.direction) > 0.0f;\n    }\n    else\n    {\n        _7182 = _7173;\n    }\n    bool _7191;\n    if (!_7182)\n    {\n        _7191 = dot(coat, _7162.direction) > 0.0f;\n    }\n    else\n    {\n        _7191 = _7182;\n    }\n    bool _7198;\n    if (_7191)\n    {\n        _7198 = _7162.type == 0;\n    }\n    else\n    {\n        _7198 = _7191;\n    }\n    if (_7198 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7162.direction;\n        float _7209 = fa_shadow_factor(param_5, param_6);\n        _10832 = _7209;\n        _10830 *= _7209;\n    }\n    else\n    {\n        bool _7224;\n        if (_7191)\n        {\n            _7224 = _7162.type != 0;\n        }\n        else\n        {\n            _7224 = _7191;\n        }\n        bool _7230;\n        if (_7224)\n        {\n            _7230 = _10831 > 0.0f;\n        }\n        else\n        {\n            _7230 = _7224;\n        }\n        if (_7230)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7162.direction;\n            float _7249 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10832 = _7249;\n            _10830 *= _7249;\n        }\n    }\n    bool _7263;\n    if (_7191)\n    {\n        _7263 = _698_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7263 = _7191;\n    }\n    bool _7269;\n    if (_7263)\n    {\n        _7269 = _10831 > 0.0f;\n    }\n    else\n    {\n        _7269 = _7263;\n    }\n    if (_7269)\n    {\n        float _7276;\n        if (_7162.type == 0)\n        {\n            _7276 = 1000000000.0f;\n        }\n        else\n        {\n            _7276 = _7162._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7162.direction;\n        float param_18 = _7276;\n        float _7294 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10832 *= _7294;\n        _10830 *= _7294;\n    }\n    float _7307 = _10831;\n    float _7308 = _7307 * _7136;\n    _10831 = _7308;\n    float3 _7312 = _10830;\n    float3 _7313 = _7312 * _7136;\n    _10830 = _7313;\n    LightSample _10847 = { _7162.direction, _7313, _7308, _10832, _7162._distance, _7162.type };\n    return _10847;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7324 = n < 0;\n    bool _7331;\n    if (!_7324)\n    {\n        _7331 = n >= fa_light_count();\n    }\n    else\n    {\n        _7331 = _7324;\n    }\n    if (_7331)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7353 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7353;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6014 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6022 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6025 = int(_6014);\n    int _6028 = int(_6022);\n    float _6038 = _6022 - float(_6028);\n    int _6093 = (_6025 * 9) + _6028;\n    int _6113 = ((_6025 + 1) * 9) + _6028;\n    return lerp(lerp(_6089[_6093], _6089[_6093 + 1], _6038), lerp(_6089[_6113], _6089[_6113 + 1], _6038), _6014 - float(_6025));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10661 = false;\n    float _10662 = 1.0f;\n    float _10663 = 1.0f;\n    float _10664 = 1.0f;\n    float _10665 = 0.0f;\n    float _10666 = 0.0f;\n    float _10667 = 0.0f;\n    float _10668 = 0.0f;\n    float _10670 = 1.0f;\n    bool _10671 = false;\n    float3 _10672 = 0.0f.xxx;\n    float _10673 = 1.0f;\n    float _10674 = 1.0f;\n    float _10675 = 1.0f;\n    float _10676 = 0.0f;\n    float _10677 = 0.0f;\n    float3 _10678 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10679 = float3(0.0f, 0.0f, 1.0f);\n    float _10680 = 1.0f;\n    float _10681 = 1.0f;\n    bool _10682 = false;\n    float _10683 = 0.0f;\n    float3 _10684 = float3(1.0f, 0.0f, 0.0f);\n    float _10685 = 0.0f;\n    float _10686 = 0.0f;\n    float3 _10687 = 1.0f.xxx;\n    float _10688 = 0.0f;\n    float _6172 = clamp(s.specular, 0.0f, 1.0f);\n    float _6176 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6181 = (_6172 != 1.0f) || (_6176 != 1.5f);\n    bool _6189;\n    if (!_6181)\n    {\n        _6189 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6189 = _6181;\n    }\n    if (_6189)\n    {\n        float _6197 = (_6176 - 1.0f) / (_6176 + 1.0f);\n        f0 = lerp(min((_6197 * _6197).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6172, s.albedo, metallic.xxx);\n        _10662 = lerp(_6172, 1.0f, metallic);\n        _10661 = true;\n    }\n    float _6224 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6224 > 0.0f)\n    {\n        float _6232 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10665 = _6224;\n        _10666 = _6232;\n        float _6239 = _6232 * _6232;\n        _10667 = _6239;\n        _10668 = _6239 * _6239;\n        float _6251 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10670 = _6251;\n        _10663 = 1.0f - (_6224 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6251, 0.0f, 1.0f), 5.0f))));\n        _10661 = true;\n    }\n    float3 _6270 = max(s.sheen_color, 0.0f.xxx);\n    float _6279 = max(_6270.x, max(_6270.y, _6270.z));\n    if (_6279 > 0.0f)\n    {\n        float _6287 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10671 = true;\n        _10672 = _6270;\n        _10673 = _6287;\n        _10674 = _6287 * _6287;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6287;\n        float _6304 = fa_sheen_albedo(param, param_1);\n        _10676 = _6304;\n        _10675 = 1.0f - min(_6279 * _6304, 1.0f);\n        _10661 = true;\n    }\n    _10664 = _10663 * _10675;\n    float _6323 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6323 != 0.0f)\n    {\n        float3 _6338 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6338;\n        if (dot(_6338, _6338) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6350 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6350.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6350.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6350.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6354 = t;\n        float3 _6355 = normalize(_6354);\n        t = _6355;\n        float3 _6380 = normalize((_6355 * cos(s.anisotropy_rotation)) + ((cross(n, _6355) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10678 = _6380;\n        _10679 = cross(n, _6380);\n        float _6390 = roughness * roughness;\n        float _6396 = lerp(_6390, 1.0f, _6323 * _6323);\n        bool _6398 = _6323 > 0.0f;\n        _10680 = _6398 ? _6396 : _6390;\n        _10681 = _6398 ? _6390 : _6396;\n        _10677 = _6323;\n        _10661 = true;\n    }\n    float _6415 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6415 > 0.0f)\n    {\n        float3 _6430 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6430;\n        if (dot(_6430, _6430) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6441 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6441.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6441.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6441.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6445 = t_1;\n        float3 _6446 = normalize(_6445);\n        t_1 = _6446;\n        float3 _6455 = cross(n, _6446) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10684 = normalize((t_1 * s.hair_flow.x) + (_6455 * s.hair_flow.y));\n        }\n        else\n        {\n            _10684 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6455 * sin(s.anisotropy_rotation)));\n        }\n        _10682 = true;\n        _10683 = _6415;\n        _10685 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10686 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10687 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10688 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6415;\n        _10661 = true;\n    }\n    FaLayers _10717 = { _10661, _10662, _10663, _10664, _10665, _10666, _10667, _10668, i.world_normal, _10670, _10671, _10672, _10673, _10674, _10675, _10676, _10677, _10678, _10679, _10680, _10681, _10682, _10683, _10684, _10685, _10686, _10687, _10688 };\n    return _10717;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5978 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5981 = _5978.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5981 * _5981, exp2((-9.27999973297119140625f) * ndv)) * _5981) + _5978.y)) + _5978.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5559 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5566 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5573 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5579 = dot(bx.xyz, d);\n    float _5583 = dot(by.xyz, d);\n    float _5587 = dot(bz.xyz, d);\n    float _5593;\n    if (_5579 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5593 = (1.0f - _5559) / _5579;\n    }\n    else\n    {\n        float _5607;\n        if (_5579 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5607 = ((-1.0f) - _5559) / _5579;\n        }\n        else\n        {\n            _5607 = 1000000015047466219876688855040.0f;\n        }\n        _5593 = _5607;\n    }\n    float tx = _5593;\n    float _5624;\n    if (_5583 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5624 = (1.0f - _5566) / _5583;\n    }\n    else\n    {\n        float _5637;\n        if (_5583 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5637 = ((-1.0f) - _5566) / _5583;\n        }\n        else\n        {\n            _5637 = 1000000015047466219876688855040.0f;\n        }\n        _5624 = _5637;\n    }\n    float ty = _5624;\n    float _5653;\n    if (_5587 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5653 = (1.0f - _5573) / _5587;\n    }\n    else\n    {\n        float _5666;\n        if (_5587 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5666 = ((-1.0f) - _5573) / _5587;\n        }\n        else\n        {\n            _5666 = 1000000015047466219876688855040.0f;\n        }\n        _5653 = _5666;\n    }\n    float _5678 = tx;\n    float _5681 = (_5678 > 0.0f) ? _5678 : 1000000015047466219876688855040.0f;\n    tx = _5681;\n    float _5682 = ty;\n    float _5685 = (_5682 > 0.0f) ? _5682 : 1000000015047466219876688855040.0f;\n    ty = _5685;\n    float _5695 = min(_5681, min(_5685, (_5653 > 0.0f) ? _5653 : 1000000015047466219876688855040.0f));\n    if (_5695 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5711 = (fa_world_pos + (d * _5695)) - posw.xyz;\n    float3 _5716;\n    if (dot(_5711, _5711) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5716 = normalize(_5711);\n    }\n    else\n    {\n        _5716 = d;\n    }\n    return _5716;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5425;\n    if (lv == 0)\n    {\n        _5425 = 0.0f;\n    }\n    else\n    {\n        _5425 = res + 2.0f;\n    }\n    float _5435;\n    if (lv == 0)\n    {\n        _5435 = 0.0f;\n    }\n    else\n    {\n        _5435 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5425, _5435)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5481;\n    if (res > 64.5f)\n    {\n        _5481 = 5.0f;\n    }\n    else\n    {\n        _5481 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5496 = clamp(rough, 0.0f, 1.0f) * (_5481 - 1.0f);\n    int _5503 = int(min(floor(_5496), _5481 - 2.0f));\n    float _5508 = _5496 - float(_5503);\n    float3 param = d;\n    float2 _5512 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5503;\n    float2 param_4 = _5512;\n    float3 _5522 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5508 < 0.00200000009499490261077880859375f)\n    {\n        return _5522;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5503 + 1;\n    float2 param_8 = _5512;\n    return lerp(_5522, fa_probe_level(param_5, param_6, param_7, param_8), _5508.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_698_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5742 = (1.0f - _698_fa_rpa_tile.w) - _698_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5746 = _5742 > 0.0005000000237487256526947021484375f;\n    bool _5752;\n    if (_5746)\n    {\n        _5752 = _698_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5752 = _5746;\n    }\n    if (_5752)\n    {\n        float _5758 = rough * rough;\n        float _5787 = 0.60000002384185791015625f * _5758;\n        outc = lerp(lerp(_698_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_698_fa_env_horizon.xyz, _698_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5758)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5787, 0.0500000007450580596923828125f + _5787, d.y).xxx), ((_698_fa_env_sky.xyz + _698_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5758 * 0.60000002384185791015625f).xxx) * _5742;\n    }\n    float4 _5852;\n    float4 _5873;\n    float4 _5887;\n    float4 _5901;\n    float4 _5915;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _698_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5742;\n        bool _5842;\n        if (_5746)\n        {\n            _5842 = _698_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5842 = _5746;\n        }\n        bool run = _5842;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5852 = _698_fa_rpa_tile;\n            }\n            else\n            {\n                _5852 = _698_fa_rpb_tile;\n            }\n            origin = _5852.xy;\n            res = _5852.z;\n            wgt = _5852.w;\n            run = _5852.w > 0.0f;\n            if (t == 1)\n            {\n                _5873 = _698_fa_rpa_pos;\n            }\n            else\n            {\n                _5873 = _698_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5887 = _698_fa_rpa_bx;\n            }\n            else\n            {\n                _5887 = _698_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5901 = _698_fa_rpa_by;\n            }\n            else\n            {\n                _5901 = _698_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5915 = _698_fa_rpa_bz;\n            }\n            else\n            {\n                _5915 = _698_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5873;\n                float4 param_2 = _5887;\n                float4 param_3 = _5901;\n                float4 param_4 = _5915;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6534 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6534, _6534) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6534), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6562;\n            if (L.aniso >= 0.0f)\n            {\n                _6562 = L.b;\n            }\n            else\n            {\n                _6562 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6562, v), _6562), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6593 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6593.x) + (L.f90.xxx * _6593.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6663 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6663.x) + _6663.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6724 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6728 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6739 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6739;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6724;\n    float param_5 = _6728;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6724.xxx);\n    FaLayers _6756 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6756;\n    float3 param_8 = _6739;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6728;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7422 = fa_light_unshadowed(param, param_1);\n        float _7430 = dot(_7422.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7430 > bestPower)\n        {\n            bestPower = _7430;\n            best = n;\n        }\n    }\n    float3 lit = (_698_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7459 = fa_light(param_2, param_3);\n        float _7467;\n        if (dot(s.normal, _7459.direction) > 0.5f)\n        {\n            _7467 = 1.0f;\n        }\n        else\n        {\n            _7467 = _7473_dark;\n        }\n        lit += ((s.albedo * _7459.color) * _7467);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7473_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2386_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2386_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4670 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4673;\n            if (_4670 == 0)\n            {\n                _4673 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4681;\n                if (_4670 == 1)\n                {\n                    _4681 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4689;\n                    if (_4670 == 2)\n                    {\n                        _4689 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4697;\n                        if (_4670 == 3)\n                        {\n                            _4697 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4707 = (_4670 == 4).xxx;\n                            _4697 = float3(_4707.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4707.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4707.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4689 = _4697;\n                    }\n                    _4681 = _4689;\n                }\n                _4673 = _4681;\n            }\n            paint = lerp(_4673, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4729 = int(_2386_fa_shadow_cfg.x + 0.5f);\n    float _4739 = dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4742 = _4729 > 0;\n    bool _4751;\n    if (_4742)\n    {\n        int param = _4729 - 1;\n        _4751 = _4739 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4751 = _4742;\n    }\n    if (_4751)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4755 = _4729 > 1;\n        bool _4762;\n        if (_4755)\n        {\n            _4762 = _4739 > _2386_fa_shadow_split.x;\n        }\n        else\n        {\n            _4762 = _4755;\n        }\n        if (_4762)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4766 = _4729 > 2;\n        bool _4773;\n        if (_4766)\n        {\n            _4773 = _4739 > _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            _4773 = _4766;\n        }\n        if (_4773)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4777 = _4729 > 3;\n        bool _4784;\n        if (_4777)\n        {\n            _4784 = _4739 > _2386_fa_shadow_split.z;\n        }\n        else\n        {\n            _4784 = _4777;\n        }\n        if (_4784)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_698_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _9905 = int(fa_pv_info.x + 0.5f);\n    float3 _9909;\n    if (_9905 == 0)\n    {\n        _9909 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _9916;\n        if (_9905 == 1)\n        {\n            _9916 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _9926 = (_9905 == 2).xxx;\n            _9916 = float3(_9926.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _9926.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _9926.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _9909 = _9916;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _9909 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7566 = int2(frag) & int2(3, 3);\n    int _7569 = _7566.x;\n    int _7572 = _7566.y;\n    int _7573 = _7572 & 1;\n    int _7586 = _7572 >> 1;\n    return (float((4 * ((2 * ((_7569 & 1) ^ _7573)) + _7573)) + ((2 * ((_7569 >> 1) ^ _7586)) + _7586)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7609 = _698_fa_retro.z > 0.5f;\n    if (_7609)\n    {\n        float3 param = c;\n        float3 _7614 = fa_linear_to_srgb(param);\n        c = _7614;\n    }\n    float _7619 = exp2(_698_fa_retro.x) - 1.0f;\n    float _7624;\n    if (_698_fa_retro.y > 0.5f)\n    {\n        float _7634;\n        if (gl_FragCoord.x >= _698_fa_stereo_px.x)\n        {\n            _7634 = _698_fa_stereo_px.x;\n        }\n        else\n        {\n            _7634 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7634, 0.0f);\n        _7624 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7624 = 0.5f;\n    }\n    c = floor((c * _7619) + _7624.xxx) / _7619.xxx;\n    if (_7609)\n    {\n        float3 param_2 = c;\n        float3 _7664 = fa_srgb_to_linear(param_2);\n        c = _7664;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10432 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10432 = -_10432;\n    }\n    float2 param = fa_uv;\n    float2 _9981 = fa_retro_uv(param);\n    bool _9988 = _698_fa_stereo_px.x > 0.0f;\n    bool _9996;\n    if (_9988)\n    {\n        _9996 = gl_FragCoord.x >= _698_fa_stereo_px.x;\n    }\n    else\n    {\n        _9996 = _9988;\n    }\n    float4 _9997;\n    if (_9996)\n    {\n        _9997 = _698_fa_camera_pos_r;\n    }\n    else\n    {\n        _9997 = _698_fa_camera_pos;\n    }\n    float3 _10009 = normalize(_9997.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10445 = { fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing };\n    SurfaceInput param_2 = _10445;\n    Surface _10017 = fa_standard_surface(param_2);\n    float3 _10463 = _10017.albedo;\n    float _10464 = _10017.alpha;\n    float3 _10465 = _10017.normal;\n    float _10466 = _10017.metallic;\n    float _10467 = _10017.roughness;\n    float _10468 = _10017.occlusion;\n    float3 _10469 = _10017.emission;\n    float _10470 = _10017.clearcoat;\n    float _10471 = _10017.clearcoat_roughness;\n    float3 _10472 = _10017.sheen_color;\n    float _10473 = _10017.sheen_roughness;\n    float _10474 = _10017.anisotropy;\n    float _10475 = _10017.anisotropy_rotation;\n    float _10476 = _10017.specular;\n    float _10477 = _10017.ior;\n    float3 _10478 = _10017.specular_color;\n    float _10479 = _10017.transmission;\n    float _10480 = _10017.thickness;\n    float3 _10481 = _10017.attenuation_color;\n    float _10482 = _10017.attenuation_distance;\n    float _10483 = _10017.hair;\n    float _10484 = _10017.hair_shift;\n    float _10485 = _10017.hair_secondary_shift;\n    float3 _10486 = _10017.hair_secondary_color;\n    float _10487 = _10017.hair_wrap;\n    float2 _10488 = _10017.hair_flow;\n    SurfaceInput _10453 = { fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing };\n    SurfaceInput param_3 = _10453;\n    Surface param_4 = _10017;\n    surface(param_3, param_4);\n    _10463 = param_4.albedo;\n    _10464 = param_4.alpha;\n    _10465 = param_4.normal;\n    _10466 = param_4.metallic;\n    _10467 = param_4.roughness;\n    _10468 = param_4.occlusion;\n    _10469 = param_4.emission;\n    _10470 = param_4.clearcoat;\n    _10471 = param_4.clearcoat_roughness;\n    _10472 = param_4.sheen_color;\n    _10473 = param_4.sheen_roughness;\n    _10474 = param_4.anisotropy;\n    _10475 = param_4.anisotropy_rotation;\n    _10476 = param_4.specular;\n    _10477 = param_4.ior;\n    _10478 = param_4.specular_color;\n    _10479 = param_4.transmission;\n    _10480 = param_4.thickness;\n    _10481 = param_4.attenuation_color;\n    _10482 = param_4.attenuation_distance;\n    _10483 = param_4.hair;\n    _10484 = param_4.hair_shift;\n    _10485 = param_4.hair_secondary_shift;\n    _10486 = param_4.hair_secondary_color;\n    _10487 = param_4.hair_wrap;\n    _10488 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10432;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10463 = param_7;\n    _10465 = param_8;\n    if (_698_fa_emissive.w < 0.5f)\n    {\n        Surface _10594 = { _10463, _10464, _10465, _10466, _10467, _10468, _10469, _10470, _10471, _10472, _10473, _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488 };\n        Surface param_9 = _10594;\n        float3 param_10 = _10432;\n        fa_apply_weather(param_9, param_10);\n        _10463 = param_9.albedo;\n        _10464 = param_9.alpha;\n        _10465 = param_9.normal;\n        _10466 = param_9.metallic;\n        _10467 = param_9.roughness;\n        _10468 = param_9.occlusion;\n        _10469 = param_9.emission;\n        _10470 = param_9.clearcoat;\n        _10471 = param_9.clearcoat_roughness;\n        _10472 = param_9.sheen_color;\n        _10473 = param_9.sheen_roughness;\n        _10474 = param_9.anisotropy;\n        _10475 = param_9.anisotropy_rotation;\n        _10476 = param_9.specular;\n        _10477 = param_9.ior;\n        _10478 = param_9.specular_color;\n        _10479 = param_9.transmission;\n        _10480 = param_9.thickness;\n        _10481 = param_9.attenuation_color;\n        _10482 = param_9.attenuation_distance;\n        _10483 = param_9.hair;\n        _10484 = param_9.hair_shift;\n        _10485 = param_9.hair_secondary_shift;\n        _10486 = param_9.hair_secondary_color;\n        _10487 = param_9.hair_wrap;\n        _10488 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_698_fa_emissive.w > 0.5f)\n    {\n        result = _10463;\n    }\n    else\n    {\n        float3 _10068 = _10465;\n        float3 _10069 = normalize(_10068);\n        bool _10075 = _698_fa_gi_px.z > 0.5f;\n        bool _10081;\n        if (_10075)\n        {\n            _10081 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _10081 = _10075;\n        }\n        if (_10081)\n        {\n            float3 param_11 = _10069;\n            float3 param_12 = _10009;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10465 = _10069;\n        SurfaceInput _10461 = { fa_world_pos, _10432, fa_world_tangent, _9981, fa_vertex_color, _10009, gl_FrontFacing };\n        SurfaceInput param_13 = _10461;\n        Surface _10647 = { _10463, _10464, _10069, _10466, _10467, _10468, _10469, _10470, _10471, _10472, _10473, _10474, _10475, _10476, _10477, _10478, _10479, _10480, _10481, _10482, _10483, _10484, _10485, _10486, _10487, _10488 };\n        Surface param_14 = _10647;\n        float3 _10096 = lighting(param_13, param_14);\n        result = _10096;\n    }\n    float3 _10100 = result;\n    float3 _10101 = _10100 + _10469;\n    result = _10101;\n    float3 param_15 = _10101;\n    float3 param_16 = fa_world_pos;\n    float3 _10107 = fa_shadow_debug(param_15, param_16);\n    result = _10107;\n    float3 param_17 = _10107;\n    result = fa_pv_debug(param_17);\n    bool _10113 = _698_fa_fog.w > 0.0f;\n    bool _10120;\n    if (!_10113)\n    {\n        _10120 = _698_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10120 = _10113;\n    }\n    if (_10120)\n    {\n        bool _10136;\n        if (_9988)\n        {\n            _10136 = gl_FragCoord.x >= _698_fa_stereo_px.x;\n        }\n        else\n        {\n            _10136 = _9988;\n        }\n        float4 _10137;\n        if (_10136)\n        {\n            _10137 = _698_fa_camera_pos_r;\n        }\n        else\n        {\n            _10137 = _698_fa_camera_pos;\n        }\n        float3 _10147 = fa_world_pos - _10137.xyz;\n        float _10153 = dot(_10147, _698_fa_fog_c.xyz);\n        bool _10157 = _698_fa_fog_c.w > 0.5f;\n        float _10158;\n        if (_10157)\n        {\n            _10158 = _10153;\n        }\n        else\n        {\n            _10158 = length(_10147);\n        }\n        float _10170 = _10158 - _698_fa_fog_b.x;\n        if (_10170 > 0.0f)\n        {\n            float _10179 = _698_fa_fog.w * _10170;\n            float tau = _10179 * _10179;\n            if (_698_fa_fog_b.y > 0.0f)\n            {\n                float _10195;\n                if (_10157)\n                {\n                    _10195 = fa_world_pos.y - (_698_fa_fog_c.y * _10153);\n                }\n                else\n                {\n                    bool _10215;\n                    if (_9988)\n                    {\n                        _10215 = gl_FragCoord.x >= _698_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10215 = _9988;\n                    }\n                    float4 _10216;\n                    if (_10215)\n                    {\n                        _10216 = _698_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10216 = _698_fa_camera_pos;\n                    }\n                    _10195 = _10216.y;\n                }\n                float _10235 = lerp(_10195, fa_world_pos.y, clamp(_698_fa_fog_b.x / _10158, 0.0f, 1.0f));\n                float _10239 = fa_world_pos.y - _10235;\n                float _10244 = _10235 - _698_fa_fog_b.z;\n                float _10249 = fa_world_pos.y - _698_fa_fog_b.z;\n                bool _10252 = _10244 <= 0.0f;\n                bool _10253 = !_10252;\n                bool _10259;\n                if (_10253)\n                {\n                    _10259 = _698_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10259 = _10252;\n                }\n                float _10260;\n                if (_10259)\n                {\n                    _10260 = _698_fa_fog_b.y;\n                }\n                else\n                {\n                    _10260 = _698_fa_fog_b.y * exp(-min(_698_fa_fog_b.w * _10244, 80.0f));\n                }\n                bool _10287;\n                if (_10253)\n                {\n                    _10287 = _698_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10287 = _10252;\n                }\n                float _10288;\n                if (_10287)\n                {\n                    _10288 = _698_fa_fog_b.y * _10244;\n                }\n                else\n                {\n                    _10288 = (_698_fa_fog_b.y * (1.0f - exp(-min(_698_fa_fog_b.w * _10244, 80.0f)))) / _698_fa_fog_b.w;\n                }\n                bool _10313 = _10249 <= 0.0f;\n                bool _10320;\n                if (!_10313)\n                {\n                    _10320 = _698_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10320 = _10313;\n                }\n                float _10321;\n                if (_10320)\n                {\n                    _10321 = _698_fa_fog_b.y * _10249;\n                }\n                else\n                {\n                    _10321 = (_698_fa_fog_b.y * (1.0f - exp(-min(_698_fa_fog_b.w * _10249, 80.0f)))) / _698_fa_fog_b.w;\n                }\n                float _10348;\n                if (abs(_10239) < 0.001000000047497451305389404296875f)\n                {\n                    _10348 = _10260;\n                }\n                else\n                {\n                    _10348 = (_10321 - _10288) / _10239;\n                }\n                tau += (_10170 * max(_10348, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_698_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10158 - _698_fa_retro_b.x) / max(_698_fa_retro_b.y - _698_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _698_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_698_fa_retro.x > 0.0f)\n    {\n        float3 param_18 = result;\n        float3 _10418 = fa_retro_depth(param_18);\n        result = _10418;\n    }\n    fa_frag_color = float4(result, _10464);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_698",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7473",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_698",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7473",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_698",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7473",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_698",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7473",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_retro : packoffset(c54);\n    float4 _203_fa_retro_b : packoffset(c55);\n    float4 _203_fa_layers_e : packoffset(c56);\n    float4 _203_fa_layers_f : packoffset(c57);\n    float4 _203_fa_leaf_a : packoffset(c58);\n    float4 _203_fa_leaf_b : packoffset(c59);\n    float4 _203_fa_weather : packoffset(c60);\n    float4 _203_fa_weather2 : packoffset(c61);\n    float4 _203_fa_weather3 : packoffset(c62);\n    float4 _203_fa_weather4 : packoffset(c63);\n    float4 _203_fa_camera_pos_r : packoffset(c64);\n    float4 _203_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    float4 _278 = (_1027 * _203_fa_base_color) * i.vertex_color;\n    float3 _970 = i.world_normal;\n    float2 _993 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = _203_fa_layers_a.x;\n    float _976 = _203_fa_layers_a.y;\n    float _979 = _203_fa_layers_a.z;\n    float _978 = _203_fa_layers_b.w;\n    float _981 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    Surface _1020 = { _278.xyz, _278.w, _970, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _975, _976, _203_fa_layers_b.xyz, _978, _979, _203_fa_layers_a.w, _981, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _993 };\n    return _1020;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _854 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _854;\n    SurfaceInput _862 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _862;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1056,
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
            "size": 1056,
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
            "size": 1056,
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
