{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _481 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _481;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _488 = _309.world_pos;\n    fa_world_pos = _488;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_488, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _493 = clip;\n        inside = _493.w + (_356 * _493.x);\n        _493.x = (0.5f * _493.x) + ((0.5f * _356) * _493.w);\n        clip = _493;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7033[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _859_fa_camera_pos : packoffset(c0);\n    float4 _859_fa_ambient : packoffset(c1);\n    float4 _859_fa_base_color : packoffset(c2);\n    float4 _859_fa_emissive : packoffset(c3);\n    float4 _859_fa_model_emissive : packoffset(c4);\n    float4 _859_fa_pbr : packoffset(c5);\n    float4 _859_fa_maps : packoffset(c6);\n    float4 _859_fa_fog : packoffset(c7);\n    float4 _859_fa_fog_b : packoffset(c8);\n    float4 _859_fa_fog_c : packoffset(c9);\n    float4 _859_fa_counts : packoffset(c10);\n    float4 _859_fa_env_sky : packoffset(c11);\n    float4 _859_fa_env_horizon : packoffset(c12);\n    float4 _859_fa_time : packoffset(c13);\n    float4 _859_fa_cl_vpx : packoffset(c14);\n    float4 _859_fa_cl_vpy : packoffset(c15);\n    float4 _859_fa_cl_vpw : packoffset(c16);\n    float4 _859_fa_cl_fwd : packoffset(c17);\n    float4 _859_fa_cl_grid : packoffset(c18);\n    float4 _859_fa_cl_info : packoffset(c19);\n    float4 _859_fa_layers_a : packoffset(c20);\n    float4 _859_fa_layers_b : packoffset(c21);\n    float4 _859_fa_layers_c : packoffset(c22);\n    float4 _859_fa_layers_d : packoffset(c23);\n    float4 _859_fa_ct_a : packoffset(c24);\n    float4 _859_fa_ct_b : packoffset(c25);\n    float4 _859_fa_ct_vpx : packoffset(c26);\n    float4 _859_fa_ct_vpy : packoffset(c27);\n    float4 _859_fa_ct_vpw : packoffset(c28);\n    float4 _859_fa_ct_fwd : packoffset(c29);\n    float4 _859_fa_tr_a : packoffset(c30);\n    float4 _859_fa_tr_b : packoffset(c31);\n    float4 _859_fa_probe_sh[9] : packoffset(c32);\n    float4 _859_fa_atlas : packoffset(c41);\n    float4 _859_fa_rpa_tile : packoffset(c42);\n    float4 _859_fa_rpa_pos : packoffset(c43);\n    float4 _859_fa_rpa_bx : packoffset(c44);\n    float4 _859_fa_rpa_by : packoffset(c45);\n    float4 _859_fa_rpa_bz : packoffset(c46);\n    float4 _859_fa_rpb_tile : packoffset(c47);\n    float4 _859_fa_rpb_pos : packoffset(c48);\n    float4 _859_fa_rpb_bx : packoffset(c49);\n    float4 _859_fa_rpb_by : packoffset(c50);\n    float4 _859_fa_rpb_bz : packoffset(c51);\n    float4 _859_fa_gi : packoffset(c52);\n    float4 _859_fa_gi_px : packoffset(c53);\n    float4 _859_fa_pv : packoffset(c54);\n    float4 _859_fa_retro : packoffset(c55);\n    float4 _859_fa_retro_b : packoffset(c56);\n    float4 _859_fa_layers_e : packoffset(c57);\n    float4 _859_fa_layers_f : packoffset(c58);\n    float4 _859_fa_leaf_a : packoffset(c59);\n    float4 _859_fa_leaf_b : packoffset(c60);\n    float4 _859_fa_weather : packoffset(c61);\n    float4 _859_fa_weather2 : packoffset(c62);\n    float4 _859_fa_vt[5] : packoffset(c63);\n    float4 _859_fa_weather3 : packoffset(c68);\n    float4 _859_fa_weather4 : packoffset(c69);\n    float4 _859_fa_camera_pos_r : packoffset(c70);\n    float4 _859_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2721_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2721_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2721_fa_shadow_info[4] : packoffset(c20);\n    float4 _2721_fa_shadow_split : packoffset(c24);\n    float4 _2721_fa_shadow_cfg : packoffset(c25);\n    float4 _2721_fa_shadow_bias : packoffset(c26);\n    float4 _2721_fa_shadow_eye : packoffset(c27);\n    float4 _2721_fa_shadow_fwd : packoffset(c28);\n    float4 _2721_fa_shadow_lcfg : packoffset(c29);\n    float4 _2721_fa_vsm_win[12] : packoffset(c30);\n    float4 _2721_fa_vsm_ax : packoffset(c42);\n    float4 _2721_fa_vsm_ay : packoffset(c43);\n    float4 _2721_fa_vsm_az : packoffset(c44);\n    float4 _2721_fa_vsm_sel : packoffset(c45);\n    float4 _2721_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10682_alphaCutoff : packoffset(c0);\n    float _10682_fa_pad0 : packoffset(c0.y);\n    float _10682_fa_pad1 : packoffset(c0.z);\n    float _10682_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10744;\n    if (_859_fa_retro_b.z > 0.5f)\n    {\n        _10744 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10744 = uv;\n    }\n    return _10744;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1987 = _859_fa_cl_info.x < 0.0f;\n    bool _1994;\n    if (!_1987)\n    {\n        _1994 = _859_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    bool _2002;\n    if (!_1994)\n    {\n        _2002 = _859_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2002 = _1994;\n    }\n    bool _2009;\n    if (!_2002)\n    {\n        _2009 = _859_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2009 = _2002;\n    }\n    bool _2016;\n    if (!_2009)\n    {\n        _2016 = _859_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2016 = _2009;\n    }\n    if (_2016)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2026 = float4(world_pos, 1.0f);\n    float _2032 = dot(_859_fa_cl_vpw, _2026);\n    if (!(_2032 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2054 = float2(dot(_859_fa_cl_vpx, _2026), dot(_859_fa_cl_vpy, _2026)) / _2032.xx;\n    int _2058 = int(_859_fa_cl_grid.x);\n    int _2062 = int(_859_fa_cl_grid.y);\n    int param = (int(_859_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_859_fa_cl_fwd.xyz, world_pos) + _859_fa_cl_fwd.w, _859_fa_cl_grid.w) / _859_fa_cl_grid.w) * _859_fa_cl_grid.z)), 0, int(_859_fa_cl_info.y) - 1) * _2062) + clamp(int(floor(((_2054.y * 0.5f) + 0.5f) * _859_fa_cl_grid.y)), 0, _2062 - 1)) * _2058)) + clamp(int(floor(((_2054.x * 0.5f) + 0.5f) * _859_fa_cl_grid.x)), 0, _2058 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2138 = fa_cluster_texel(param);\n    return int2(int(_2138.x), int(_2138.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9037 = dot(_859_fa_ct_fwd.xyz, world_pos) + _859_fa_ct_fwd.w;\n    float _9040 = fwidth(_9037);\n    bool _9043 = _859_fa_ct_b.y > 0.5f;\n    bool _9050;\n    if (!_9043)\n    {\n        _9050 = _859_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9050 = _9043;\n    }\n    if (_9050)\n    {\n        fa_rt_slope = min(1.5f * _9040, 0.100000001490116119384765625f * _9037);\n    }\n    fa_cl_ndir = int(_859_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9065 = fa_cluster_lookup(param);\n    fa_cl_slot = _9065.x;\n    fa_cl_local = _9065.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10300;\n    if (info.x < 0.0f)\n    {\n        _10300 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10300 = info.x;\n    }\n    int _10311 = int(_10300);\n    int param = _10311 + (level >> 1);\n    float4 _10318 = fa_vt_texel(param);\n    float2 _10323;\n    if ((level & 1) == 0)\n    {\n        _10323 = _10318.xy;\n    }\n    else\n    {\n        _10323 = _10318.zw;\n    }\n    float2 _10342 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _10345 = frac(uv);\n    float2 _10359 = min(floor((_10345 * _10342) * 0.0078125f.xx), ceil(_10342 * 0.0078125f.xx) - 1.0f.xx);\n    int _10375 = (int(_10323.x) + (int(_10359.y) * int(_10323.y))) + int(_10359.x);\n    int param_1 = (_10311 + 8) + (_10375 >> 2);\n    float4 _10383 = fa_vt_texel(param_1);\n    int _10386 = _10375 & 3;\n    float _10390;\n    if (_10386 == 0)\n    {\n        _10390 = _10383.x;\n    }\n    else\n    {\n        float _10398;\n        if (_10386 == 1)\n        {\n            _10398 = _10383.y;\n        }\n        else\n        {\n            float _10406;\n            if (_10386 == 2)\n            {\n                _10406 = _10383.z;\n            }\n            else\n            {\n                _10406 = _10383.w;\n            }\n            _10398 = _10406;\n        }\n        _10390 = _10398;\n    }\n    float _10420 = max(_10390 - 1.0f, 0.0f);\n    float _10425 = floor(_10420 * 0.000244140625f);\n    float _10430 = _10420 - (_10425 * 4096.0f);\n    float _10434 = floor(_10430 * 0.015625f);\n    int _10444 = int(_10425);\n    float2 _10455 = float2(max((int2(info.yz + 0.5f.xx) >> _10444.xx), int2(1, 1)));\n    return float4((((float2(_10430 - (_10434 * 64.0f), _10434) * 136.0f) + 4.0f.xx) + clamp((_10345 * _10455) - (min(float2(int2(_10359 + 0.5f.xx) >> max((_10444 - level), 0).xx), ceil(_10455 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10455 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10511 = dx * info.yz;\n    float2 _10516 = dy * info.yz;\n    float _10520 = dot(_10511, _10511);\n    float _10524 = dot(_10516, _10516);\n    float _10545 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10554 = clamp((0.5f * log2(max(max(min(_10520, _10524), max(_10520, _10524) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10545);\n    float _10557 = floor(_10554);\n    weight = _10554 - _10557;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10557);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10557 + 1.0f, _10545));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10584 = dx * tap.zw;\n    float2 _10589 = dy * tap.zw;\n    float _10597 = max(length(_10584), length(_10589)) * side;\n    float _10601;\n    if (_10597 > 4.0f)\n    {\n        _10601 = 4.0f / _10597;\n    }\n    else\n    {\n        _10601 = 1.0f;\n    }\n    return float4(_10584 * _10601, _10589 * _10601);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10643 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10649 = min(_10643, 128.0f.xx - _10643);\n    float3 _10662 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10670 = (min(_10649.x, _10649.y) < 2.0f).xxx;\n    return float4(float3(_10670.x ? 0.0f.xxx.x : _10662.x, _10670.y ? 0.0f.xxx.y : _10662.y, _10670.z ? 0.0f.xxx.z : _10662.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10728 = fa_linear_to_srgb(param);\n        c = _10728;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10736 = fa_srgb_to_linear(param_1);\n            c = _10736;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _781;\n    if (i.front_facing)\n    {\n        _781 = i.world_normal;\n    }\n    else\n    {\n        _781 = -i.world_normal;\n    }\n    float3 _805 = normalize(i.world_tangent.xyz - (_781 * dot(_781, i.world_tangent.xyz)));\n    float3 _832 = normalize(((_805 * m.x) + ((cross(_781, _805) * i.world_tangent.w) * m.y)) + (_781 * m.z));\n    float3 _835;\n    if (i.front_facing)\n    {\n        _835 = _832;\n    }\n    else\n    {\n        _835 = -_832;\n    }\n    return _835;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10873 = ddx(i.uv);\n    float2 _10877 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_859_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _859_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10873;\n        float2 param_3 = _10877;\n        float param_4 = _859_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10873;\n        float2 param_9 = _10877;\n        float4 param_10 = param_5;\n        float param_11 = _859_fa_vt[0].w;\n        float4 _10917 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10873;\n        float2 param_13 = _10877;\n        float4 param_14 = param_6;\n        float param_15 = _859_fa_vt[0].w;\n        float4 _10928 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10917.xy, _10917.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10928.xy, _10928.zw), param_7.xxxx);\n        if (_859_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _859_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _859_fa_env_horizon.w);\n    }\n    float param_19 = _859_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10987 = fa_tex_fix(param_21, param_22);\n    float4 _17016 = base_t;\n    _17016.x = _10987.x;\n    _17016.y = _10987.y;\n    _17016.z = _10987.z;\n    base_t = _17016;\n    float4 _11001 = (_17016 * _859_fa_base_color) * i.vertex_color;\n    float3 _16668 = i.world_normal;\n    float2 _16691 = 0.0f.xx;\n    if (_859_fa_maps.z > 0.5f)\n    {\n        float2 _11021 = ddx(i.uv);\n        float2 _11025 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_859_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _859_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11021;\n            float2 param_26 = _11025;\n            float param_27 = _859_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11021;\n            float2 param_32 = _11025;\n            float4 param_33 = param_28;\n            float param_34 = _859_fa_vt[1].w;\n            float4 _11064 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11021;\n            float2 param_36 = _11025;\n            float4 param_37 = param_29;\n            float param_38 = _859_fa_vt[1].w;\n            float4 _11075 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11064.xy, _11064.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11075.xy, _11075.zw), param_30.xxxx);\n            if (_859_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _859_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _859_fa_env_horizon.w);\n        }\n        float param_42 = _859_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11134 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11134 * 2.0f) - 1.0f.xxx;\n        bool _11141 = _859_fa_layers_f.w > 0.5f;\n        bool _11148;\n        if (_11141)\n        {\n            _11148 = _859_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11148 = _11141;\n        }\n        if (_11148)\n        {\n            _16691 = m.xy;\n        }\n        else\n        {\n            float3 _11157 = m;\n            float2 _11159 = _11157.xy * _859_fa_maps.x;\n            float3 _17025 = _11157;\n            _17025.x = _11159.x;\n            _17025.y = _11159.y;\n            m = _17025;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17025;\n            _16668 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11173 = ddx(i.uv);\n    float2 _11177 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_859_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _859_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11173;\n        float2 param_51 = _11177;\n        float param_52 = _859_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11173;\n        float2 param_57 = _11177;\n        float4 param_58 = param_53;\n        float param_59 = _859_fa_vt[2].w;\n        float4 _11216 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11173;\n        float2 param_61 = _11177;\n        float4 param_62 = param_54;\n        float param_63 = _859_fa_vt[2].w;\n        float4 _11227 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11216.xy, _11216.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11227.xy, _11227.zw), param_55.xxxx);\n        if (_859_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _859_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _859_fa_env_horizon.w);\n    }\n    float param_67 = _859_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11285 = fa_tex_fix(param_69, param_70);\n    float4 _17029 = mrt;\n    _17029.x = _11285.x;\n    _17029.y = _11285.y;\n    _17029.z = _11285.z;\n    mrt = _17029;\n    float2 _11309 = ddx(i.uv);\n    float2 _11313 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_859_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _859_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11309;\n        float2 param_74 = _11313;\n        float param_75 = _859_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11309;\n        float2 param_80 = _11313;\n        float4 param_81 = param_76;\n        float param_82 = _859_fa_vt[3].w;\n        float4 _11352 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11309;\n        float2 param_84 = _11313;\n        float4 param_85 = param_77;\n        float param_86 = _859_fa_vt[3].w;\n        float4 _11363 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11352.xy, _11352.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11363.xy, _11363.zw), param_78.xxxx);\n        if (_859_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _859_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _859_fa_env_horizon.w);\n    }\n    float param_90 = _859_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11422 = fa_tex_fix(param_92, param_93);\n    float2 _11434 = ddx(i.uv);\n    float2 _11438 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_859_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _859_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11434;\n        float2 param_97 = _11438;\n        float param_98 = _859_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11434;\n        float2 param_103 = _11438;\n        float4 param_104 = param_99;\n        float param_105 = _859_fa_vt[4].w;\n        float4 _11477 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11434;\n        float2 param_107 = _11438;\n        float4 param_108 = param_100;\n        float param_109 = _859_fa_vt[4].w;\n        float4 _11488 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11477.xy, _11477.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11488.xy, _11488.zw), param_101.xxxx);\n        if (_859_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _859_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _859_fa_env_horizon.w);\n    }\n    if (_859_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _859_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11558 = fa_tex_fix(param_115, param_116);\n    float _16673 = _859_fa_layers_a.x;\n    float _16674 = _859_fa_layers_a.y;\n    float _16677 = _859_fa_layers_a.z;\n    float _16676 = _859_fa_layers_b.w;\n    float _16679 = _859_fa_layers_c.x;\n    if (_859_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_859_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _16673 *= _11422.y;\n            _16674 *= _11422.z;\n            _16676 *= occ_t.w;\n        }\n        if (_859_fa_layers_c.z > 1.5f)\n        {\n            _16677 *= mrt.x;\n            _16679 *= mrt.w;\n        }\n    }\n    Surface _16718 = { _11001.xyz, _11001.w, _16668, clamp(_859_fa_pbr.x * _11285.z, 0.0f, 1.0f), clamp(_859_fa_pbr.y * _11285.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_859_fa_maps.y * (_11422.x - 1.0f)), _859_fa_emissive.xyz + (_859_fa_model_emissive.xyz * _11558), _16673, _16674, _859_fa_layers_b.xyz, _16676, _16677, _859_fa_layers_a.w, _16679, _859_fa_layers_c.y, _859_fa_layers_d.xyz, _859_fa_tr_a.x, _859_fa_tr_a.y, _859_fa_tr_b.xyz, _859_fa_tr_a.z, _859_fa_layers_e.x, _859_fa_layers_e.y, _859_fa_layers_e.z, _859_fa_layers_f.xyz, _859_fa_layers_e.w, _16691 };\n    return _16718;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14451 = fa_light_texel(param);\n    float2 _14456;\n    if ((level & 1) == 0)\n    {\n        _14456 = _14451.xy;\n    }\n    else\n    {\n        _14456 = _14451.zw;\n    }\n    float2 _14475 = float2(max((int2(g0.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _14489 = min(floor((uv * _14475) * 0.0078125f.xx), ceil(_14475 * 0.0078125f.xx) - 1.0f.xx);\n    int _14505 = (int(_14456.x) + (int(_14489.y) * int(_14456.y))) + int(_14489.x);\n    int param_1 = (base_levels + 8) + (_14505 >> 2);\n    float4 _14513 = fa_light_texel(param_1);\n    int _14516 = _14505 & 3;\n    float _14520;\n    if (_14516 == 0)\n    {\n        _14520 = _14513.x;\n    }\n    else\n    {\n        float _14528;\n        if (_14516 == 1)\n        {\n            _14528 = _14513.y;\n        }\n        else\n        {\n            float _14536;\n            if (_14516 == 2)\n            {\n                _14536 = _14513.z;\n            }\n            else\n            {\n                _14536 = _14513.w;\n            }\n            _14528 = _14536;\n        }\n        _14520 = _14528;\n    }\n    float _14550 = max(_14520 - 1.0f, 0.0f);\n    float _14554 = floor(_14550 * 0.000244140625f);\n    float _14559 = _14550 - (_14554 * 4096.0f);\n    float _14563 = floor(_14559 * 0.015625f);\n    int _14573 = int(_14554);\n    float2 _14584 = float2(max((int2(g0.yz + 0.5f.xx) >> _14573.xx), int2(1, 1)));\n    return float4(((float2(_14559 - (_14563 * 64.0f), _14563) * 136.0f) + 4.0f.xx) + clamp((uv * _14584) - (min(float2(int2(_14489 + 0.5f.xx) >> max((_14573 - level), 0).xx), ceil(_14584 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14584);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _14634 = int(_859_fa_retro_b.w + 0.5f);\n    int param = _14634 - 1;\n    float4 _14639 = fa_light_texel(param);\n    int param_1 = _14634;\n    float4 _14644 = fa_light_texel(param_1);\n    int param_2 = _14634 + 1;\n    float4 _14649 = fa_light_texel(param_2);\n    int param_3 = _14634 + 2;\n    float4 _14654 = fa_light_texel(param_3);\n    int param_4 = _14634 + 3;\n    float4 _14659 = fa_light_texel(param_4);\n    int param_5 = _14634 + 4;\n    float4 _14664 = fa_light_texel(param_5);\n    float4 _14670 = float4(world, 1.0f);\n    float _14677 = dot(_14644, _14670);\n    float3 _14684 = ddx(world);\n    float3 _14687 = ddy(world);\n    float2 _14692 = _14659.xy;\n    float2 _14695 = (float3(dot(_14639, _14670), _14677, dot(_14649, _14670)).xz * _14692) + 0.5f.xx;\n    bool _14699 = any(bool2(_14695.x < 0.0f.xx.x, _14695.y < 0.0f.xx.y));\n    bool _14706;\n    if (!_14699)\n    {\n        _14706 = any(bool2(_14695.x > 1.0f.xx.x, _14695.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _14706 = _14699;\n    }\n    if (_14706)\n    {\n        return;\n    }\n    float3 _14712 = _14639.xyz;\n    float3 _14716 = _14649.xyz;\n    float2 _14724 = _14654.yz;\n    float2 _14725 = (float2(dot(_14712, _14684), dot(_14716, _14684)) * _14692) * _14724;\n    float2 _14741 = (float2(dot(_14712, _14687), dot(_14716, _14687)) * _14692) * _14724;\n    float _14745 = dot(_14725, _14725);\n    float _14749 = dot(_14741, _14741);\n    float4 param_6 = _14654;\n    int param_7 = int(_14654.x + 0.5f);\n    float2 param_8 = _14695;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_14745, _14749), max(_14745, _14749) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _14659.z - 1.0f));\n    float4 _14782 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _14787 = _14782.xy - 0.5f.xx;\n    float2 _14790 = floor(_14787);\n    int2 _14791 = int2(_14790);\n    float2 _14802 = _14787 - _14790;\n    float4 _14809 = fa_emissive_tex.Load(int3(_14791, 0));\n    float4 _14817 = fa_emissive_tex.Load(int3(_14791 + int2(1, 0), 0));\n    float4 _14825 = fa_emissive_tex.Load(int3(_14791 + int2(0, 1), 0));\n    float4 _14833 = fa_emissive_tex.Load(int3(_14791 + int2(1, 1), 0));\n    int2 _14840 = _14791 + int2(int(_14654.w + 0.5f), 0);\n    float4 _14842 = fa_emissive_tex.Load(int3(_14840, 0));\n    float4 _14852 = fa_emissive_tex.Load(int3(_14840 + int2(1, 0), 0));\n    float4 _14862 = fa_emissive_tex.Load(int3(_14840 + int2(0, 1), 0));\n    float4 _14872 = fa_emissive_tex.Load(int3(_14840 + int2(1, 1), 0));\n    float _14883 = ((_14809.w * 65280.0f) + (_14842.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14892 = ((_14817.w * 65280.0f) + (_14852.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14901 = ((_14825.w * 65280.0f) + (_14862.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14910 = ((_14833.w * 65280.0f) + (_14872.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14917 = _14802.x;\n    float _14925 = _14802.y;\n    float _14928 = _14664.y;\n    float _14943 = 1.0f - smoothstep(0.0f, _859_fa_leaf_b.w, (_14677 - (_14664.x + (lerp(lerp(_14883, _14892, _14917), lerp(_14901, _14910, _14917), _14925) * _14928))) * _14664.z);\n    if (_14943 <= 0.0f)\n    {\n        return;\n    }\n    float4 _14954 = _14917.xxxx;\n    float4 _14964 = _14925.xxxx;\n    float4 _14965 = lerp(lerp(_14809, _14817, _14954), lerp(_14825, _14833, _14954), _14964);\n    float4 _14982 = lerp(lerp(_14842, _14852, _14954), lerp(_14862, _14872, _14954), _14964);\n    float2 _14992 = 1.0f.xx / max(_14692 * _14782.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15030 = (_14982.xy * 2.0f) - 1.0f.xx;\n    float3 _15050 = (normalize(float3(-((lerp(_14892 - _14883, _14910 - _14901, _14925) * _14928) / _14992.x), 1.0f, -((lerp(_14901 - _14883, _14910 - _14892, _14917) * _14928) / _14992.y))) * sqrt(max(1.0f - dot(_15030, _15030), 0.0f))) + float3(_15030.x, 0.0f, _15030.y);\n    float3 _15075;\n    if (_14659.w > 0.5f)\n    {\n        float3 param_10 = _14965.xyz;\n        float param_11 = 1.0f;\n        float3 _15082 = fa_tex_fix(param_10, param_11);\n        _15075 = _15082;\n    }\n    else\n    {\n        _15075 = _14965.xyz;\n    }\n    float3 _15088 = _14943.xxx;\n    s.albedo = lerp(s.albedo, _15075, _15088);\n    s.normal = normalize(lerp(s.normal, normalize(((_14712 * _15050.x) + (_14644.xyz * _15050.y)) + (_14716 * _15050.z)), _15088));\n    s.roughness = lerp(s.roughness, _14982.z, _14943);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2218 = rect.zw - rect.xy;\n    float2 _2222 = _2218 * atlas;\n    float2 _2226 = ddx * _2222;\n    float2 _2230 = ddy * _2222;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2218), clamp(0.5f * log2(max(max(dot(_2226, _2226), dot(_2230, _2230)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2263 = _859_fa_counts.y < 0.5f;\n    bool _2270;\n    if (!_2263)\n    {\n        _2270 = _859_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2270 = _2263;\n    }\n    if (_2270)\n    {\n        return;\n    }\n    float3 _2276 = ddx(world_pos);\n    float3 _2279 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2283 = fa_cluster_texel(param);\n    int _2287 = int(_2283.w);\n    if (_2287 < 1)\n    {\n        return;\n    }\n    int _2297 = int(_859_fa_counts.y + 0.5f);\n    int param_1 = _2297;\n    float4 _2301 = fa_light_texel(param_1);\n    float2 _2304 = _2301.yz;\n    int _2308 = int(_2301.w);\n    int param_2 = _2297 + 1;\n    float4 _2313 = fa_light_texel(param_2);\n    float _2314 = _2313.x;\n    int _2320 = int(_859_fa_counts.w + 0.5f) - 1;\n    int _2324 = int(_2283.z);\n    float3 _2589;\n    for (int k = 0; k < _2287; k++)\n    {\n        int _2337 = _2324 + k;\n        int param_3 = _2308 + (_2337 >> 2);\n        int _2354 = (_2297 + 2) + (int(fa_light_texel(param_3)[_2337 & 3]) * 7);\n        int param_4 = _2354 + 6;\n        float4 _2359 = fa_light_texel(param_4);\n        if (((int(_2359.w + 0.5f) >> _2320) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2354;\n        float4 _2374 = fa_light_texel(param_5);\n        int param_6 = _2354 + 1;\n        float4 _2379 = fa_light_texel(param_6);\n        int param_7 = _2354 + 2;\n        float4 _2384 = fa_light_texel(param_7);\n        float3 _2387 = _2374.xyz;\n        float _2392 = dot(_2387, world_pos) + _2374.w;\n        float3 _2394 = _2379.xyz;\n        float _2399 = dot(_2394, world_pos) + _2379.w;\n        float3 _2401 = _2384.xyz;\n        float _2406 = dot(_2401, world_pos) + _2384.w;\n        bool _2411 = abs(_2392) > 0.5f;\n        bool _2419;\n        if (!_2411)\n        {\n            _2419 = abs(_2399) > 0.5f;\n        }\n        else\n        {\n            _2419 = _2411;\n        }\n        bool _2427;\n        if (!_2419)\n        {\n            _2427 = abs(_2406) > 0.5f;\n        }\n        else\n        {\n            _2427 = _2419;\n        }\n        if (_2427)\n        {\n            continue;\n        }\n        float _2442 = clamp(dot(geo_normal, normalize(_2401)) * _2359.z, 0.0f, 1.0f);\n        if (_2442 <= 0.0f)\n        {\n            continue;\n        }\n        float _2462 = (clamp((0.5f - abs(_2406)) * 10.0f, 0.0f, 1.0f) * _2442) * _2359.x;\n        float2 _2470 = float2(_2392 + 0.5f, 0.5f - _2399);\n        float2 _2480 = float2(dot(_2387, _2276), dot(_2394, _2276));\n        float2 _2490 = float2(dot(_2387, _2279), dot(_2394, _2279));\n        int param_8 = _2354 + 5;\n        float4 _2495 = fa_light_texel(param_8);\n        int param_9 = _2354 + 3;\n        float4 _2500 = fa_light_texel(param_9);\n        int param_10 = _2354 + 4;\n        float4 _2505 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2495.xyz;\n        bool _2515 = _2500.z > _2500.x;\n        if (_2515)\n        {\n            float4 param_11 = _2500;\n            float2 param_12 = _2470;\n            float2 param_13 = _2304;\n            float2 param_14 = _2480;\n            float2 param_15 = _2490;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2314 > 0.5f) && (_2314 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2541 = fa_dc_to_linear(param_16);\n                float4 _16769 = tx;\n                _16769.x = _2541.x;\n                _16769.y = _2541.y;\n                _16769.z = _2541.z;\n                tx = _16769;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2462 * tex_a) * _2495.w, 0.0f, 1.0f).xxx);\n        if (_2505.z > _2505.x)\n        {\n            float4 param_17 = _2505;\n            float2 param_18 = _2470;\n            float2 param_19 = _2304;\n            float2 param_20 = _2480;\n            float2 param_21 = _2490;\n            float4 _2585 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2314 > 1.5f)\n            {\n                float3 param_22 = _2585.xyz;\n                float3 _2595 = fa_dc_to_srgb(param_22);\n                _2589 = _2595;\n            }\n            else\n            {\n                _2589 = _2585.xyz;\n            }\n            float3 _2604 = (_2589 * 2.0f) - 1.0f.xxx;\n            float2 _2609 = _2604.xy * _2359.y;\n            float3 _2631 = (normalize(_2387) * _2609.x) + (normalize(_2394) * _2609.y);\n            float3 _2634 = normalize(normal);\n            normal = normalize(lerp(_2634, normalize((_2634 * max(_2604.z, 0.0500000007450580596923828125f)) + (_2631 - (_2634 * dot(_2634, _2631)))), clamp(_2462 * (_2515 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11887 = ix < org.x;\n    bool _11896;\n    if (!_11887)\n    {\n        _11896 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11896 = _11887;\n    }\n    bool _11904;\n    if (!_11896)\n    {\n        _11904 = iz < org.y;\n    }\n    else\n    {\n        _11904 = _11896;\n    }\n    bool _11913;\n    if (!_11904)\n    {\n        _11913 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11913 = _11904;\n    }\n    if (_11913)\n    {\n        return 0.0f;\n    }\n    int _11923 = ((ix & 31) * 32) + (iz & 31);\n    int _11928 = base + (_11923 >> 2);\n    float4 _11939 = fa_light_tex.Load(int3(int2(_11928 & 1023, _11928 >> 10), 0));\n    int _11942 = _11923 & 3;\n    float _11946;\n    if (_11942 == 0)\n    {\n        _11946 = _11939.x;\n    }\n    else\n    {\n        float _11954;\n        if (_11942 == 1)\n        {\n            _11954 = _11939.y;\n        }\n        else\n        {\n            float _11962;\n            if (_11942 == 2)\n            {\n                _11962 = _11939.z;\n            }\n            else\n            {\n                _11962 = _11939.w;\n            }\n            _11954 = _11962;\n        }\n        _11946 = _11954;\n    }\n    return float(y < (_11946 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_859_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11992 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11997 = _11992.xz - 0.5f.xx;\n    float2 _12000 = floor(_11997);\n    float2 _12004 = _11997 - _12000;\n    int _12008 = int(_12000.x);\n    int _12012 = int(_12000.y);\n    int _12016 = int(_859_fa_weather3.x);\n    int2 _12024 = int2(int(_859_fa_weather3.y), int(_859_fa_weather3.z));\n    int param = _12008;\n    int param_1 = _12012;\n    float _12032 = _11992.y;\n    float param_2 = _12032;\n    int param_3 = _12016;\n    int2 param_4 = _12024;\n    int _12040 = _12008 + 1;\n    int param_5 = _12040;\n    int param_6 = _12012;\n    float param_7 = _12032;\n    int param_8 = _12016;\n    int2 param_9 = _12024;\n    int _12054 = _12012 + 1;\n    int param_10 = _12008;\n    int param_11 = _12054;\n    float param_12 = _12032;\n    int param_13 = _12016;\n    int2 param_14 = _12024;\n    int param_15 = _12040;\n    int param_16 = _12054;\n    float param_17 = _12032;\n    int param_18 = _12016;\n    int2 param_19 = _12024;\n    float _12084 = _12004.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12084), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12084), _12004.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _859_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11674 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11684 = _11674 + dot(_11674, _11674.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11684.x + _11684.y) * _11684.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11698 = floor(p);\n    float2 _11701 = frac(p);\n    float2 _11709 = (_11701 * _11701) * (3.0f.xx - (_11701 * 2.0f));\n    float2 _11714 = mod(_11698, period.xx);\n    float2 _11721 = mod(_11698 + 1.0f.xx, period.xx);\n    float2 param = _11714;\n    float2 param_1 = float2(_11721.x, _11714.y);\n    float _11733 = _11709.x;\n    float2 param_2 = float2(_11714.x, _11721.y);\n    float2 param_3 = _11721;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11733), lerp(fa_hash21(param_2), fa_hash21(param_3), _11733), _11709.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11776 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11776 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11784 = xz * 3.0f;\n    float2 _11790 = mod(floor(_11784), 3840.0f.xx);\n    float2 param = _11790 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11808 = frac(_11784) - 0.5f.xx;\n    float2 param_1 = _11790 + 3.0f.xx;\n    float2 param_2 = _11790 + 29.0f.xx;\n    float2 _11826 = _11808 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11790 + 17.0f.xx;\n    float _11838 = frac((_859_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11841 = length(_11826);\n    float _11846 = _11841 - (_11838 * 0.3499999940395355224609375f);\n    return (_11826 / max(_11841, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11846 * 70.0f) * (((1.0f - _11838) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11846)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11808.x), abs(_11808.y))))) * _11776);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12100 = clamp(_859_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12100;\n    float _12104 = clamp(_859_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12104;\n    float _12108 = clamp(_859_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12108;\n    if (((_12100 <= 0.0f) && (_12104 <= 0.0f)) && (_12108 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12126 = 1.0f - fa_shelter(param);\n    float _12128 = wet;\n    float _12129 = _12128 * _12126;\n    wet = _12129;\n    float _12131 = snow;\n    float _12132 = _12131 * _12126;\n    snow = _12132;\n    float _12134 = pud;\n    float _12135 = _12134 * _12126;\n    pud = _12135;\n    if (((_12129 <= 0.0f) && (_12132 <= 0.0f)) && (_12135 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12150 = s.normal;\n    float _12154 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12150).y);\n    float _12157 = s.metallic;\n    float _12159 = 1.0f - clamp(_12157, 0.0f, 1.0f);\n    float _12163 = 1.0f - _12154;\n    float _12164 = wet * _12163;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12164) * _12159));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12164);\n    float _12187 = (0.300000011920928955078125f * _12164) * _12159;\n    if (_12187 > s.clearcoat)\n    {\n        s.clearcoat = _12187;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12200;\n    if (pud > 0.0f)\n    {\n        _12200 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12200 = 0.0f;\n    }\n    if (_12200 > 0.0f)\n    {\n        float2 _12218 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12218 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12218 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12251 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12200) * _12163;\n        if (_12251 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12251.xxx);\n            float _12266 = clamp(_859_fa_weather2.x, 0.0f, 1.0f);\n            if (_12266 > 0.0f)\n            {\n                float2 param_5 = _12218;\n                float param_6 = _12266;\n                float param_7 = fa_footprint;\n                float2 _12278 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12278.x, 0.0f, _12278.y) * _12251);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12251));\n            s.metallic *= (1.0f - _12251);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12251);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12251);\n            s.clearcoat = max(s.clearcoat, _12251);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_859_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12154 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12163;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12154);\n    s.clearcoat *= _12163;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _10682_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _865;\n    if (gl_FragCoord.x >= _859_fa_stereo_px.x)\n    {\n        _865 = _859_fa_stereo_px.x;\n    }\n    else\n    {\n        _865 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_865, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_859_fa_gi.w != 0.0f)\n    {\n        float _893 = fa_dither_noise();\n        bool _896;\n        if (_859_fa_gi.w > 0.0f)\n        {\n            _896 = _893 >= _859_fa_gi.w;\n        }\n        else\n        {\n            _896 = _893 < (-_859_fa_gi.w);\n        }\n        if (_896)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12979 = float(3 << rootLevel);\n    float span = _12979;\n    float3 _12985 = floor(rel / _12979.xxx);\n    bool _12988 = any(bool3(_12985.x < 0.0f.xxx.x, _12985.y < 0.0f.xxx.y, _12985.z < 0.0f.xxx.z));\n    bool _12996;\n    if (!_12988)\n    {\n        _12996 = any(bool3(_12985.x >= dims.x, _12985.y >= dims.y, _12985.z >= dims.z));\n    }\n    else\n    {\n        _12996 = _12988;\n    }\n    if (_12996)\n    {\n        return 0;\n    }\n    int _13016 = int((_12985.x + (dims.x * (_12985.y + (dims.y * _12985.z)))) + 0.5f);\n    int param = base + (_13016 / 4);\n    int code = int(fa_light_texel(param)[_13016 & 3]);\n    float3 org = _12985 * span;\n    int _13034 = rootLevel + 2;\n    for (int k = 0; (k < _13034) && (code > 0); k++)\n    {\n        float _13047 = span;\n        float _13048 = _13047 * 0.5f;\n        span = _13048;\n        float3 _13050 = org;\n        float3 _13055 = step(_13050 + _13048.xxx, rel);\n        org = _13050 + (_13055 * _13048);\n        int _13073 = int(((_13055.x + (2.0f * _13055.y)) + (4.0f * _13055.z)) + 0.5f);\n        int param_1 = (base + code) + (_13073 / 4);\n        code = int(fa_light_texel(param_1)[_13073 & 3]);\n    }\n    int _13090;\n    if (code < 0)\n    {\n        _13090 = -code;\n    }\n    else\n    {\n        _13090 = 0;\n    }\n    return _13090;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6178_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6178_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6139 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6142 = _6139.x;\n    float _6144 = _6139.z;\n    float2 e = float2(_6142, _6144);\n    if (_6139.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6144)) * ((_6142 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6142)) * ((_6144 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13105 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13113 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13121 = fa_light_texel(param_2);\n    float _13125 = max(_13105.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13133 = (fa_world_pos - _13105.xyz) / _13125.xxx;\n    int _13140 = region + int(_13121.x + 0.5f);\n    int param_3 = _13140;\n    float3 param_4 = _13133;\n    float3 param_5 = _13113.xyz;\n    int param_6 = int(_13113.w + 0.5f);\n    int _13154 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13154 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13168 = _13133 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13172 = _13140 + _13154;\n    int param_7 = _13172;\n    float4 _13174 = fa_light_texel(param_7);\n    bool _13178 = _13174.x < 0.0f;\n    int _13181;\n    if (_13178)\n    {\n        _13181 = min(int(_13174.y + 0.5f), 8);\n    }\n    else\n    {\n        _13181 = 1;\n    }\n    float _13195 = 0.3257350027561187744140625f * n.y;\n    float _13199 = 0.3257350027561187744140625f * n.z;\n    float _13203 = 0.3257350027561187744140625f * n.x;\n    float _13210 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13217 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13226 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13233 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13246 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13256 = 8 + int(_13121.w);\n    int _13268;\n    float _13424;\n    float _13437;\n    float _13451;\n    for (int i = 0; i < _13181; i++)\n    {\n        if (_13178)\n        {\n            int param_8 = (_13172 + 1) + (i / 4);\n            _13268 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13268 = _13154;\n        }\n        float4 brick = _13174;\n        if (_13178)\n        {\n            int param_9 = _13140 + _13268;\n            brick = fa_light_texel(param_9);\n        }\n        int _13301 = int(brick.x + 0.5f);\n        int _13304 = _13301 & 15;\n        float _13308 = float(1 << _13304);\n        bool _13311 = !_13178;\n        bool _13317;\n        if (_13311)\n        {\n            _13317 = (_13301 & 16) != 0;\n        }\n        else\n        {\n            _13317 = _13311;\n        }\n        bool _13321 = (_13301 & 32) != 0;\n        float3 spot = _13133;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13178)\n        {\n            float3 _13330 = spot;\n            float3 _13339 = clamp(_13330, brick.yzw, brick.yzw + (3.0f * _13308).xxx);\n            float _13346 = 1.0f - (length(_13330 - _13339) / _13308);\n            within = _13346;\n            spot = _13339;\n            if (!(_13346 > 0.0f))\n            {\n                continue;\n            }\n            float _13356 = 1.0f - within;\n            pull = within / max(_13356 * _13356, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13125 * _13308;\n            info.x = float(_13304);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13383 = (spot - brick.yzw) / _13308.xxx;\n        float3 _13386 = floor(_13383);\n        float3 _13387 = clamp(_13386, 0.0f.xxx, 2.0f.xxx);\n        float3 _13392 = clamp(_13383 - _13387, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13256; k++)\n        {\n            float _13410 = float(k & 1);\n            float _13414 = float((k >> 1) & 1);\n            float _13418 = float((k >> 2) & 1);\n            if (_13410 > 0.5f)\n            {\n                _13424 = _13392.x;\n            }\n            else\n            {\n                _13424 = 1.0f - _13392.x;\n            }\n            if (_13414 > 0.5f)\n            {\n                _13437 = _13392.y;\n            }\n            else\n            {\n                _13437 = 1.0f - _13392.y;\n            }\n            if (_13418 > 0.5f)\n            {\n                _13451 = _13392.z;\n            }\n            else\n            {\n                _13451 = 1.0f - _13392.z;\n            }\n            float w = (_13424 * _13437) * _13451;\n            float3 _13465 = _13387 + float3(_13410, _13414, _13418);\n            int _13478 = int(((_13465.x + (4.0f * _13465.y)) + (16.0f * _13465.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13140 + _13268) + 1) + (_13478 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13498 = int(blocks[_13478 & 3]);\n            if (_13498 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13498 < 0))\n            {\n                continue;\n            }\n            float2 _13525 = float2(float(_13498 % 102) * 10.0f, 1024.0f + (float(_13498 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13321)\n            {\n                float2 param_11 = _13525 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13548 = ((_13168 - (brick.yzw + (_13465 * _13308))) * _13125) - moved;\n            float _13551 = length(_13548);\n            if (_13551 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13560 = _13548 / _13551.xxx;\n                float _13567 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13560, n)) * 0.5f);\n                w *= (_13567 * _13567);\n                if (!_13317)\n                {\n                    float3 param_12 = _13560;\n                    float2 param_13 = (_13525 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13588 = fa_gi_fetch(param_13);\n                    float _13595 = min(_13551 / _13121.y, 1.0f);\n                    float _13598 = _13588.x;\n                    if (_13595 > _13598)\n                    {\n                        float _13611 = max(_13588.y - (_13598 * _13598), 0.0f);\n                        float _13616 = _13595 - _13598;\n                        float _13625 = _13611 / max(_13611 + (_13616 * _13616), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13625 * _13625) * _13625);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13525 + float2(0.5f, 10.5f);\n            float4 _13645 = fa_gi_fetch(param_14);\n            float2 param_15 = _13525 + float2(1.5f, 10.5f);\n            float4 _13650 = fa_gi_fetch(param_15);\n            float2 param_16 = _13525 + float2(2.5f, 10.5f);\n            float4 _13655 = fa_gi_fetch(param_16);\n            float2 param_17 = _13525 + float2(3.5f, 10.5f);\n            float4 _13660 = fa_gi_fetch(param_17);\n            float2 param_18 = _13525 + float2(4.5f, 10.5f);\n            float4 _13665 = fa_gi_fetch(param_18);\n            float2 param_19 = _13525 + float2(5.5f, 10.5f);\n            float4 _13670 = fa_gi_fetch(param_19);\n            float2 param_20 = _13525 + float2(6.5f, 10.5f);\n            here += ((((((((((_13645.xyz * 0.2820948064327239990234375f) + (float3(_13645.w, _13650.xy) * _13195)) + (float3(_13650.zw, _13655.x) * _13199)) + (_13655.yzw * _13203)) + (_13660.xyz * _13210)) + (float3(_13660.w, _13665.xy) * _13217)) + (float3(_13665.zw, _13670.x) * _13226)) + (_13670.yzw * _13233)) + (fa_gi_fetch(param_20).xyz * _13246)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13761 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13761 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13761 / total));\n        weights += _13761;\n        if (_13311 || (_13761 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13386, 1.0f.xxx), 2.0f);\n        }\n        if (_13178 && (_13761 > strongest))\n        {\n            strongest = _13761;\n            spacing = _13125 * _13308;\n            info.x = float(_13304);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13121.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13835 = !moving;\n    bool _13842;\n    if (_13835)\n    {\n        _13842 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13842 = _13835;\n    }\n    if (_13842)\n    {\n        return;\n    }\n    float4 _13847 = slot;\n    float _13849 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13847;\n    spacing = _13849;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13858 = left * layer.w;\n    bool _13861 = !(left > 0.001000000047497451305389404296875f);\n    bool _13868;\n    if (!_13861)\n    {\n        _13868 = !(_13858 > 0.0f);\n    }\n    else\n    {\n        _13868 = _13861;\n    }\n    if (_13868)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13858);\n    left -= _13858;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13886 = int(_859_fa_pv.x + 0.5f);\n    int _13891 = int(_859_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13891) && (i < 8); i++)\n    {\n        int param = _13886;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13933 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13933;\n        if (!(_13933.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13891 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6959 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6967 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6970 = int(_6959);\n    int _6973 = int(_6967);\n    float _6983 = _6967 - float(_6973);\n    int _7037 = (_6970 * 9) + _6973;\n    int _7057 = ((_6970 + 1) * 9) + _6973;\n    return lerp(lerp(_7033[_7037], _7033[_7037 + 1], _6983), lerp(_7033[_7057], _7033[_7057 + 1], _6983), _6959 - float(_6970));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _16577 = false;\n    float _16578 = 1.0f;\n    float _16579 = 1.0f;\n    float _16580 = 1.0f;\n    float _16581 = 0.0f;\n    float _16582 = 0.0f;\n    float _16583 = 0.0f;\n    float _16584 = 0.0f;\n    float _16586 = 1.0f;\n    bool _16587 = false;\n    float3 _16588 = 0.0f.xxx;\n    float _16589 = 1.0f;\n    float _16590 = 1.0f;\n    float _16591 = 1.0f;\n    float _16592 = 0.0f;\n    float _16593 = 0.0f;\n    float3 _16594 = float3(1.0f, 0.0f, 0.0f);\n    float3 _16595 = float3(0.0f, 0.0f, 1.0f);\n    float _16596 = 1.0f;\n    float _16597 = 1.0f;\n    bool _16598 = false;\n    float _16599 = 0.0f;\n    float3 _16600 = float3(1.0f, 0.0f, 0.0f);\n    float _16601 = 0.0f;\n    float _16602 = 0.0f;\n    float3 _16603 = 1.0f.xxx;\n    float _16604 = 0.0f;\n    float _7116 = clamp(s.specular, 0.0f, 1.0f);\n    float _7120 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7125 = (_7116 != 1.0f) || (_7120 != 1.5f);\n    bool _7133;\n    if (!_7125)\n    {\n        _7133 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7133 = _7125;\n    }\n    if (_7133)\n    {\n        float _7141 = (_7120 - 1.0f) / (_7120 + 1.0f);\n        f0 = lerp(min((_7141 * _7141).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7116, s.albedo, metallic.xxx);\n        _16578 = lerp(_7116, 1.0f, metallic);\n        _16577 = true;\n    }\n    float _7168 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7168 > 0.0f)\n    {\n        float _7176 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _16581 = _7168;\n        _16582 = _7176;\n        float _7183 = _7176 * _7176;\n        _16583 = _7183;\n        _16584 = _7183 * _7183;\n        float _7195 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _16586 = _7195;\n        _16579 = 1.0f - (_7168 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7195, 0.0f, 1.0f), 5.0f))));\n        _16577 = true;\n    }\n    float3 _7214 = max(s.sheen_color, 0.0f.xxx);\n    float _7223 = max(_7214.x, max(_7214.y, _7214.z));\n    if (_7223 > 0.0f)\n    {\n        float _7231 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _16587 = true;\n        _16588 = _7214;\n        _16589 = _7231;\n        _16590 = _7231 * _7231;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7231;\n        float _7248 = fa_sheen_albedo(param, param_1);\n        _16592 = _7248;\n        _16591 = 1.0f - min(_7223 * _7248, 1.0f);\n        _16577 = true;\n    }\n    _16580 = _16579 * _16591;\n    float _7267 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7267 != 0.0f)\n    {\n        float3 _7282 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7282;\n        if (dot(_7282, _7282) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7294 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7294.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7294.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7294.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7298 = t;\n        float3 _7299 = normalize(_7298);\n        t = _7299;\n        float3 _7324 = normalize((_7299 * cos(s.anisotropy_rotation)) + ((cross(n, _7299) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _16594 = _7324;\n        _16595 = cross(n, _7324);\n        float _7334 = roughness * roughness;\n        float _7340 = lerp(_7334, 1.0f, _7267 * _7267);\n        bool _7342 = _7267 > 0.0f;\n        _16596 = _7342 ? _7340 : _7334;\n        _16597 = _7342 ? _7334 : _7340;\n        _16593 = _7267;\n        _16577 = true;\n    }\n    float _7359 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7359 > 0.0f)\n    {\n        float3 _7374 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7374;\n        if (dot(_7374, _7374) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7385 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7385.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7385.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7385.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7389 = t_1;\n        float3 _7390 = normalize(_7389);\n        t_1 = _7390;\n        float3 _7399 = cross(n, _7390) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _16600 = normalize((t_1 * s.hair_flow.x) + (_7399 * s.hair_flow.y));\n        }\n        else\n        {\n            _16600 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7399 * sin(s.anisotropy_rotation)));\n        }\n        _16598 = true;\n        _16599 = _7359;\n        _16601 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _16602 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _16603 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _16604 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7359;\n        _16577 = true;\n    }\n    FaLayers _16633 = { _16577, _16578, _16579, _16580, _16581, _16582, _16583, _16584, i.world_normal, _16586, _16587, _16588, _16589, _16590, _16591, _16592, _16593, _16594, _16595, _16596, _16597, _16598, _16599, _16600, _16601, _16602, _16603, _16604 };\n    return _16633;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_859_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6119 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6119;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_859_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6771 = (1.0f - _859_fa_rpa_tile.w) - _859_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6776 = _859_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6771 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6776)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _859_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6771;\n            }\n        }\n        else\n        {\n            amb = _859_fa_ambient.xyz * _6771;\n        }\n    }\n    bool _6826 = _859_fa_rpa_tile.w > 0.0f;\n    if (_6826)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _859_fa_rpa_tile.xy;\n            float param_4 = _859_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _859_fa_rpa_tile.w);\n        }\n    }\n    bool _6857 = _859_fa_rpb_tile.w > 0.0f;\n    if (_6857)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _859_fa_rpb_tile.xy;\n            float param_7 = _859_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _859_fa_rpb_tile.w);\n        }\n    }\n    if ((_6776 || _6826) || _6857)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12366 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12371 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12376 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12381 = fa_light_texel(param_3);\n    bool _12384 = _12381.z < 0.5f;\n    bool _12392;\n    if (!_12384)\n    {\n        _12392 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12392 = _12384;\n    }\n    if (_12392)\n    {\n        return 0.0f.xxx;\n    }\n    float _12399 = max(_12366.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12402 = _12371.xyz;\n    float3 _12406 = _12366.xyz;\n    float3 _12410 = (fa_world_pos - _12406) / _12399.xxx;\n    float3 _12419 = min(_12410 + 0.5f.xxx, (_12402 - 0.5f.xxx) - _12410);\n    float _12428 = min(_12419.x, min(_12419.y, _12419.z));\n    if (!(_12428 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12443 = _12402 - 1.0f.xxx;\n    float3 _12444 = clamp(_12410, 0.0f.xxx, _12443);\n    float3 _12452 = min(floor(_12444), max(_12402 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12456 = _12444 - _12452;\n    float3 _12467 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12399));\n    int _12472 = int(_12376.y + 0.5f);\n    float _12477 = 0.3257350027561187744140625f * n.y;\n    float _12481 = 0.3257350027561187744140625f * n.z;\n    float _12485 = 0.3257350027561187744140625f * n.x;\n    float _12492 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12499 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12508 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12515 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12528 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12535 = 8 + int(_12381.w);\n    float _12562;\n    float _12575;\n    float _12589;\n    for (int k = 0; k < _12535; k++)\n    {\n        float _12548 = float(k & 1);\n        float _12552 = float((k >> 1) & 1);\n        float _12556 = float((k >> 2) & 1);\n        if (_12548 > 0.5f)\n        {\n            _12562 = _12456.x;\n        }\n        else\n        {\n            _12562 = 1.0f - _12456.x;\n        }\n        if (_12552 > 0.5f)\n        {\n            _12575 = _12456.y;\n        }\n        else\n        {\n            _12575 = 1.0f - _12456.y;\n        }\n        if (_12556 > 0.5f)\n        {\n            _12589 = _12456.z;\n        }\n        else\n        {\n            _12589 = 1.0f - _12456.z;\n        }\n        float _12599 = (_12562 * _12575) * _12589;\n        if (!(_12599 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12612 = min(_12452 + float3(_12548, _12552, _12556), _12443);\n        int _12632 = int(((_12376.x + _12612.x) + (_12371.x * (_12612.y + (_12371.y * _12612.z)))) + 0.5f);\n        float2 _12646 = float2(float(_12632 % _12472) * 10.0f, 1024.0f + (float(_12632 / _12472) * 11.0f));\n        float2 param_4 = _12646 + float2(9.5f, 10.5f);\n        float4 _12654 = fa_gi_fetch(param_4);\n        bool _12657 = _12654.y < 0.5f;\n        bool _12666;\n        if (!_12657)\n        {\n            _12666 = _12654.x > _12381.y;\n        }\n        else\n        {\n            _12666 = _12657;\n        }\n        if (_12666)\n        {\n            continue;\n        }\n        float3 _12678 = _12467 - (_12406 + (_12612 * _12399));\n        float _12681 = length(_12678);\n        float3 _12687 = _12678 / max(_12681, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12697 = max(9.9999997473787516355514526367188e-05f, (dot(-_12687, n) + 1.0f) * 0.5f);\n        float w = _12599 * (_12697 * _12697);\n        float3 param_5 = _12687;\n        float2 param_6 = (_12646 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12716 = fa_gi_fetch(param_6);\n        float _12723 = _12681 / max(_12376.z, 9.9999997473787516355514526367188e-05f);\n        float _12726 = _12716.x;\n        if (_12723 > _12726)\n        {\n            float _12739 = max(_12716.y - (_12726 * _12726), 0.0f);\n            float _12744 = _12723 - _12726;\n            float _12753 = _12739 / max(_12739 + (_12744 * _12744), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12753 * _12753) * _12753);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12646 + float2(0.5f, 10.5f);\n        float2 param_8 = _12646 + float2(1.5f, 10.5f);\n        float2 param_9 = _12646 + float2(2.5f, 10.5f);\n        float2 param_10 = _12646 + float2(3.5f, 10.5f);\n        float2 param_11 = _12646 + float2(4.5f, 10.5f);\n        float2 param_12 = _12646 + float2(5.5f, 10.5f);\n        float2 param_13 = _12646 + float2(6.5f, 10.5f);\n        float2 param_14 = _12646 + float2(7.5f, 10.5f);\n        float2 param_15 = _12646 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12477)) + (fa_gi_fetch(param_9).xyz * _12481)) + (fa_gi_fetch(param_10).xyz * _12485)) + (fa_gi_fetch(param_11).xyz * _12492)) + (fa_gi_fetch(param_12).xyz * _12499)) + (fa_gi_fetch(param_13).xyz * _12508)) + (fa_gi_fetch(param_14).xyz * _12515)) + (fa_gi_fetch(param_15).xyz * _12528)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12428 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12876;\n    if (_859_fa_gi.z > 0.5f)\n    {\n        _12876 = _12381.x;\n    }\n    else\n    {\n        _12876 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12376.w * _12876);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12896 = _859_fa_stereo_px.x > 0.0f;\n    bool _12904;\n    if (_12896)\n    {\n        _12904 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n    }\n    else\n    {\n        _12904 = _12896;\n    }\n    float4 _12905;\n    if (_12904)\n    {\n        _12905 = _859_fa_camera_pos_r;\n    }\n    else\n    {\n        _12905 = _859_fa_camera_pos;\n    }\n    float3 _12917 = normalize(_12905.xyz - fa_world_pos);\n    int _12922 = int(_859_fa_gi.x + 0.5f);\n    int _12927 = int(_859_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12927) && (k < 8); k++)\n    {\n        int param = _12922 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12917;\n        float3 _12952 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12957 = param_3 * left;\n        acc += (_12952 * _12957);\n        left -= _12957;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14270 = 1.0f - fa_pv_cover;\n    float left = _14270;\n    if ((_859_fa_gi.y > 0.5f) && (_14270 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14285 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14285;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_859_fa_gi_px.x > 0.5f)\n    {\n        float4 _14326 = float4(fa_world_pos, 1.0f);\n        float2 _14345 = float2(dot(_859_fa_ct_vpx, _14326), dot(_859_fa_ct_vpy, _14326)) / max(dot(_859_fa_ct_vpw, _14326), 9.9999997473787516355514526367188e-05f).xx;\n        float _14354;\n        if (_859_fa_ct_a.y > 0.5f)\n        {\n            _14354 = (_14345.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14354 = 0.5f - (_14345.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14345.x * 0.5f) + 0.5f, _14354) * _859_fa_ct_a.zw), int2(0, 0), int2(_859_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_859_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _859_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_859_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_859_fa_cl_info.x) + int(_859_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_859_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8967;\n    if (fa_lm.z > 0.5f)\n    {\n        _8967 = 0.0f;\n    }\n    else\n    {\n        _8967 = (1.0f - clamp(_859_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8983 = _859_fa_gi_px.y > 0.5f;\n    if ((_8967 >= 1.0f) && (!_8983))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8998 = fa_light_texel(param_1);\n    bool _9013;\n    if (_8983)\n    {\n        _9013 = (int(_8998.y + 0.5f) & (int(_859_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9013 = _8983;\n    }\n    if (_9013)\n    {\n        return 0.0f;\n    }\n    bool _9018 = _8967 < 1.0f;\n    bool _9024;\n    if (_9018)\n    {\n        _9024 = _8998.w > 0.5f;\n    }\n    else\n    {\n        _9024 = _9018;\n    }\n    return _9024 ? _8967 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9286 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9292;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9292 = normalize(_9286);\n    }\n    else\n    {\n        _9292 = normalize(_9286 - world_pos);\n    }\n    float3 _9307;\n    if (dot(gn, _9292) < 0.0f)\n    {\n        _9307 = -gn;\n    }\n    else\n    {\n        _9307 = gn;\n    }\n    return _9307;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1101_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1101_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1220 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1233 = (c - (ru * hx)) - p;\n        float3 _1239 = ru * (2.0f * hx);\n        float _1245 = max(dot(_1239, _1239), 9.9999999392252902907785028219223e-09f);\n        float _1249 = dot(_1233, _1239);\n        float t = clamp((-_1249) / _1245, 0.0f, 1.0f);\n        if (_1220)\n        {\n            float _1264 = dot(r, _1239);\n            float _1270 = _1245 - (_1264 * _1264);\n            if (abs(_1270) > (9.9999997473787516355514526367188e-06f * _1245))\n            {\n                t = clamp(((dot(r, _1233) * _1264) - _1249) / _1270, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1233) + (_1239 * t);\n    }\n    float3 q = p;\n    float _1302 = dot(r, axis);\n    bool _1310;\n    if (_1220)\n    {\n        _1310 = abs(_1302) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1310 = _1220;\n    }\n    if (_1310)\n    {\n        float _1320 = dot(c - p, axis) / _1302;\n        if (_1320 > 0.0f)\n        {\n            q = p + (r * _1320);\n        }\n    }\n    float3 _1333 = q - c;\n    float2 xy = float2(dot(_1333, ru), dot(_1333, uu));\n    if (shape > 0.5f)\n    {\n        float _1348 = length(xy);\n        if (_1348 > hx)\n        {\n            xy *= (hx / _1348);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _913 = abs(d);\n    float _915 = _913.x;\n    float _917 = _913.y;\n    bool _918 = _915 >= _917;\n    bool _926;\n    if (_918)\n    {\n        _926 = _915 >= _913.z;\n    }\n    else\n    {\n        _926 = _918;\n    }\n    int _927;\n    if (_926)\n    {\n        _927 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _940;\n        if (_917 >= _913.z)\n        {\n            _940 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _940 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _927 = _940;\n    }\n    return _927;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1139 = dot(d, right);\n    float _1143 = dot(d, up);\n    float _1154;\n    if (((_1139 * _1139) + (_1143 * _1143)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1154 = atan2(_1143, _1139) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1154 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1154 - floor(_1154)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1386 = fa_light_base(param);\n    bool _1390 = _859_fa_ambient.w > 4.5f;\n    int param_1 = _1386;\n    float4 _1394 = fa_light_texel(param_1);\n    int param_2 = _1386 + 1;\n    float4 _1399 = fa_light_texel(param_2);\n    float _1402 = _1399.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1412 = _1390 && (_1402 > 2.5f);\n    fa_light_is_area = _1412;\n    bool _1414 = _1402 < 0.5f;\n    float3 l;\n    if (_1414)\n    {\n        l = normalize(_1394.xyz);\n        if (_1390)\n        {\n            int param_3 = _1386 + 6;\n            float4 _1428 = fa_light_texel(param_3);\n            if (_1428.z > 0.5f)\n            {\n                int param_4 = _1386 + 4;\n                float4 _1438 = fa_light_texel(param_4);\n                int param_5 = _1386 + 5;\n                float4 _1443 = fa_light_texel(param_5);\n                float2 param_6 = _1428.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1438.xyz) * _1438.w, (-dot(world_pos, _1443.xyz)) * _1443.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1473 = _1394.xyz;\n        float3 _1475 = _1473 - world_pos;\n        float3 to_light = _1475;\n        float _1478 = length(_1475);\n        float reach = _1478;\n        bool front = true;\n        if (_1412)\n        {\n            int param_8 = _1386 + 7;\n            reach = max(_1478 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1386 + 4;\n            float4 _1502 = fa_light_texel(param_9);\n            int param_10 = _1386 + 5;\n            float4 _1507 = fa_light_texel(param_10);\n            int param_11 = _1386 + 6;\n            float4 _1512 = fa_light_texel(param_11);\n            float _1513 = _1512.w;\n            int param_12 = _1386 + 2;\n            float3 _1520 = normalize(fa_light_texel(param_12).xyz);\n            bool _1522 = _1513 > 1.5f;\n            bool _1530;\n            if (!_1522)\n            {\n                _1530 = dot(_1520, to_light) < 0.0f;\n            }\n            else\n            {\n                _1530 = _1522;\n            }\n            front = _1530;\n            float3 r = 0.0f.xxx;\n            bool _1535 = _859_fa_stereo_px.x > 0.0f;\n            bool _1543;\n            if (_1535)\n            {\n                _1543 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n            }\n            else\n            {\n                _1543 = _1535;\n            }\n            float4 _1544;\n            if (_1543)\n            {\n                _1544 = _859_fa_camera_pos_r;\n            }\n            else\n            {\n                _1544 = _859_fa_camera_pos;\n            }\n            float3 _1557 = _1544.xyz - world_pos;\n            bool _1561 = dot(n, n) > 0.5f;\n            bool _1569;\n            if (_1561)\n            {\n                _1569 = dot(_1557, _1557) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1569 = _1561;\n            }\n            if (_1569)\n            {\n                r = reflect(-normalize(_1557), normalize(n));\n            }\n            float3 param_13 = _1473;\n            float3 param_14 = _1520;\n            float3 param_15 = _1502.xyz;\n            float3 param_16 = _1507.xyz;\n            float param_17 = _1502.w;\n            float param_18 = _1507.w;\n            float param_19 = _1513;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1605 = length(to_light);\n        dist = _1605;\n        l = to_light / max(_1605, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1619 = reach / max(_1394.w, 0.001000000047497451305389404296875f);\n        float _1625 = clamp(1.0f - (_1619 * _1619), 0.0f, 1.0f);\n        float _1627;\n        if (front)\n        {\n            _1627 = _1625 * _1625;\n        }\n        else\n        {\n            _1627 = 0.0f;\n        }\n        atten = _1627;\n        bool _1638 = _1402 < 2.5f;\n        if ((_1402 > 1.5f) && _1638)\n        {\n            int param_22 = _1386 + 2;\n            float4 _1646 = fa_light_texel(param_22);\n            float _1656 = _1646.w;\n            int param_23 = _1386 + 3;\n            float4 _1661 = fa_light_texel(param_23);\n            float _1662 = _1661.x;\n            float cos_inner = _1662;\n            if (_1662 > 1.5f)\n            {\n                cos_inner = lerp(_1656, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1656, cos_inner, dot(-l, normalize(_1646.xyz)));\n        }\n        if (_1390 && (_1402 < 1.5f))\n        {\n            int param_24 = _1386 + 6;\n            float4 _1686 = fa_light_texel(param_24);\n            if (_1686.z > 0.5f)\n            {\n                float3 _1694 = -to_light;\n                int param_25 = _1386 + 4;\n                int param_26 = _1386 + 5;\n                float3 _1708 = fa_light_texel(param_25).xyz;\n                float3 _1712 = fa_light_texel(param_26).xyz;\n                float3 _1721 = float3(dot(_1694, _1708), dot(_1694, _1712), dot(_1694, cross(_1708, _1712)));\n                float3 param_27 = _1721;\n                int _1725 = fa_cube_face(param_27);\n                int param_28 = _1725;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1752 = float2(dot(_1721, cross(param_29, param_30)), dot(_1721, param_30)) / max(dot(_1721, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1756 = _1725 / 3;\n                float2 param_31 = _1686.xy + (float2(float(_1725 - (_1756 * 3)), float(_1756)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1752.x), 0.5f - (0.5f * _1752.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1386 + 7;\n            float4 _1786 = fa_light_texel(param_33);\n            if (_1786.z > 0.5f)\n            {\n                int param_34 = _1386 + 2;\n                int param_35 = _1386 + 4;\n                int param_36 = _1386 + 5;\n                float2 param_37 = _1786.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1390 && _1638)\n            {\n                int param_42 = _1386 + 6;\n                float4 _1833 = fa_light_texel(param_42);\n                int param_43 = _1386 + 7;\n                float4 _1838 = fa_light_texel(param_43);\n                bool _1841 = _1833.z > 0.5f;\n                bool _1848;\n                if (!_1841)\n                {\n                    _1848 = _1838.z > 0.5f;\n                }\n                else\n                {\n                    _1848 = _1841;\n                }\n                if (_1848)\n                {\n                    int param_44 = _1386 + 2;\n                    float4 _1855 = fa_light_texel(param_44);\n                    float3 _1859 = normalize(_1855.xyz);\n                    int param_45 = _1386 + 4;\n                    float4 _1864 = fa_light_texel(param_45);\n                    int param_46 = _1386 + 5;\n                    float4 _1869 = fa_light_texel(param_46);\n                    if (_1841)\n                    {\n                        float3 _1877 = -to_light;\n                        float _1884 = _1855.w;\n                        float _1900 = 0.5f / max(dot(_1877, _1859) * (sqrt(max(1.0f - (_1884 * _1884), 0.0f)) / max(_1884, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1833.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1877, _1864.xyz) * _1900), 0.5f - (dot(_1877, _1869.xyz) * _1900));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1838.z > 0.5f)\n                    {\n                        float2 param_49 = _1838.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1859;\n                        float3 param_52 = _1864.xyz;\n                        float3 param_53 = _1869.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16565 = _1399.xyz * atten;\n    if (_1390)\n    {\n        _16565 *= fa_light_tint;\n    }\n    int _1969;\n    if (_1414)\n    {\n        _1969 = 0;\n    }\n    else\n    {\n        _1969 = ((_1402 > 1.5f) && (_1402 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _16576 = { l, _16565, atten, 1.0f, dist, _1969 };\n    return _16576;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2709;\n    if (i == 0)\n    {\n        _2709 = _2721_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2727;\n        if (i == 1)\n        {\n            _2727 = _2721_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2735;\n            if (i == 2)\n            {\n                _2735 = _2721_fa_shadow_split.z;\n            }\n            else\n            {\n                _2735 = _2721_fa_shadow_split.w;\n            }\n            _2727 = _2735;\n        }\n        _2709 = _2727;\n    }\n    return _2709;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2721_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3177 = fa_vsm_texel(param);\n    int _3180 = entry & 3;\n    float _3183;\n    if (_3180 == 0)\n    {\n        _3183 = _3177.x;\n    }\n    else\n    {\n        float _3191;\n        if (_3180 == 1)\n        {\n            _3191 = _3177.y;\n        }\n        else\n        {\n            float _3199;\n            if (_3180 == 2)\n            {\n                _3199 = _3177.z;\n            }\n            else\n            {\n                _3199 = _3177.w;\n            }\n            _3191 = _3199;\n        }\n        _3183 = _3191;\n    }\n    return _3183;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3226 = 0.125f * exp2(float(level));\n    float _3232 = exp2(float(got - level));\n    float _3255 = _3226 * _3232;\n    return float4(_2721_fa_vsm_win[got].xy + (floor((page + floor(((_2721_fa_vsm_win[level].xy - _2721_fa_vsm_win[got].xy) / _3226.xx) + 0.5f.xx)) / _3232.xx) * _3255), _3255, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3274 = 0.125f * exp2(float(level));\n    float2 _3283 = floor((at - _2721_fa_vsm_win[level].xy) / _3274.xx);\n    float _3285 = _3283.x;\n    bool _3286 = _3285 < 0.0f;\n    bool _3293;\n    if (!_3286)\n    {\n        _3293 = _3283.y < 0.0f;\n    }\n    else\n    {\n        _3293 = _3286;\n    }\n    bool _3300;\n    if (!_3293)\n    {\n        _3300 = _3285 >= 64.0f;\n    }\n    else\n    {\n        _3300 = _3293;\n    }\n    bool _3307;\n    if (!_3300)\n    {\n        _3307 = _3283.y >= 64.0f;\n    }\n    else\n    {\n        _3307 = _3300;\n    }\n    if (_3307)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3323 = (int2(_2721_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3283)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3323.y * 64) + _3323.x;\n    float _3335 = fa_vsm_entry(param, param_1);\n    if (_3335 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3347 = (int(_3335 + 0.5f) >> 14) & 15;\n    if (_3347 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3347;\n        float2 param_4 = _3283;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3335);\n    }\n    return float4(_2721_fa_vsm_win[level].xy + (_3283 * _3274), _3274, _3335);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3384 = int(found.w + 0.5f);\n    int _3392 = (_3384 & 16383) - 1;\n    int _3398 = int(_2721_fa_vsm_az.w + 0.5f);\n    float _3402 = found.z * 0.0078125f;\n    float _3407;\n    if (_2721_fa_shadow_bias.y > 0.0f)\n    {\n        _3407 = _2721_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3407 = found.z * 0.01171875f;\n    }\n    float _3420 = _3407 * b.z;\n    int _3446 = _3392 / _3398;\n    float2 _3457 = float2(float(_3392 - (_3446 * _3398)), float(_3446)) * 136.0f;\n    uv = ((_3457 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3420)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2721_fa_vsm_atlas.xy;\n    rect = float4((_3457 + 0.5f.xx) / _2721_fa_vsm_atlas.xy, (_3457 + 135.5f.xx) / _2721_fa_vsm_atlas.xy);\n    float _3491 = max(_2721_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3496;\n    if (_2721_fa_shadow_bias.x > 0.0f)\n    {\n        _3496 = _2721_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3496 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3420)) - _2721_fa_vsm_ax.w) * _2721_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3496 * (1.0f + (0.5f * b.w))) / _3491), _3402, _3491, ((_3402 * min(b.w, 3.0f)) * 0.5f) / _3491);\n    fa_vsm_fresh = float(_3384 >> 18);\n    return (_3384 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3024 = max(_2721_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3029 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3035 = sqrt(1.0f - (_3029 * _3029));\n    float _3043 = min(_3035 / max(_3029, 0.20000000298023223876953125f), 4.0f);\n    float _3048;\n    if (_2721_fa_shadow_bias.y > 0.0f)\n    {\n        _3048 = _2721_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3048 = 1.5f * _2721_fa_shadow_info[ci].x;\n    }\n    float4 _3073 = mul(float4(world + (n * (_3048 * _3035)), 1.0f), _2721_fa_shadow_mat[ci]);\n    rect = _2721_fa_shadow_rect[ci];\n    uv = _3073.xy;\n    z = 0.0f.xxxx;\n    float _3081 = _3073.x;\n    bool _3084 = _3081 < rect.x;\n    bool _3093;\n    if (!_3084)\n    {\n        _3093 = _3081 > rect.z;\n    }\n    else\n    {\n        _3093 = _3084;\n    }\n    bool _3102;\n    if (!_3093)\n    {\n        _3102 = _3073.y < rect.y;\n    }\n    else\n    {\n        _3102 = _3093;\n    }\n    bool _3111;\n    if (!_3102)\n    {\n        _3111 = _3073.y > rect.w;\n    }\n    else\n    {\n        _3111 = _3102;\n    }\n    bool _3118;\n    if (!_3111)\n    {\n        _3118 = _3073.z > 1.0f;\n    }\n    else\n    {\n        _3118 = _3111;\n    }\n    if (_3118)\n    {\n        return false;\n    }\n    float _3127;\n    if (_2721_fa_shadow_bias.x > 0.0f)\n    {\n        _3127 = _2721_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3127 = 1.5f * _2721_fa_shadow_info[ci].x;\n    }\n    z = float4(_3073.z - ((_3127 * (1.0f + (0.5f * _3043))) / _3024), _2721_fa_shadow_info[ci].x, _3024, ((_2721_fa_shadow_info[ci].x * min(_3043, 3.0f)) * 0.5f) / _3024);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2768 = fa_shadow_depth(param, param_1);\n    float _2772;\n    if (conv.x < 0.5f)\n    {\n        _2772 = _2768;\n    }\n    else\n    {\n        _2772 = (conv.y * conv.z) / (conv.z - (_2768 * (conv.z - conv.y)));\n    }\n    return _2772;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2673;\n    if (gl_FragCoord.x >= _859_fa_stereo_px.x)\n    {\n        _2673 = _859_fa_stereo_px.x;\n    }\n    else\n    {\n        _2673 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2673, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2818 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2824 = float2(cos(_2818), sin(_2818));\n    float2 dir = _2824;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2833;\n        if (k < 0.0f)\n        {\n            _2833 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2833 = k;\n        }\n        float _2855 = clamp((_2833 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2873 = sqrt((float(i) + 0.5f) * 0.0625f) * _2855;\n            float2 param_3 = uv + (dir * (_2721_fa_shadow_bias.zw * _2873));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2887 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2887 < (zr - (_2873 * plane)))\n            {\n                sum += _2887;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2915 = sum / cnt;\n        float _2925;\n        if (k < 0.0f)\n        {\n            _2925 = (-k) / max(_2915, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2925 = k;\n        }\n        fa_shadow_want = ((max(zr - _2915, 0.0f) * unit) * _2925) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2824;\n    }\n    float lit = 0.0f;\n    int _2959 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2959; i_1++)\n    {\n        float _2978 = sqrt((float(i_1) + 0.5f) / float(_2959)) * radius;\n        float2 param_7 = uv + (dir * (_2721_fa_shadow_bias.zw * _2978));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2978 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2959);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_859_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4480 = int(_2721_fa_shadow_cfg.x + 0.5f);\n    if (_4480 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4489 = _2721_fa_shadow_lcfg.y > 0.5f;\n    float _4499 = dot(world - _2721_fa_shadow_eye.xyz, _2721_fa_shadow_fwd.xyz);\n    float _4502;\n    if (_4489)\n    {\n        _4502 = _2721_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4480 - 1;\n        _4502 = fa_shadow_split_at(param);\n    }\n    if (_4499 > _4502)\n    {\n        return 1.0f;\n    }\n    int _4524 = int(_2721_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4489)\n    {\n        int _4541 = int(_2721_fa_vsm_sel.w + 0.5f);\n        float _4556 = log2(max(((_2721_fa_vsm_sel.x * _4499) + _2721_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2721_fa_vsm_sel.z;\n        int _4561 = clamp(int(floor(_4556)), 0, _4541);\n        own = _4561;\n        if (((_2721_fa_shadow_cfg.y > 0.0f) && (_4556 > 0.0f)) && (_4561 < _4541))\n        {\n            t = clamp((frac(_4556) - (1.0f - _2721_fa_shadow_cfg.y)) / _2721_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4586 = (_4524 == 2) && (own < _4541);\n        wide = _4586;\n        int _4588;\n        if (_4586)\n        {\n            _4588 = min((own + 2), _4541);\n        }\n        else\n        {\n            _4588 = own;\n        }\n        m = _4588;\n        end = _4541 + 1;\n        tries = _4541 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4604 = _4480 > 1;\n        bool _4611;\n        if (_4604)\n        {\n            _4611 = _4499 > _2721_fa_shadow_split.x;\n        }\n        else\n        {\n            _4611 = _4604;\n        }\n        if (_4611)\n        {\n            m = 1;\n        }\n        bool _4615 = _4480 > 2;\n        bool _4622;\n        if (_4615)\n        {\n            _4622 = _4499 > _2721_fa_shadow_split.y;\n        }\n        else\n        {\n            _4622 = _4615;\n        }\n        if (_4622)\n        {\n            m = 2;\n        }\n        bool _4626 = _4480 > 3;\n        bool _4633;\n        if (_4626)\n        {\n            _4633 = _4499 > _2721_fa_shadow_split.z;\n        }\n        else\n        {\n            _4633 = _4626;\n        }\n        if (_4633)\n        {\n            m = 3;\n        }\n        int _4637 = min(_4480, 4);\n        end = _4637;\n        tries = _4637;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4489)\n    {\n        pa = float4(dot(world, _2721_fa_vsm_ax.xyz), dot(world, _2721_fa_vsm_ay.xyz), dot(n, _2721_fa_vsm_ax.xyz), dot(n, _2721_fa_vsm_ay.xyz));\n        float _4673 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4679 = sqrt(1.0f - (_4673 * _4673));\n        pb = float4(dot(world, _2721_fa_vsm_az.xyz), dot(n, _2721_fa_vsm_az.xyz), _4679, min(_4679 / max(_4673, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4772;\n    int _4843;\n    float _4871;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4489)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4726 = fa_vsm_page_at(param_1, param_2);\n            float _4728 = _4726.w;\n            bool _4729 = _4728 >= 0.0f;\n            has = _4729;\n            none = (_4728 > (-1.5f)) && (!_4729);\n            if (_4729)\n            {\n                float4 param_3 = _4726;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4749 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4749;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4765 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4765;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4772 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4772 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4524;\n            float param_25 = _2721_fa_shadow_cfg.w;\n            float param_26 = _4772;\n            float _4814 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4814;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4843 = end;\n            }\n            else\n            {\n                _4843 = m + 1;\n            }\n            m = _4843;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4489)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2721_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4871 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4871 = _2721_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4890 = _2721_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4871, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4499 - (fa_shadow_split_at(param_29) - _4890)) / _4890, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4489)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4489)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4939 = max(_2721_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2721_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4499 - (_2721_fa_shadow_split.x - _4939)) / _4939, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4960;\n        if ((found + 1) < _4480)\n        {\n            _4960 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4960 = 1.0f;\n        }\n        s = lerp(s, _4960, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5134 = _859_fa_ct_b.y > 0.5f;\n    bool _5140;\n    if (_5134)\n    {\n        _5140 = _859_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5140 = _5134;\n    }\n    if (_5140)\n    {\n        float _5154 = dot(_859_fa_ct_fwd.xyz, fa_world_pos) + _859_fa_ct_fwd.w;\n        float4 _5162 = float4(fa_world_pos, 1.0f);\n        float _5168 = dot(_859_fa_ct_vpw, _5162);\n        if (_5168 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5187 = float2(dot(_859_fa_ct_vpx, _5162), dot(_859_fa_ct_vpy, _5162)) / _5168.xx;\n            float _5192 = (_5187.x * 0.5f) + 0.5f;\n            float _5196;\n            if (_859_fa_ct_a.y > 0.5f)\n            {\n                _5196 = (_5187.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5196 = 0.5f - (_5187.y * 0.5f);\n            }\n            bool _5212 = _5192 >= 0.0f;\n            bool _5218;\n            if (_5212)\n            {\n                _5218 = _5192 < 1.0f;\n            }\n            else\n            {\n                _5218 = _5212;\n            }\n            bool _5224;\n            if (_5218)\n            {\n                _5224 = _5196 >= 0.0f;\n            }\n            else\n            {\n                _5224 = _5218;\n            }\n            bool _5230;\n            if (_5224)\n            {\n                _5230 = _5196 < 1.0f;\n            }\n            else\n            {\n                _5230 = _5224;\n            }\n            if (_5230)\n            {\n                float4 _5254 = fa_screen_tex.Load(int3(clamp(int2(float2(_5192, _5196) * _859_fa_ct_a.zw), int2(0, 0), int2(_859_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5257 = _5254.w > 0.5f;\n                bool _5273;\n                if (_5257)\n                {\n                    _5273 = abs(_5154 - _5254.x) <= (((0.00200000009499490261077880859375f * _5154) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5273 = _5257;\n                }\n                if (_5273)\n                {\n                    rt_hit = true;\n                    rt_vis = _5254.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5282 = _859_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5282)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5295 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5295;\n    }\n    if (rt_hit)\n    {\n        float _5300;\n        if (_5282)\n        {\n            _5300 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5300 = rt_vis;\n        }\n        return _5300;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5318 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5325 = fa_screen_tex.Load(int3(_5318, 0));\n    bool _5328 = _5325.w > 0.5f;\n    bool _5338;\n    if (_5328)\n    {\n        _5338 = abs(d - _5325.x) <= tol;\n    }\n    else\n    {\n        _5338 = _5328;\n    }\n    if (_5338)\n    {\n        best = min(best, mod(floor(_5325.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5318;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3555 = int(face.y + 0.5f);\n    int _3566 = 32 >> _3555;\n    int _3569 = 32 >> ((want < _3555) ? _3555 : want);\n    int n = _3569;\n    float2 _3581 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3593 = int2(clamp(floor(_3581 * float(_3569)), 0.0f.xx, float(_3569 - 1).xx));\n    int2 page = _3593;\n    int _3611 = (((((_3566 * _3566) - (_3569 * _3569)) * 4) / 3) + (_3593.y * _3569)) + _3593.x;\n    int param = int(face.x + 0.5f) + (_3611 >> 2);\n    float4 _3621 = fa_light_texel(param);\n    int _3624 = _3611 & 3;\n    float _3628;\n    if (_3624 == 0)\n    {\n        _3628 = _3621.x;\n    }\n    else\n    {\n        float _3636;\n        if (_3624 == 1)\n        {\n            _3636 = _3621.y;\n        }\n        else\n        {\n            float _3644;\n            if (_3624 == 2)\n            {\n                _3644 = _3621.z;\n            }\n            else\n            {\n                _3644 = _3621.w;\n            }\n            _3636 = _3644;\n        }\n        _3628 = _3636;\n    }\n    if (_3628 < 0.5f)\n    {\n        return -1;\n    }\n    int _3663 = int(_3628 + 0.5f);\n    int _3667 = (_3663 >> 14) & 15;\n    int _3669 = 32 >> _3667;\n    n = _3669;\n    float _3672 = float(_3669);\n    page = int2(clamp(floor(_3581 * _3672), 0.0f.xx, float(_3669 - 1).xx));\n    int _3684 = (_3663 & 16383) - 1;\n    int _3689 = int(_2721_fa_vsm_az.w + 0.5f);\n    float _3700 = ((2.0f * face.z) * q.z) / (_3672 * 128.0f);\n    float _3705;\n    if (biases.y > 0.0f)\n    {\n        _3705 = biases.y;\n    }\n    else\n    {\n        _3705 = 1.5f * _3700;\n    }\n    float3 _3719 = q + (dq * _3705);\n    float _3727 = _3719.z;\n    int _3747 = _3684 / _3689;\n    float2 _3757 = float2(float(_3684 - (_3747 * _3689)), float(_3747)) * 136.0f;\n    uv = ((_3757 + 4.0f.xx) + clamp(((((_3719.xy / ((2.0f * face.z) * max(_3727, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2721_fa_vsm_atlas.xy;\n    rect = float4((_3757 + 0.5f.xx) / _2721_fa_vsm_atlas.xy, (_3757 + 135.5f.xx) / _2721_fa_vsm_atlas.xy);\n    float _3787;\n    if (biases.x > 0.0f)\n    {\n        _3787 = biases.x;\n    }\n    else\n    {\n        _3787 = 1.5f * _3700;\n    }\n    z = float4(_3727 - (_3787 * (1.0f + (0.5f * biases.z))), _3700, (_3700 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3663 >> 18);\n    return _3667;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3821 = _859_fa_pbr.z < 0.5f;\n    bool _3828;\n    if (!_3821)\n    {\n        _3828 = _2721_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3828 = _3821;\n    }\n    if (_3828)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2721_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3841 = fa_light_texel(param);\n    float _3842 = _3841.x;\n    if (_3842 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3851 = int(_3842 + 0.5f);\n    int param_1 = _3851;\n    float4 _3855 = fa_light_texel(param_1);\n    int param_2 = _3851 + 1;\n    float4 _3860 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3863 = _3855.y;\n    if (_3863 > 0.0f)\n    {\n        float _3880 = 1.0f - smoothstep(0.75f * _3863, _3863, length(world - _2721_fa_shadow_eye.xyz));\n        fade = _3880;\n        if (_3880 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3888 = _3855.x;\n    bool _3889 = _3888 > 2.5f;\n    int face = 0;\n    bool _3893 = _3888 > 3.5f;\n    bool _3905;\n    if (!_3893)\n    {\n        bool _3898 = !_3889;\n        bool _3904;\n        if (_3898)\n        {\n            _3904 = _3888 > 1.5f;\n        }\n        else\n        {\n            _3904 = _3898;\n        }\n        _3905 = _3904;\n    }\n    else\n    {\n        _3905 = _3893;\n    }\n    if (_3905)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3919 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3925 = sqrt(1.0f - (_3919 * _3919));\n    int _3930 = int(_3855.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3889)\n    {\n        int param_4 = _3851 + 2;\n        float4 _3949 = fa_light_texel(param_4);\n        int param_5 = (_3851 + 3) + face;\n        float4 _3956 = fa_light_texel(param_5);\n        if (_3956.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3967 = world - lpos;\n        float3 axis;\n        if (_3893)\n        {\n            int param_6 = face;\n            float3 param_7 = _3967;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3925;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3851 + 4;\n            float3 _3997 = fa_light_texel(param_12).xyz;\n            int param_13 = _3851 + 5;\n            float3 _4003 = fa_light_texel(param_13).xyz;\n            int param_14 = _3851 + 6;\n            float3 _4009 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3967, _3997), dot(_3967, _4003), dot(_3967, _4009));\n            float3 _4029 = float3(dot(n, _3997), dot(n, _4003), dot(n, _4009));\n            axis = _4029;\n            dq = _4029 * _3925;\n        }\n        planes = _3949.xy;\n        bool _4039 = q.z < _3949.x;\n        bool _4048;\n        if (!_4039)\n        {\n            _4048 = q.z > planes.y;\n        }\n        else\n        {\n            _4048 = _4039;\n        }\n        bool _4061;\n        if (!_4048)\n        {\n            _4061 = abs(q.x) > (_3949.w * q.z);\n        }\n        else\n        {\n            _4061 = _4048;\n        }\n        bool _4074;\n        if (!_4061)\n        {\n            _4074 = abs(q.y) > (_3949.w * q.z);\n        }\n        else\n        {\n            _4074 = _4061;\n        }\n        if (_4074)\n        {\n            return 1.0f;\n        }\n        float _4081 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3860.xy, min(sqrt(1.0f - (_4081 * _4081)) / max(abs(dot(n, _3967)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3956.xy, _3949.w, 0.0f);\n        int _4154 = clamp(int(floor(log2(max(max((_2721_fa_vsm_sel.x * dot(world - _2721_fa_shadow_eye.xyz, _2721_fa_shadow_fwd.xyz)) + _2721_fa_vsm_sel.y, 0.0f) / max(_3949.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3860.z)), int(_3956.z + 0.5f), 5);\n        own = _4154;\n        bool _4159 = (_3930 == 2) && (_4154 < 5);\n        wide = _4159;\n        tries = _4159 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4168 = (_3851 + 2) + (face * 6);\n        int param_15 = _4168;\n        int param_16 = _4168 + 1;\n        int param_17 = _4168 + 3;\n        float4 _4182 = fa_light_texel(param_17);\n        int param_18 = _4168 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4168 + 5;\n        float4 _4191 = fa_light_texel(param_19);\n        float _4203 = _4191.x * max(dot(_4182, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4220 = clamp(dot(n, _4182.xyz), -1.0f, 1.0f);\n        float _4239 = min(sqrt(1.0f - (_4220 * _4220)) / max(abs(dot(n, world - lpos)) / max(dot(_4182, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4242 = _3860.y;\n        float _4244;\n        if (_4242 > 0.0f)\n        {\n            _4244 = _4242;\n        }\n        else\n        {\n            _4244 = 1.5f * _4203;\n        }\n        float4 _4264 = float4(world + (n * (_4244 * _3925)), 1.0f);\n        float _4268 = dot(_4182, _4264);\n        if (_4268 < _4191.y)\n        {\n            return 1.0f;\n        }\n        float2 _4285 = float2(dot(fa_light_texel(param_15), _4264), dot(fa_light_texel(param_16), _4264)) / _4268.xx;\n        uv = _4285;\n        bool _4290 = _4285.x < rect.x;\n        bool _4299;\n        if (!_4290)\n        {\n            _4299 = uv.x > rect.z;\n        }\n        else\n        {\n            _4299 = _4290;\n        }\n        bool _4308;\n        if (!_4299)\n        {\n            _4308 = uv.y < rect.y;\n        }\n        else\n        {\n            _4308 = _4299;\n        }\n        bool _4317;\n        if (!_4308)\n        {\n            _4317 = uv.y > rect.w;\n        }\n        else\n        {\n            _4317 = _4308;\n        }\n        if (_4317)\n        {\n            return 1.0f;\n        }\n        float _4323 = _3860.x;\n        float _4325;\n        if (_4323 > 0.0f)\n        {\n            _4325 = _4323;\n        }\n        else\n        {\n            _4325 = 1.5f * _4203;\n        }\n        z = float4(_4268 - (_4325 * (1.0f + (0.5f * _4239))), _4203, (_4203 * min(_4239, 3.0f)) * 0.5f, 0.0f);\n        planes = _4191.yz;\n    }\n    float s = -1.0f;\n    int _4365;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4397;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3889)\n        {\n            if (wide)\n            {\n                _4365 = min((own + 2), 5);\n            }\n            else\n            {\n                _4365 = own;\n            }\n            int param_20 = _4365;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4386 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4386;\n            if (_4386 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4397 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4397 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3930;\n        float param_37 = _3855.w;\n        float param_38 = _4397;\n        float _4440 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4440 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4440;\n        if (_3889)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4460;\n    if (s < 0.0f)\n    {\n        _4460 = 1.0f;\n    }\n    else\n    {\n        _4460 = lerp(1.0f, s, fade);\n    }\n    return _4460;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5702 = _859_fa_ct_b.w > 0.5f;\n    bool _5708;\n    if (_5702)\n    {\n        _5708 = _859_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5708 = _5702;\n    }\n    bool _5714;\n    if (_5708)\n    {\n        _5714 = _2721_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5714 = _5708;\n    }\n    if (_5714)\n    {\n        int param = (int(_2721_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5726 = fa_light_texel(param);\n        float _5727 = _5726.z;\n        if (_5727 > 0.5f)\n        {\n            traced = true;\n            float _5740 = dot(_859_fa_ct_fwd.xyz, world) + _859_fa_ct_fwd.w;\n            float _5745 = fa_rt_slope;\n            float _5746 = ((0.00200000009499490261077880859375f * _5740) + 0.00999999977648258209228515625f) + _5745;\n            float4 _5752 = float4(world, 1.0f);\n            float _5757 = dot(_859_fa_ct_vpw, _5752);\n            if (_5757 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5774 = float2(dot(_859_fa_ct_vpx, _5752), dot(_859_fa_ct_vpy, _5752)) / _5757.xx;\n                float _5779 = (_5774.x * 0.5f) + 0.5f;\n                float _5783;\n                if (_859_fa_ct_a.y > 0.5f)\n                {\n                    _5783 = (_5774.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5783 = 0.5f - (_5774.y * 0.5f);\n                }\n                bool _5799 = _5779 >= 0.0f;\n                bool _5805;\n                if (_5799)\n                {\n                    _5805 = _5779 < 1.0f;\n                }\n                else\n                {\n                    _5805 = _5799;\n                }\n                bool _5811;\n                if (_5805)\n                {\n                    _5811 = _5783 >= 0.0f;\n                }\n                else\n                {\n                    _5811 = _5805;\n                }\n                bool _5817;\n                if (_5811)\n                {\n                    _5817 = _5783 < 1.0f;\n                }\n                else\n                {\n                    _5817 = _5811;\n                }\n                if (_5817)\n                {\n                    int2 _5824 = int2(_859_fa_ct_a.zw);\n                    int2 _5835 = clamp(int2(float2(_5779, _5783) * _859_fa_ct_a.zw), int2(0, 0), _5824 - int2(1, 1));\n                    float _5839;\n                    if (_5727 < 1.5f)\n                    {\n                        _5839 = 1.0f;\n                    }\n                    else\n                    {\n                        _5839 = (_5727 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5854 = fa_screen_tex.Load(int3(_5835, 0));\n                    bool _5857 = _5854.w > 0.5f;\n                    bool _5867;\n                    if (_5857)\n                    {\n                        _5867 = abs(_5740 - _5854.x) <= _5746;\n                    }\n                    else\n                    {\n                        _5867 = _5857;\n                    }\n                    if (_5867)\n                    {\n                        best = mod(floor(_5854.z / _5839), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5835;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5835 + int2(-1, -1);\n                        int2 param_2 = _5824;\n                        float param_3 = _5740;\n                        float param_4 = _5746;\n                        float param_5 = _5839;\n                        float param_6 = best;\n                        float _5892 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5892;\n                        int2 param_7 = _5835 + int2(0, -1);\n                        int2 param_8 = _5824;\n                        float param_9 = _5740;\n                        float param_10 = _5746;\n                        float param_11 = _5839;\n                        float param_12 = _5892;\n                        float _5906 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5906;\n                        int2 param_13 = _5835 + int2(1, -1);\n                        int2 param_14 = _5824;\n                        float param_15 = _5740;\n                        float param_16 = _5746;\n                        float param_17 = _5839;\n                        float param_18 = _5906;\n                        float _5920 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5920;\n                        int2 param_19 = _5835 + int2(-1, 0);\n                        int2 param_20 = _5824;\n                        float param_21 = _5740;\n                        float param_22 = _5746;\n                        float param_23 = _5839;\n                        float param_24 = _5920;\n                        float _5934 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5934;\n                        int2 param_25 = _5835 + int2(1, 0);\n                        int2 param_26 = _5824;\n                        float param_27 = _5740;\n                        float param_28 = _5746;\n                        float param_29 = _5839;\n                        float param_30 = _5934;\n                        float _5948 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5948;\n                        int2 param_31 = _5835 + int2(-1, 1);\n                        int2 param_32 = _5824;\n                        float param_33 = _5740;\n                        float param_34 = _5746;\n                        float param_35 = _5839;\n                        float param_36 = _5948;\n                        float _5962 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5962;\n                        int2 param_37 = _5835 + int2(0, 1);\n                        int2 param_38 = _5824;\n                        float param_39 = _5740;\n                        float param_40 = _5746;\n                        float param_41 = _5839;\n                        float param_42 = _5962;\n                        float _5976 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5976;\n                        int2 param_43 = _5835 + int2(1, 1);\n                        int2 param_44 = _5824;\n                        float param_45 = _5740;\n                        float param_46 = _5746;\n                        float param_47 = _5839;\n                        float param_48 = _5976;\n                        float _5990 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5990;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5993 = !traced;\n    bool _6000;\n    if (!_5993)\n    {\n        _6000 = _859_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6000 = _5993;\n    }\n    if (_6000)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _6013 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _6013;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8144 = _859_fa_ct_a.x < 0.5f;\n    bool _8151;\n    if (!_8144)\n    {\n        _8151 = _2721_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8151 = _8144;\n    }\n    if (_8151)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2721_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8164 = fa_light_texel(param);\n    float _8165 = _8164.y;\n    float len = _8165;\n    if (_8165 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8175 = _859_fa_stereo_px.x > 0.0f;\n    bool _8183;\n    if (_8175)\n    {\n        _8183 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n    }\n    else\n    {\n        _8183 = _8175;\n    }\n    float4 _8184;\n    if (_8183)\n    {\n        _8184 = _859_fa_camera_pos_r;\n    }\n    else\n    {\n        _8184 = _859_fa_camera_pos;\n    }\n    float _8195 = length(world - _8184.xyz);\n    float _8204 = 1.0f - smoothstep(0.5f * _859_fa_ct_b.x, _859_fa_ct_b.x, _8195);\n    if (_8204 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8210 = len;\n    float _8213 = min(_8210, 0.89999997615814208984375f * dist);\n    len = _8213;\n    float _8218 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8195);\n    float _8223 = _8218 + (0.5f * _8213);\n    float3 _8229 = world + (gn * _8218);\n    float _8231 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8292;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8246 = (float(k) + _8231) * 0.083333335816860198974609375f;\n        float3 _8254 = _8229 + (l * (_8246 * len));\n        float4 _8260 = float4(_8254, 1.0f);\n        float _8265 = dot(_859_fa_ct_vpw, _8260);\n        if (_8265 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8283 = float2(dot(_859_fa_ct_vpx, _8260), dot(_859_fa_ct_vpy, _8260)) / _8265.xx;\n        float _8287 = _8283.x * 0.5f;\n        float _8288 = _8287 + 0.5f;\n        if (_859_fa_ct_a.y > 0.5f)\n        {\n            _8292 = (_8283.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8292 = 0.5f - (_8283.y * 0.5f);\n        }\n        bool _8308 = _8288 < 0.0f;\n        bool _8315;\n        if (!_8308)\n        {\n            _8315 = _8288 >= 1.0f;\n        }\n        else\n        {\n            _8315 = _8308;\n        }\n        bool _8322;\n        if (!_8315)\n        {\n            _8322 = _8292 < 0.0f;\n        }\n        else\n        {\n            _8322 = _8315;\n        }\n        bool _8329;\n        if (!_8322)\n        {\n            _8329 = _8292 >= 1.0f;\n        }\n        else\n        {\n            _8329 = _8322;\n        }\n        if (_8329)\n        {\n            break;\n        }\n        float4 _8353 = fa_screen_tex.Load(int3(clamp(int2(float2(_8288, _8292) * _859_fa_ct_a.zw), int2(0, 0), int2(_859_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8353.w < 0.5f)\n        {\n            continue;\n        }\n        float _8371 = (dot(_859_fa_ct_fwd.xyz, _8254) + _859_fa_ct_fwd.w) - _8353.x;\n        if ((_8371 > _8218) && (_8371 < _8223))\n        {\n            occ = max(occ, (1.0f - (_8246 * _8246)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8288, 0.5f - _8287), min(_8292, 1.0f - _8292))));\n        }\n    }\n    return 1.0f - (occ * _8204);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9091 = fa_baked_keep(param);\n    if (_9091 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _16646 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _16646;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9117 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _16648 = _9117.color;\n    float _16649 = _9117.attenuation;\n    float _16650 = _9117.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9121 = shadow_always || fa_light_is_area;\n    bool _9128;\n    if (!_9121)\n    {\n        _9128 = _2721_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9128 = _9121;\n    }\n    bool _9137;\n    if (!_9128)\n    {\n        _9137 = dot(seen, _9117.direction) > 0.0f;\n    }\n    else\n    {\n        _9137 = _9128;\n    }\n    bool _9146;\n    if (!_9137)\n    {\n        _9146 = dot(coat, _9117.direction) > 0.0f;\n    }\n    else\n    {\n        _9146 = _9137;\n    }\n    bool _9153;\n    if (_9146)\n    {\n        _9153 = _9117.type == 0;\n    }\n    else\n    {\n        _9153 = _9146;\n    }\n    if (_9153 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9117.direction;\n        float _9164 = fa_shadow_factor(param_5, param_6);\n        _16650 = _9164;\n        _16648 = (_16648 * _9164) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9181;\n        if (_9146)\n        {\n            _9181 = _9117.type != 0;\n        }\n        else\n        {\n            _9181 = _9146;\n        }\n        bool _9187;\n        if (_9181)\n        {\n            _9187 = _16649 > 0.0f;\n        }\n        else\n        {\n            _9187 = _9181;\n        }\n        if (_9187)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9117.direction;\n            float _9206 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16650 = _9206;\n            _16648 = (_16648 * _9206) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9225;\n    if (_9146)\n    {\n        _9225 = _859_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9225 = _9146;\n    }\n    bool _9231;\n    if (_9225)\n    {\n        _9231 = _16649 > 0.0f;\n    }\n    else\n    {\n        _9231 = _9225;\n    }\n    if (_9231)\n    {\n        float _9238;\n        if (_9117.type == 0)\n        {\n            _9238 = 1000000000.0f;\n        }\n        else\n        {\n            _9238 = _9117._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9117.direction;\n        float param_18 = _9238;\n        float _9256 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16650 *= _9256;\n        _16648 *= _9256;\n    }\n    float _9269 = _16649;\n    float _9270 = _9269 * _9091;\n    _16649 = _9270;\n    float3 _9274 = _16648;\n    float3 _9275 = _9274 * _9091;\n    _16648 = _9275;\n    LightSample _16665 = { _9117.direction, _9275, _9270, _16650, _9117._distance, _9117.type };\n    return _16665;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9346 = v - (n * dot(v, n));\n    float3 t = _9346;\n    float _9350 = dot(_9346, _9346);\n    float l2 = _9350;\n    if (_9350 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9360;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9360 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9360 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9360;\n        l2 = dot(_9360, _9360);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9747;\n    if ((j == 0) || (j == 7))\n    {\n        _9747 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9757;\n        if ((j == 3) || (j == 4))\n        {\n            _9757 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9757 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9747 = _9757;\n    }\n    float _9778;\n    if ((j == 1) || (j == 2))\n    {\n        _9778 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9787;\n        if ((j == 5) || (j == 6))\n        {\n            _9787 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9787 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9778 = _9787;\n    }\n    return (pc + (ex * _9747)) + (ey * _9778);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9395 = dot(a, a);\n    float _9399 = dot(b, b);\n    if ((_9395 < 1.0000000195414813782625560981111e-24f) || (_9399 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9413 = a * rsqrt(_9395);\n    float3 _9418 = b * rsqrt(_9399);\n    float _9422 = dot(_9413, _9418);\n    float _9425 = abs(_9422);\n    float g = (((((((((((0.0416471660137176513671875f * _9425) - 0.1924748718738555908203125f) * _9425) + 0.4179156124591827392578125f) * _9425) - 0.616057217121124267578125f) * _9425) + 0.777722418308258056640625f) * _9425) - 0.999542415142059326171875f) * _9425) + 1.570791721343994140625f;\n    if (_9422 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9422 * _9422), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9413, _9418) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9482 = a.z > 0.0f;\n    bool _9486 = b.z > 0.0f;\n    if (_9482 && _9486)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9482 != _9486)\n        {\n            float3 _9521 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9521.z = 0.0f;\n            if (_9482)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9521;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9521;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9521;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9521;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9570 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9596 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9622 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9648 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9570;\n    float3 param_1 = _9596;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9596;\n    float3 param_7 = _9622;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9622;\n    float3 param_13 = _9648;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9648;\n    float3 param_19 = _9570;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9816 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9834;\n    for (int k = 0; k < (2 * _9816); k++)\n    {\n        bool _9831 = k >= _9816;\n        if (_9831)\n        {\n            _9834 = k - _9816;\n        }\n        else\n        {\n            _9834 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9816 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9880 = 2 * _9834;\n            int param_4 = _9880 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9880 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9880 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9917 = _9831.xxxx;\n        float4 param_16 = float4(_9917.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9917.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9917.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9917.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9928 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9831)\n        {\n            float2 _16982 = sum;\n            _16982.y = _16982.y + _9928;\n            sum = _16982;\n        }\n        else\n        {\n            float2 _16985 = sum;\n            _16985.x = _16985.x + _9928;\n            sum = _16985;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9952 = fa_light_base(param);\n    int param_1 = _9952;\n    int param_2 = _9952 + 1;\n    int param_3 = _9952 + 2;\n    int param_4 = _9952 + 4;\n    float4 _9974 = fa_light_texel(param_4);\n    int param_5 = _9952 + 5;\n    float4 _9979 = fa_light_texel(param_5);\n    int param_6 = _9952 + 6;\n    float4 _9984 = fa_light_texel(param_6);\n    float _9985 = _9984.w;\n    float3 _9990 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9992 = _9985 < 1.5f;\n    bool _9999;\n    if (_9992)\n    {\n        _9999 = dot(normalize(fa_light_texel(param_3).xyz), _9990) >= 0.0f;\n    }\n    else\n    {\n        _9999 = _9992;\n    }\n    if (_9999)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10008 = (_9985 > 0.5f) && _9992;\n    float _10012 = _10008 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10015 = _9974.xyz;\n    float _10017 = _9974.w;\n    float3 _10023 = _9979.xyz;\n    float _10025 = _9979.w;\n    float3 up = _10023 * (_10025 * _10012);\n    float _10031;\n    if (_10008)\n    {\n        _10031 = (3.1415927410125732421875f * _10017) * _10017;\n    }\n    else\n    {\n        _10031 = (4.0f * _10017) * _10025;\n    }\n    if (_9985 > 1.5f)\n    {\n        float3 _10057 = cross(_10015, -_9990);\n        float3 perp = _10057;\n        float _10061 = dot(_10057, _10057);\n        float3 _10064;\n        if (_10061 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10064 = perp * rsqrt(_10061);\n        }\n        else\n        {\n            _10064 = _10023;\n        }\n        perp = _10064;\n        up = _10064 * _10025;\n    }\n    float _10085 = max(_10031, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10095 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10095;\n    float3 param_10 = n;\n    float3 param_11 = _9990;\n    float3 param_12 = _10095;\n    float3 param_13 = n;\n    float3 param_14 = _10015 * (_10017 * _10012);\n    float3 param_15 = _10095;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10126 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10126;\n    float2 param_21 = _10126 + float2(64.0f, 0.0f);\n    float4 _10136 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9985;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10148 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10148.x) + (((f0 * _10136.x) + ((f90.xxx - f0) * _10136.y)) * _10148.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9990, _9990)) + _10085) / _10085) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7755 = 1.0f / alpha;\n    return ((2.0f + _7755) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7755)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7790 = max(dot(L.nc, l), 0.0f);\n    float _7796 = max(dot(L.nc, h), 0.0f);\n    float _7805 = ((_7796 * _7796) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7805) * _7805)) * (0.5f / max(lerp((2.0f * _7790) * L.coat_ndv, _7790 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7790)) * _7790;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10185;\n    if (L.sheen_on)\n    {\n        _10185 = L.sheen_scale;\n    }\n    else\n    {\n        _10185 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10185);\n    float3 _10198 = normalize(l + v);\n    int param = li;\n    float3 _10209 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10218 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10198), 0.0f);\n        float param_3 = _10218;\n        float param_4 = ndv;\n        result += ((L.sheen * _10209) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10218)) * _10218) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10198;\n        float param_8 = max(dot(v, _10198), 0.0f);\n        result += (_10209 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7658 = tdh / at;\n    float _7662 = bdh / ab;\n    float _7674 = ((_7658 * _7658) + (_7662 * _7662)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7674) * _7674);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7858 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7862 = max(_7858 * 0.25f, 1.0f);\n    float _7884 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7888 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7884) * pow(sqrt(max(1.0f - (_7884 * _7884), 0.0f)), _7858)) * (_7858 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7888) * pow(sqrt(max(1.0f - (_7888 * _7888), 0.0f)), _7862)) * (_7862 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7935 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7948 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8014 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8014) * _8014);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7935);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7948;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7935, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7935));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5360 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5367 = fa_screen_tex.Load(int3(_5360, 0));\n    float _5373 = abs(d - _5367.x);\n    if ((_5367.w > 0.5f) && (_5373 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5373;\n        fa_rt_many_px = _5360;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5390 = float4(world, 1.0f);\n    float2 _5409 = float2(dot(_859_fa_ct_vpx, _5390), dot(_859_fa_ct_vpy, _5390)) / max(dot(_859_fa_ct_vpw, _5390), 9.9999997473787516355514526367188e-05f).xx;\n    float _5418;\n    if (_859_fa_ct_a.y > 0.5f)\n    {\n        _5418 = (_5409.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5418 = 0.5f - (_5409.y * 0.5f);\n    }\n    int2 _5436 = int2(_859_fa_ct_a.zw);\n    int2 _5447 = clamp(int2(float2((_5409.x * 0.5f) + 0.5f, _5418) * _859_fa_ct_a.zw), int2(0, 0), _5436 - int2(1, 1));\n    float _5456 = dot(_859_fa_ct_fwd.xyz, world) + _859_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5447;\n    int2 param_1 = _5436;\n    float param_2 = _5456;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5456)))\n    {\n        int2 param_3 = _5447 + int2(-1, 0);\n        int2 param_4 = _5436;\n        float param_5 = _5456;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5447 + int2(1, 0);\n        int2 param_7 = _5436;\n        float param_8 = _5456;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5447 + int2(0, -1);\n        int2 param_10 = _5436;\n        float param_11 = _5456;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5447 + int2(0, 1);\n        int2 param_13 = _5436;\n        float param_14 = _5456;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5447 + int2(-1, -1);\n        int2 param_16 = _5436;\n        float param_17 = _5456;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5447 + int2(1, -1);\n        int2 param_19 = _5436;\n        float param_20 = _5456;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5447 + int2(-1, 1);\n        int2 param_22 = _5436;\n        float param_23 = _5456;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5447 + int2(1, 1);\n        int2 param_25 = _5436;\n        float param_26 = _5456;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5447 + int2(-2, 0);\n        int2 param_28 = _5436;\n        float param_29 = _5456;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5447 + int2(2, 0);\n        int2 param_31 = _5436;\n        float param_32 = _5456;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5447 + int2(0, -2);\n        int2 param_34 = _5436;\n        float param_35 = _5456;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5447 + int2(0, 2);\n        int2 param_37 = _5436;\n        float param_38 = _5456;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5447 + int2(-2, -2);\n        int2 param_40 = _5436;\n        float param_41 = _5456;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5447 + int2(2, -2);\n        int2 param_43 = _5436;\n        float param_44 = _5456;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5447 + int2(-2, 2);\n        int2 param_46 = _5436;\n        float param_47 = _5456;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5447 + int2(2, 2);\n        int2 param_49 = _5436;\n        float param_50 = _5456;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5447 + int2(-3, 0);\n        int2 param_52 = _5436;\n        float param_53 = _5456;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5447 + int2(3, 0);\n        int2 param_55 = _5436;\n        float param_56 = _5456;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5447 + int2(0, -3);\n        int2 param_58 = _5436;\n        float param_59 = _5456;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5447 + int2(0, 3);\n        int2 param_61 = _5436;\n        float param_62 = _5456;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5670 = _5436.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5670, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5670, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6923 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6926 = _6923.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6926 * _6926, exp2((-9.27999973297119140625f) * ndv)) * _6926) + _6923.y)) + _6923.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6358 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6365 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6372 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6378 = dot(bx.xyz, d);\n    float _6382 = dot(by.xyz, d);\n    float _6386 = dot(bz.xyz, d);\n    float _6392;\n    if (_6378 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6392 = (1.0f - _6358) / _6378;\n    }\n    else\n    {\n        float _6406;\n        if (_6378 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6406 = ((-1.0f) - _6358) / _6378;\n        }\n        else\n        {\n            _6406 = 1000000015047466219876688855040.0f;\n        }\n        _6392 = _6406;\n    }\n    float tx = _6392;\n    float _6423;\n    if (_6382 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6423 = (1.0f - _6365) / _6382;\n    }\n    else\n    {\n        float _6436;\n        if (_6382 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6436 = ((-1.0f) - _6365) / _6382;\n        }\n        else\n        {\n            _6436 = 1000000015047466219876688855040.0f;\n        }\n        _6423 = _6436;\n    }\n    float ty = _6423;\n    float _6452;\n    if (_6386 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6452 = (1.0f - _6372) / _6386;\n    }\n    else\n    {\n        float _6465;\n        if (_6386 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6465 = ((-1.0f) - _6372) / _6386;\n        }\n        else\n        {\n            _6465 = 1000000015047466219876688855040.0f;\n        }\n        _6452 = _6465;\n    }\n    float _6477 = tx;\n    float _6480 = (_6477 > 0.0f) ? _6477 : 1000000015047466219876688855040.0f;\n    tx = _6480;\n    float _6481 = ty;\n    float _6484 = (_6481 > 0.0f) ? _6481 : 1000000015047466219876688855040.0f;\n    ty = _6484;\n    float _6494 = min(_6480, min(_6484, (_6452 > 0.0f) ? _6452 : 1000000015047466219876688855040.0f));\n    if (_6494 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6510 = (fa_world_pos + (d * _6494)) - posw.xyz;\n    float3 _6515;\n    if (dot(_6510, _6510) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6515 = normalize(_6510);\n    }\n    else\n    {\n        _6515 = d;\n    }\n    return _6515;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6191;\n    if (lv == 0)\n    {\n        _6191 = 0.0f;\n    }\n    else\n    {\n        _6191 = res + 2.0f;\n    }\n    float _6201;\n    if (lv == 0)\n    {\n        _6201 = 0.0f;\n    }\n    else\n    {\n        _6201 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6191, _6201)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6247;\n    if (res > 64.5f)\n    {\n        _6247 = 5.0f;\n    }\n    else\n    {\n        _6247 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6262 = clamp(rough, 0.0f, 1.0f) * (_6247 - 1.0f);\n    int _6269 = int(min(floor(_6262), _6247 - 2.0f));\n    float _6274 = _6262 - float(_6269);\n    float3 param = d;\n    float2 _6278 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6269;\n    float2 param_4 = _6278;\n    float3 _6288 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6274 < 0.00200000009499490261077880859375f)\n    {\n        return _6288;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6269 + 1;\n    float2 param_8 = _6278;\n    return lerp(_6288, fa_probe_level(param_5, param_6, param_7, param_8), _6274.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6541 = (1.0f - _859_fa_rpa_tile.w) - _859_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6545 = _6541 > 0.0005000000237487256526947021484375f;\n    bool _6551;\n    if (_6545)\n    {\n        _6551 = _859_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6551 = _6545;\n    }\n    if (_6551)\n    {\n        float _6557 = rough * rough;\n        float _6586 = 0.60000002384185791015625f * _6557;\n        outc = lerp(lerp(_859_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_859_fa_env_horizon.xyz, _859_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6557)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6586, 0.0500000007450580596923828125f + _6586, d.y).xxx), ((_859_fa_env_sky.xyz + _859_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6557 * 0.60000002384185791015625f).xxx) * _6541;\n    }\n    float4 _6650;\n    float4 _6671;\n    float4 _6685;\n    float4 _6699;\n    float4 _6713;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _859_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6541;\n        bool _6640;\n        if (_6545)\n        {\n            _6640 = _859_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6640 = _6545;\n        }\n        bool run = _6640;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6650 = _859_fa_rpa_tile;\n            }\n            else\n            {\n                _6650 = _859_fa_rpb_tile;\n            }\n            origin = _6650.xy;\n            res = _6650.z;\n            wgt = _6650.w;\n            run = _6650.w > 0.0f;\n            if (t == 1)\n            {\n                _6671 = _859_fa_rpa_pos;\n            }\n            else\n            {\n                _6671 = _859_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6685 = _859_fa_rpa_bx;\n            }\n            else\n            {\n                _6685 = _859_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6699 = _859_fa_rpa_by;\n            }\n            else\n            {\n                _6699 = _859_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6713 = _859_fa_rpa_bz;\n            }\n            else\n            {\n                _6713 = _859_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6671;\n                float4 param_2 = _6685;\n                float4 param_3 = _6699;\n                float4 param_4 = _6713;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7478 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7478, _7478) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7478), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7506;\n            if (L.aniso >= 0.0f)\n            {\n                _7506 = L.b;\n            }\n            else\n            {\n                _7506 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7506, v), _7506), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7537 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7537.x) + (L.f90.xxx * _7537.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7607 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7607.x) + _7607.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14167 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14167 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14167);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_859_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_859_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8473 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8477 = fa_xm_origin(param_1);\n    float2 _8483 = (uv * _8473) - 0.5f.xx;\n    float2 _8486 = frac(_8483);\n    float2 _8489 = floor(_8483);\n    float2 param_2 = _8473;\n    float2 param_3 = _8477;\n    float2 param_4 = _8489;\n    float2 param_5 = _8473;\n    float2 param_6 = _8477;\n    float2 param_7 = _8489 + float2(1.0f, 0.0f);\n    float2 param_8 = _8473;\n    float2 param_9 = _8477;\n    float2 param_10 = _8489 + float2(0.0f, 1.0f);\n    float2 param_11 = _8473;\n    float2 param_12 = _8477;\n    float2 param_13 = _8489 + 1.0f.xx;\n    float4 _8531 = _8486.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8531), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8531), _8486.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _8550 = max(_859_fa_tr_b.w - 1.0f, 0.0f);\n    float _8554 = clamp(lod, 0.0f, _8550);\n    int _8558 = int(floor(_8554));\n    int param = _8558;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _8568 = float(_8558);\n    float _8569 = _8554 - _8568;\n    bool _8571 = _8569 > 0.001000000047497451305389404296875f;\n    bool _8578;\n    if (_8571)\n    {\n        _8578 = _8568 < _8550;\n    }\n    else\n    {\n        _8578 = _8571;\n    }\n    if (_8578)\n    {\n        int param_2 = _8558 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8569.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8604 = fa_env_brdf(param, param_1);\n    float3 _8628 = ((1.0f.xxx - clamp((f0 * _8604.x) + (f90.xxx * _8604.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8628;\n    float _8634 = max(s.thickness, 0.0f);\n    bool _8639 = _8634 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8639)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8634);\n    }\n    bool _8664 = _859_fa_tr_a.w > 1.5f;\n    bool _8670;\n    if (_8664)\n    {\n        _8670 = _859_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8670 = _8664;\n    }\n    bool _8677;\n    if (!_8670)\n    {\n        _8677 = _859_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8677 = _8670;\n    }\n    if (_8677)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8692 = float4(fa_world_pos, 1.0f);\n    float _8697 = dot(_859_fa_ct_vpw, _8692);\n    float2 uv0 = 0.5f.xx;\n    if (_8697 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8715 = float2(dot(_859_fa_ct_vpx, _8692), dot(_859_fa_ct_vpy, _8692)) / _8697.xx;\n        float _8723;\n        if (_859_fa_ct_a.y > 0.5f)\n        {\n            _8723 = (_8715.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8723 = 0.5f - (_8715.y * 0.5f);\n        }\n        uv0 = float2((_8715.x * 0.5f) + 0.5f, _8723);\n    }\n    if (_859_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8744 = fa_xm_size(param_2);\n        float2 _8752 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8744);\n        if (fa_screen_tex.Load(int3(int2(_8752), 0)).w > 0.5f)\n        {\n            int _8772 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8794 = abs(dx) > _8772;\n                    bool _8802;\n                    if (!_8794)\n                    {\n                        _8802 = abs(dy) > _8772;\n                    }\n                    else\n                    {\n                        _8802 = _8794;\n                    }\n                    if (_8802)\n                    {\n                        continue;\n                    }\n                    float4 _8823 = fa_screen_tex.Load(int3(int2(clamp(_8752 + float2(float(dx), float(dy)), 0.0f.xx, _8744 - 1.0f.xx)), 0));\n                    if (_8823.w > 0.5f)\n                    {\n                        acc += _8823.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8628 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8639)\n    {\n        float4 _8871 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8634), 1.0f);\n        float _8876 = dot(_859_fa_ct_vpw, _8871);\n        uv = 0.5f.xx;\n        if (_8876 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8893 = float2(dot(_859_fa_ct_vpx, _8871), dot(_859_fa_ct_vpy, _8871)) / _8876.xx;\n            float _8901;\n            if (_859_fa_ct_a.y > 0.5f)\n            {\n                _8901 = (_8893.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8901 = 0.5f - (_8893.y * 0.5f);\n            }\n            uv = float2((_8893.x * 0.5f) + 0.5f, _8901);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_859_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _8935 = fa_xm_sample(param_3, param_4);\n    bool _8939 = _859_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _8945;\n    if (_8939)\n    {\n        _8945 = _859_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _8945 = _8939;\n    }\n    if (_8945)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_8935.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _8935.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2721_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2721_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5004 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5007;\n            if (_5004 == 0)\n            {\n                _5007 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5015;\n                if (_5004 == 1)\n                {\n                    _5015 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5023;\n                    if (_5004 == 2)\n                    {\n                        _5023 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5031;\n                        if (_5004 == 3)\n                        {\n                            _5031 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5041 = (_5004 == 4).xxx;\n                            _5031 = float3(_5041.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5041.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5041.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5023 = _5031;\n                    }\n                    _5015 = _5023;\n                }\n                _5007 = _5015;\n            }\n            paint = lerp(_5007, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5063 = int(_2721_fa_shadow_cfg.x + 0.5f);\n    float _5073 = dot(world - _2721_fa_shadow_eye.xyz, _2721_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5076 = _5063 > 0;\n    bool _5085;\n    if (_5076)\n    {\n        int param = _5063 - 1;\n        _5085 = _5073 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5085 = _5076;\n    }\n    if (_5085)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5089 = _5063 > 1;\n        bool _5096;\n        if (_5089)\n        {\n            _5096 = _5073 > _2721_fa_shadow_split.x;\n        }\n        else\n        {\n            _5096 = _5089;\n        }\n        if (_5096)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5100 = _5063 > 2;\n        bool _5107;\n        if (_5100)\n        {\n            _5107 = _5073 > _2721_fa_shadow_split.y;\n        }\n        else\n        {\n            _5107 = _5100;\n        }\n        if (_5107)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5111 = _5063 > 3;\n        bool _5118;\n        if (_5111)\n        {\n            _5118 = _5073 > _2721_fa_shadow_split.z;\n        }\n        else\n        {\n            _5118 = _5111;\n        }\n        if (_5118)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_859_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14219 = int(fa_pv_info.x + 0.5f);\n    float3 _14223;\n    if (_14219 == 0)\n    {\n        _14223 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14230;\n        if (_14219 == 1)\n        {\n            _14230 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14240 = (_14219 == 2).xxx;\n            _14230 = float3(_14240.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14240.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14240.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14223 = _14230;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14223 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10760 = int2(frag) & int2(3, 3);\n    int _10763 = _10760.x;\n    int _10766 = _10760.y;\n    int _10767 = _10766 & 1;\n    int _10780 = _10766 >> 1;\n    return (float((4 * ((2 * ((_10763 & 1) ^ _10767)) + _10767)) + ((2 * ((_10763 >> 1) ^ _10780)) + _10780)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10803 = _859_fa_retro.z > 0.5f;\n    if (_10803)\n    {\n        float3 param = c;\n        float3 _10808 = fa_linear_to_srgb(param);\n        c = _10808;\n    }\n    float _10813 = exp2(_859_fa_retro.x) - 1.0f;\n    float _10818;\n    if (_859_fa_retro.y > 0.5f)\n    {\n        float _10828;\n        if (gl_FragCoord.x >= _859_fa_stereo_px.x)\n        {\n            _10828 = _859_fa_stereo_px.x;\n        }\n        else\n        {\n            _10828 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10828, 0.0f);\n        _10818 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10818 = 0.5f;\n    }\n    c = floor((c * _10813) + _10818.xxx) / _10813.xxx;\n    if (_10803)\n    {\n        float3 param_2 = c;\n        float3 _10858 = fa_srgb_to_linear(param_2);\n        c = _10858;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16116 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16116 = -_16116;\n    }\n    float2 param = fa_uv;\n    float2 _15135 = fa_retro_uv(param);\n    bool _15142 = _859_fa_stereo_px.x > 0.0f;\n    bool _15150;\n    if (_15142)\n    {\n        _15150 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n    }\n    else\n    {\n        _15150 = _15142;\n    }\n    float4 _15151;\n    if (_15150)\n    {\n        _15151 = _859_fa_camera_pos_r;\n    }\n    else\n    {\n        _15151 = _859_fa_camera_pos;\n    }\n    float3 _15163 = normalize(_15151.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16129 = { fa_world_pos, _16116, fa_world_tangent, _15135, fa_vertex_color, _15163, gl_FrontFacing };\n    SurfaceInput param_2 = _16129;\n    Surface _15171 = fa_standard_surface(param_2);\n    float3 _16147 = _15171.albedo;\n    float _16148 = _15171.alpha;\n    float3 _16149 = _15171.normal;\n    float _16150 = _15171.metallic;\n    float _16151 = _15171.roughness;\n    float _16152 = _15171.occlusion;\n    float3 _16153 = _15171.emission;\n    float _16154 = _15171.clearcoat;\n    float _16155 = _15171.clearcoat_roughness;\n    float3 _16156 = _15171.sheen_color;\n    float _16157 = _15171.sheen_roughness;\n    float _16158 = _15171.anisotropy;\n    float _16159 = _15171.anisotropy_rotation;\n    float _16160 = _15171.specular;\n    float _16161 = _15171.ior;\n    float3 _16162 = _15171.specular_color;\n    float _16163 = _15171.transmission;\n    float _16164 = _15171.thickness;\n    float3 _16165 = _15171.attenuation_color;\n    float _16166 = _15171.attenuation_distance;\n    float _16167 = _15171.hair;\n    float _16168 = _15171.hair_shift;\n    float _16169 = _15171.hair_secondary_shift;\n    float3 _16170 = _15171.hair_secondary_color;\n    float _16171 = _15171.hair_wrap;\n    float2 _16172 = _15171.hair_flow;\n    SurfaceInput _16137 = { fa_world_pos, _16116, fa_world_tangent, _15135, fa_vertex_color, _15163, gl_FrontFacing };\n    SurfaceInput param_3 = _16137;\n    Surface param_4 = _15171;\n    surface(param_3, param_4);\n    _16147 = param_4.albedo;\n    _16148 = param_4.alpha;\n    _16149 = param_4.normal;\n    _16150 = param_4.metallic;\n    _16151 = param_4.roughness;\n    _16152 = param_4.occlusion;\n    _16153 = param_4.emission;\n    _16154 = param_4.clearcoat;\n    _16155 = param_4.clearcoat_roughness;\n    _16156 = param_4.sheen_color;\n    _16157 = param_4.sheen_roughness;\n    _16158 = param_4.anisotropy;\n    _16159 = param_4.anisotropy_rotation;\n    _16160 = param_4.specular;\n    _16161 = param_4.ior;\n    _16162 = param_4.specular_color;\n    _16163 = param_4.transmission;\n    _16164 = param_4.thickness;\n    _16165 = param_4.attenuation_color;\n    _16166 = param_4.attenuation_distance;\n    _16167 = param_4.hair;\n    _16168 = param_4.hair_shift;\n    _16169 = param_4.hair_secondary_shift;\n    _16170 = param_4.hair_secondary_color;\n    _16171 = param_4.hair_wrap;\n    _16172 = param_4.hair_flow;\n    if (_859_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16278 = { _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172 };\n        Surface param_6 = _16278;\n        fa_ground_blend(param_5, param_6);\n        _16147 = param_6.albedo;\n        _16148 = param_6.alpha;\n        _16149 = param_6.normal;\n        _16150 = param_6.metallic;\n        _16151 = param_6.roughness;\n        _16152 = param_6.occlusion;\n        _16153 = param_6.emission;\n        _16154 = param_6.clearcoat;\n        _16155 = param_6.clearcoat_roughness;\n        _16156 = param_6.sheen_color;\n        _16157 = param_6.sheen_roughness;\n        _16158 = param_6.anisotropy;\n        _16159 = param_6.anisotropy_rotation;\n        _16160 = param_6.specular;\n        _16161 = param_6.ior;\n        _16162 = param_6.specular_color;\n        _16163 = param_6.transmission;\n        _16164 = param_6.thickness;\n        _16165 = param_6.attenuation_color;\n        _16166 = param_6.attenuation_distance;\n        _16167 = param_6.hair;\n        _16168 = param_6.hair_shift;\n        _16169 = param_6.hair_secondary_shift;\n        _16170 = param_6.hair_secondary_color;\n        _16171 = param_6.hair_wrap;\n        _16172 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16116;\n    float3 param_9 = _16147;\n    float3 param_10 = _16149;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16147 = param_9;\n    _16149 = param_10;\n    if (_859_fa_emissive.w < 0.5f)\n    {\n        Surface _16331 = { _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172 };\n        Surface param_11 = _16331;\n        float3 param_12 = _16116;\n        fa_apply_weather(param_11, param_12);\n        _16147 = param_11.albedo;\n        _16148 = param_11.alpha;\n        _16149 = param_11.normal;\n        _16150 = param_11.metallic;\n        _16151 = param_11.roughness;\n        _16152 = param_11.occlusion;\n        _16153 = param_11.emission;\n        _16154 = param_11.clearcoat;\n        _16155 = param_11.clearcoat_roughness;\n        _16156 = param_11.sheen_color;\n        _16157 = param_11.sheen_roughness;\n        _16158 = param_11.anisotropy;\n        _16159 = param_11.anisotropy_rotation;\n        _16160 = param_11.specular;\n        _16161 = param_11.ior;\n        _16162 = param_11.specular_color;\n        _16163 = param_11.transmission;\n        _16164 = param_11.thickness;\n        _16165 = param_11.attenuation_color;\n        _16166 = param_11.attenuation_distance;\n        _16167 = param_11.hair;\n        _16168 = param_11.hair_shift;\n        _16169 = param_11.hair_secondary_shift;\n        _16170 = param_11.hair_secondary_color;\n        _16171 = param_11.hair_wrap;\n        _16172 = param_11.hair_flow;\n    }\n    float param_13 = _16148;\n    float _15222 = fa_alpha_clip(param_13);\n    _16148 = _15222;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_859_fa_emissive.w > 0.5f)\n    {\n        result = _16147;\n    }\n    else\n    {\n        float3 _15241 = normalize(_16149);\n        bool _15247 = _859_fa_pv.y > 0.5f;\n        bool _15253;\n        if (_15247)\n        {\n            _15253 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15253 = _15247;\n        }\n        if (_15253)\n        {\n            float3 param_14 = _15241;\n            float3 param_15 = _15163;\n            fa_pv_apply(param_14, param_15);\n        }\n        float _15264 = clamp(_16150, 0.0f, 1.0f);\n        float _15268 = clamp(_16151, 0.0500000007450580596923828125f, 1.0f);\n        float _15272 = _15268 * _15268;\n        float _15276 = _15272 * _15272;\n        float _15281 = max(dot(_15241, _15163), 9.9999997473787516355514526367188e-05f);\n        float _15287 = 1.0f - _15264;\n        float _15288 = clamp(_16163, 0.0f, 1.0f) * _15287;\n        float3 _15297 = (_16147 * _15287) * (1.0f - _15288);\n        float3 _15304 = lerp(0.039999999105930328369140625f.xxx, _16147, _15264.xxx);\n        float3 f0 = _15304;\n        SurfaceInput _16145 = { fa_world_pos, _16116, fa_world_tangent, _15135, fa_vertex_color, _15163, gl_FrontFacing };\n        SurfaceInput param_16 = _16145;\n        Surface _16384 = { _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172 };\n        Surface param_17 = _16384;\n        float3 param_18 = _15241;\n        float3 param_19 = _15163;\n        float param_20 = _15264;\n        float param_21 = _15268;\n        float3 param_22 = _15304;\n        FaLayers _15320 = fa_layers_setup(param_16, param_17, param_18, param_19, param_20, param_21, param_22);\n        f0 = param_22;\n        float3 param_23 = _15241;\n        float3 lit = (fa_indirect_diffuse(param_23) * _15297) * _16152;\n        if (_15320.on)\n        {\n            lit *= _15320.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_859_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15418;\n        float _15489;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_24 = ln;\n            int _15361 = fa_cl_light(param_24);\n            int param_25 = _15361;\n            if (fa_baked_keep(param_25) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15375 = (_859_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15382;\n            if (_15375)\n            {\n                int param_26 = _15361;\n                _15382 = !fa_light_looped(param_26);\n            }\n            else\n            {\n                _15382 = _15375;\n            }\n            if (_15382)\n            {\n                continue;\n            }\n            float3 sgn = _16116;\n            bool _15391 = _859_fa_leaf_a.x > 0.0f;\n            bool _15398;\n            if (_15391)\n            {\n                int param_27 = _15361;\n                _15398 = fa_light_type(param_27) < 2.5f;\n            }\n            else\n            {\n                _15398 = _15391;\n            }\n            if (_15398)\n            {\n                int param_28 = _15361;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _16116;\n                sgn = fa_leaf_shadow_normal(param_28, param_29, param_30);\n            }\n            bool _15417;\n            if (_15320.on)\n            {\n                _15417 = _15320.coat > 0.0f;\n            }\n            else\n            {\n                _15417 = _15320.on;\n            }\n            if (_15417)\n            {\n                _15418 = _15320.nc;\n            }\n            else\n            {\n                _15418 = _15241;\n            }\n            bool _15438;\n            if (!_15391)\n            {\n                _15438 = _15320.on && _15320.hair_on;\n            }\n            else\n            {\n                _15438 = _15391;\n            }\n            int param_31 = _15361;\n            float3 param_32 = fa_world_pos;\n            float3 param_33 = sgn;\n            float3 param_34 = _15241;\n            float3 param_35 = _15418;\n            bool param_36 = _15438;\n            LightSample _15453 = fa_light_shadowed(param_31, param_32, param_33, param_34, param_35, param_36);\n            float _15460 = dot(_15241, _15453.direction);\n            float _15461 = max(_15460, 0.0f);\n            float _15467 = _15453.attenuation * _15453.shadow;\n            float3 _15472 = normalize(_15453.direction + _15163);\n            float _15477 = max(dot(_15241, _15472), 0.0f);\n            float _15482 = max(dot(_15163, _15472), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15320.on)\n                {\n                    _15489 = _15320.f90;\n                }\n                else\n                {\n                    _15489 = 1.0f;\n                }\n                int param_37 = _15361;\n                float3 param_38 = fa_world_pos;\n                float3 param_39 = _15241;\n                float3 param_40 = _15163;\n                float3 param_41 = _15297;\n                float3 param_42 = f0;\n                float param_43 = _15489;\n                float param_44 = _15268;\n                float param_45 = _15281;\n                float param_46 = _15467;\n                float3 area = fa_area_shade(param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                if (_15320.on)\n                {\n                    FaLayers param_47 = _15320;\n                    float3 param_48 = area;\n                    int param_49 = _15361;\n                    float3 param_50 = _15241;\n                    float3 param_51 = _15163;\n                    float3 param_52 = _15453.direction;\n                    float param_53 = _15281;\n                    float param_54 = _15467;\n                    area = fa_area_layers(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15320.on)\n                {\n                    FaLayers param_55 = _15320;\n                    float3 param_56 = _15297;\n                    float3 param_57 = f0;\n                    float3 param_58 = _15241;\n                    float3 param_59 = _15163;\n                    float3 param_60 = _15453.direction;\n                    float3 param_61 = _15472;\n                    float param_62 = _15461;\n                    float param_63 = _15281;\n                    float param_64 = _15477;\n                    float param_65 = _15482;\n                    float param_66 = _15272;\n                    float param_67 = _15276;\n                    int param_68 = _15361;\n                    lit += (fa_layers_light(param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67) * ((fa_light_rgb(param_68) * fa_light_tint) * _15467));\n                }\n                else\n                {\n                    float _15593 = ((_15477 * _15477) * (_15276 - 1.0f)) + 1.0f;\n                    int param_69 = _15361;\n                    lit += (((_15297 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15482, 5.0f))) * (((_15276 / ((3.1415927410125732421875f * _15593) * _15593)) * (0.5f / max(lerp((2.0f * _15461) * _15281, _15461 + _15281, _15272), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15461))) * (fa_light_rgb(param_69) * fa_light_tint)) * (_15461 * _15467));\n                }\n            }\n            if (_15391 && (!fa_light_is_area))\n            {\n                float _15661 = clamp(-_15460, 0.0f, 1.0f);\n                if (_15661 > 0.0f)\n                {\n                    int param_70 = _15361;\n                    lit += (((_15297 * _859_fa_leaf_b.xyz) * (fa_light_rgb(param_70) * fa_light_tint)) * (((_15467 * _15661) * pow(clamp(dot(_15163, -_15453.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _859_fa_leaf_a.y)) * _859_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_859_fa_gi_px.z > 0.5f)\n        {\n            float3 param_71 = fa_world_pos;\n            float3 param_72 = _15297;\n            float3 param_73 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15712 = fa_rt_many(param_71, param_72, param_73);\n            lit += _15712;\n        }\n        FaLayers param_74 = _15320;\n        float3 param_75 = _15241;\n        float3 param_76 = _15163;\n        float3 param_77 = f0;\n        float param_78 = _15268;\n        float param_79 = _16152;\n        float3 param_80 = _15241;\n        float param_81 = _15268;\n        lit += (fa_layers_ibl(param_74, param_75, param_76, param_77, param_78, param_79) * fa_pv_reflect(param_80, param_81));\n        if (_15288 > 0.0f)\n        {\n            float _15743;\n            if (_15320.on)\n            {\n                _15743 = _15320.f90;\n            }\n            else\n            {\n                _15743 = 1.0f;\n            }\n            float _15751;\n            if (_15320.on)\n            {\n                _15751 = _15320.base_scale;\n            }\n            else\n            {\n                _15751 = 1.0f;\n            }\n            Surface _16411 = { _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165, _16166, _16167, _16168, _16169, _16170, _16171, _16172 };\n            Surface param_82 = _16411;\n            float3 param_83 = _15241;\n            float3 param_84 = _15163;\n            float param_85 = _15268;\n            float3 param_86 = f0;\n            float param_87 = _15743;\n            float param_88 = _15751;\n            float param_89 = _15288;\n            float param_90 = fa_tr_blend;\n            float3 _15775 = fa_transmitted(param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, param_90);\n            fa_tr_blend = param_90;\n            lit += _15775;\n        }\n        result = lit;\n    }\n    float3 _15782 = result;\n    float3 _15783 = _15782 + _16153;\n    result = _15783;\n    float3 param_91 = _15783;\n    float3 param_92 = fa_world_pos;\n    float3 _15789 = fa_shadow_debug(param_91, param_92);\n    result = _15789;\n    float3 param_93 = _15789;\n    result = fa_pv_debug(param_93);\n    bool _15795 = _859_fa_fog.w > 0.0f;\n    bool _15802;\n    if (!_15795)\n    {\n        _15802 = _859_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15802 = _15795;\n    }\n    if (_15802)\n    {\n        bool _15818;\n        if (_15142)\n        {\n            _15818 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n        }\n        else\n        {\n            _15818 = _15142;\n        }\n        float4 _15819;\n        if (_15818)\n        {\n            _15819 = _859_fa_camera_pos_r;\n        }\n        else\n        {\n            _15819 = _859_fa_camera_pos;\n        }\n        float3 _15829 = fa_world_pos - _15819.xyz;\n        float _15835 = dot(_15829, _859_fa_fog_c.xyz);\n        bool _15839 = _859_fa_fog_c.w > 0.5f;\n        float _15840;\n        if (_15839)\n        {\n            _15840 = _15835;\n        }\n        else\n        {\n            _15840 = length(_15829);\n        }\n        float _15852 = _15840 - _859_fa_fog_b.x;\n        if (_15852 > 0.0f)\n        {\n            float _15861 = _859_fa_fog.w * _15852;\n            float tau = _15861 * _15861;\n            if (_859_fa_fog_b.y > 0.0f)\n            {\n                float _15877;\n                if (_15839)\n                {\n                    _15877 = fa_world_pos.y - (_859_fa_fog_c.y * _15835);\n                }\n                else\n                {\n                    bool _15897;\n                    if (_15142)\n                    {\n                        _15897 = gl_FragCoord.x >= _859_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15897 = _15142;\n                    }\n                    float4 _15898;\n                    if (_15897)\n                    {\n                        _15898 = _859_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15898 = _859_fa_camera_pos;\n                    }\n                    _15877 = _15898.y;\n                }\n                float _15917 = lerp(_15877, fa_world_pos.y, clamp(_859_fa_fog_b.x / _15840, 0.0f, 1.0f));\n                float _15921 = fa_world_pos.y - _15917;\n                float _15926 = _15917 - _859_fa_fog_b.z;\n                float _15931 = fa_world_pos.y - _859_fa_fog_b.z;\n                bool _15934 = _15926 <= 0.0f;\n                bool _15935 = !_15934;\n                bool _15941;\n                if (_15935)\n                {\n                    _15941 = _859_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15941 = _15934;\n                }\n                float _15942;\n                if (_15941)\n                {\n                    _15942 = _859_fa_fog_b.y;\n                }\n                else\n                {\n                    _15942 = _859_fa_fog_b.y * exp(-min(_859_fa_fog_b.w * _15926, 80.0f));\n                }\n                bool _15969;\n                if (_15935)\n                {\n                    _15969 = _859_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15969 = _15934;\n                }\n                float _15970;\n                if (_15969)\n                {\n                    _15970 = _859_fa_fog_b.y * _15926;\n                }\n                else\n                {\n                    _15970 = (_859_fa_fog_b.y * (1.0f - exp(-min(_859_fa_fog_b.w * _15926, 80.0f)))) / _859_fa_fog_b.w;\n                }\n                bool _15995 = _15931 <= 0.0f;\n                bool _16002;\n                if (!_15995)\n                {\n                    _16002 = _859_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16002 = _15995;\n                }\n                float _16003;\n                if (_16002)\n                {\n                    _16003 = _859_fa_fog_b.y * _15931;\n                }\n                else\n                {\n                    _16003 = (_859_fa_fog_b.y * (1.0f - exp(-min(_859_fa_fog_b.w * _15931, 80.0f)))) / _859_fa_fog_b.w;\n                }\n                float _16030;\n                if (abs(_15921) < 0.001000000047497451305389404296875f)\n                {\n                    _16030 = _15942;\n                }\n                else\n                {\n                    _16030 = (_16003 - _15970) / _15921;\n                }\n                tau += (_15852 * max(_16030, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_859_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15840 - _859_fa_retro_b.x) / max(_859_fa_retro_b.y - _859_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _859_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _16078 = fa_tr_blend;\n    float _16081 = max(_16078, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _16081;\n    if (_16081 > 0.0f)\n    {\n        float _16087 = 1.0f - fa_tr_blend;\n        result /= _16087.xxx;\n        _16148 *= _16087;\n    }\n    if (_859_fa_retro.x > 0.0f)\n    {\n        float3 param_94 = result;\n        float3 _16104 = fa_retro_depth(param_94);\n        result = _16104;\n    }\n    fa_frag_color = float4(result, _16148);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_859",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2721",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10682",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _809 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _809;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _816 = _623.world_pos;\n    fa_world_pos = _816;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_816, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _829 = clip;\n        inside = _829.w + (_670 * _829.x);\n        _829.x = (0.5f * _829.x) + ((0.5f * _670) * _829.w);\n        clip = _829;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_859",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2721",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10682",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
    "mesh_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _777 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _777;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _784 = _596.world_pos;\n    fa_world_pos = _784;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_784, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _801 = clip;\n        inside = _801.w + (_643 * _801.x);\n        _801.x = (0.5f * _801.x) + ((0.5f * _643) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_859",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2721",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10682",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1081 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1081;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1088 = _882.world_pos;\n    fa_world_pos = _1088;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1088, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1113 = clip;\n        inside = _1113.w + (_929 * _1113.x);\n        _1113.x = (0.5f * _1113.x) + ((0.5f * _929) * _1113.w);\n        clip = _1113;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_859",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2721",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10682",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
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
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _641 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _641;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _648 = _391.world_pos;\n    float4 _401 = float4(_648, 1.0f);\n    fa_world_pos = _648;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_648 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _197_fa_camera_pos : packoffset(c0);\n    float4 _197_fa_ambient : packoffset(c1);\n    float4 _197_fa_base_color : packoffset(c2);\n    float4 _197_fa_emissive : packoffset(c3);\n    float4 _197_fa_model_emissive : packoffset(c4);\n    float4 _197_fa_pbr : packoffset(c5);\n    float4 _197_fa_maps : packoffset(c6);\n    float4 _197_fa_fog : packoffset(c7);\n    float4 _197_fa_fog_b : packoffset(c8);\n    float4 _197_fa_fog_c : packoffset(c9);\n    float4 _197_fa_counts : packoffset(c10);\n    float4 _197_fa_env_sky : packoffset(c11);\n    float4 _197_fa_env_horizon : packoffset(c12);\n    float4 _197_fa_time : packoffset(c13);\n    float4 _197_fa_cl_vpx : packoffset(c14);\n    float4 _197_fa_cl_vpy : packoffset(c15);\n    float4 _197_fa_cl_vpw : packoffset(c16);\n    float4 _197_fa_cl_fwd : packoffset(c17);\n    float4 _197_fa_cl_grid : packoffset(c18);\n    float4 _197_fa_cl_info : packoffset(c19);\n    float4 _197_fa_layers_a : packoffset(c20);\n    float4 _197_fa_layers_b : packoffset(c21);\n    float4 _197_fa_layers_c : packoffset(c22);\n    float4 _197_fa_layers_d : packoffset(c23);\n    float4 _197_fa_ct_a : packoffset(c24);\n    float4 _197_fa_ct_b : packoffset(c25);\n    float4 _197_fa_ct_vpx : packoffset(c26);\n    float4 _197_fa_ct_vpy : packoffset(c27);\n    float4 _197_fa_ct_vpw : packoffset(c28);\n    float4 _197_fa_ct_fwd : packoffset(c29);\n    float4 _197_fa_tr_a : packoffset(c30);\n    float4 _197_fa_tr_b : packoffset(c31);\n    float4 _197_fa_probe_sh[9] : packoffset(c32);\n    float4 _197_fa_atlas : packoffset(c41);\n    float4 _197_fa_rpa_tile : packoffset(c42);\n    float4 _197_fa_rpa_pos : packoffset(c43);\n    float4 _197_fa_rpa_bx : packoffset(c44);\n    float4 _197_fa_rpa_by : packoffset(c45);\n    float4 _197_fa_rpa_bz : packoffset(c46);\n    float4 _197_fa_rpb_tile : packoffset(c47);\n    float4 _197_fa_rpb_pos : packoffset(c48);\n    float4 _197_fa_rpb_bx : packoffset(c49);\n    float4 _197_fa_rpb_by : packoffset(c50);\n    float4 _197_fa_rpb_bz : packoffset(c51);\n    float4 _197_fa_gi : packoffset(c52);\n    float4 _197_fa_gi_px : packoffset(c53);\n    float4 _197_fa_pv : packoffset(c54);\n    float4 _197_fa_retro : packoffset(c55);\n    float4 _197_fa_retro_b : packoffset(c56);\n    float4 _197_fa_layers_e : packoffset(c57);\n    float4 _197_fa_layers_f : packoffset(c58);\n    float4 _197_fa_leaf_a : packoffset(c59);\n    float4 _197_fa_leaf_b : packoffset(c60);\n    float4 _197_fa_weather : packoffset(c61);\n    float4 _197_fa_weather2 : packoffset(c62);\n    float4 _197_fa_vt[5] : packoffset(c63);\n    float4 _197_fa_weather3 : packoffset(c68);\n    float4 _197_fa_weather4 : packoffset(c69);\n    float4 _197_fa_camera_pos_r : packoffset(c70);\n    float4 _197_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _686_alphaCutoff : packoffset(c0);\n    float _686_fa_pad0 : packoffset(c0.y);\n    float _686_fa_pad1 : packoffset(c0.z);\n    float _686_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _760;\n    if (_197_fa_retro_b.z > 0.5f)\n    {\n        _760 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _760 = uv;\n    }\n    return _760;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _289;\n    if (info.x < 0.0f)\n    {\n        _289 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _289 = info.x;\n    }\n    int _301 = int(_289);\n    int param = _301 + (level >> 1);\n    float4 _308 = fa_vt_texel(param);\n    float2 _313;\n    if ((level & 1) == 0)\n    {\n        _313 = _308.xy;\n    }\n    else\n    {\n        _313 = _308.zw;\n    }\n    float2 _334 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _337 = frac(uv);\n    float2 _352 = min(floor((_337 * _334) * 0.0078125f.xx), ceil(_334 * 0.0078125f.xx) - 1.0f.xx);\n    int _368 = (int(_313.x) + (int(_352.y) * int(_313.y))) + int(_352.x);\n    int param_1 = (_301 + 8) + (_368 >> 2);\n    float4 _377 = fa_vt_texel(param_1);\n    int _380 = _368 & 3;\n    float _384;\n    if (_380 == 0)\n    {\n        _384 = _377.x;\n    }\n    else\n    {\n        float _392;\n        if (_380 == 1)\n        {\n            _392 = _377.y;\n        }\n        else\n        {\n            float _400;\n            if (_380 == 2)\n            {\n                _400 = _377.z;\n            }\n            else\n            {\n                _400 = _377.w;\n            }\n            _392 = _400;\n        }\n        _384 = _392;\n    }\n    float _414 = max(_384 - 1.0f, 0.0f);\n    float _419 = floor(_414 * 0.000244140625f);\n    float _424 = _414 - (_419 * 4096.0f);\n    float _429 = floor(_424 * 0.015625f);\n    int _439 = int(_419);\n    float2 _450 = float2(max((int2(info.yz + 0.5f.xx) >> _439.xx), int2(1, 1)));\n    return float4((((float2(_424 - (_429 * 64.0f), _429) * 136.0f) + 4.0f.xx) + clamp((_337 * _450) - (min(float2(int2(_352 + 0.5f.xx) >> max((_439 - level), 0).xx), ceil(_450 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _450 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _510 = dx * info.yz;\n    float2 _515 = dy * info.yz;\n    float _519 = dot(_510, _510);\n    float _523 = dot(_515, _515);\n    float _545 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _555 = clamp((0.5f * log2(max(max(min(_519, _523), max(_519, _523) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _545);\n    float _558 = floor(_555);\n    weight = _555 - _558;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_558);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_558 + 1.0f, _545));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _585 = dx * tap.zw;\n    float2 _590 = dy * tap.zw;\n    float _598 = max(length(_585), length(_590)) * side;\n    float _602;\n    if (_598 > 4.0f)\n    {\n        _602 = 4.0f / _598;\n    }\n    else\n    {\n        _602 = 1.0f;\n    }\n    return float4(_585 * _602, _590 * _602);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _644 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _650 = min(_644, 128.0f.xx - _644);\n    float3 _665 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _674 = (min(_650.x, _650.y) < 2.0f).xxx;\n    return float4(float3(_674.x ? 0.0f.xxx.x : _665.x, _674.y ? 0.0f.xxx.y : _665.y, _674.z ? 0.0f.xxx.z : _665.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _744 = fa_linear_to_srgb(param);\n        c = _744;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _752 = fa_srgb_to_linear(param_1);\n            c = _752;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = i.world_normal;\n    }\n    else\n    {\n        _117 = -i.world_normal;\n    }\n    float3 _141 = normalize(i.world_tangent.xyz - (_117 * dot(_117, i.world_tangent.xyz)));\n    float3 _169 = normalize(((_141 * m.x) + ((cross(_117, _141) * i.world_tangent.w) * m.y)) + (_117 * m.z));\n    float3 _172;\n    if (i.front_facing)\n    {\n        _172 = _169;\n    }\n    else\n    {\n        _172 = -_169;\n    }\n    return _172;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _784 = ddx(i.uv);\n    float2 _788 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_197_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _197_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _784;\n        float2 param_3 = _788;\n        float param_4 = _197_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _784;\n        float2 param_9 = _788;\n        float4 param_10 = param_5;\n        float param_11 = _197_fa_vt[0].w;\n        float4 _830 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _784;\n        float2 param_13 = _788;\n        float4 param_14 = param_6;\n        float param_15 = _197_fa_vt[0].w;\n        float4 _841 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _830.xy, _830.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _841.xy, _841.zw), param_7.xxxx);\n        if (_197_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _197_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _197_fa_env_horizon.w);\n    }\n    float param_19 = _197_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _900 = fa_tex_fix(param_21, param_22);\n    float4 _2013 = base_t;\n    _2013.x = _900.x;\n    _2013.y = _900.y;\n    _2013.z = _900.z;\n    base_t = _2013;\n    float4 _915 = (_2013 * _197_fa_base_color) * i.vertex_color;\n    float3 _1945 = i.world_normal;\n    float2 _1968 = 0.0f.xx;\n    if (_197_fa_maps.z > 0.5f)\n    {\n        float2 _937 = ddx(i.uv);\n        float2 _941 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_197_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _197_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _937;\n            float2 param_26 = _941;\n            float param_27 = _197_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _937;\n            float2 param_32 = _941;\n            float4 param_33 = param_28;\n            float param_34 = _197_fa_vt[1].w;\n            float4 _980 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _937;\n            float2 param_36 = _941;\n            float4 param_37 = param_29;\n            float param_38 = _197_fa_vt[1].w;\n            float4 _991 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _980.xy, _980.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _991.xy, _991.zw), param_30.xxxx);\n            if (_197_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _197_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _197_fa_env_horizon.w);\n        }\n        float param_42 = _197_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1050 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1050 * 2.0f) - 1.0f.xxx;\n        bool _1057 = _197_fa_layers_f.w > 0.5f;\n        bool _1064;\n        if (_1057)\n        {\n            _1064 = _197_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1064 = _1057;\n        }\n        if (_1064)\n        {\n            _1968 = m.xy;\n        }\n        else\n        {\n            float3 _1073 = m;\n            float2 _1075 = _1073.xy * _197_fa_maps.x;\n            float3 _2022 = _1073;\n            _2022.x = _1075.x;\n            _2022.y = _1075.y;\n            m = _2022;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2022;\n            _1945 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1089 = ddx(i.uv);\n    float2 _1093 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_197_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _197_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1089;\n        float2 param_51 = _1093;\n        float param_52 = _197_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1089;\n        float2 param_57 = _1093;\n        float4 param_58 = param_53;\n        float param_59 = _197_fa_vt[2].w;\n        float4 _1132 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1089;\n        float2 param_61 = _1093;\n        float4 param_62 = param_54;\n        float param_63 = _197_fa_vt[2].w;\n        float4 _1143 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1132.xy, _1132.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1143.xy, _1143.zw), param_55.xxxx);\n        if (_197_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _197_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _197_fa_env_horizon.w);\n    }\n    float param_67 = _197_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1201 = fa_tex_fix(param_69, param_70);\n    float4 _2026 = mrt;\n    _2026.x = _1201.x;\n    _2026.y = _1201.y;\n    _2026.z = _1201.z;\n    mrt = _2026;\n    float2 _1227 = ddx(i.uv);\n    float2 _1231 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_197_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _197_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1227;\n        float2 param_74 = _1231;\n        float param_75 = _197_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1227;\n        float2 param_80 = _1231;\n        float4 param_81 = param_76;\n        float param_82 = _197_fa_vt[3].w;\n        float4 _1270 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1227;\n        float2 param_84 = _1231;\n        float4 param_85 = param_77;\n        float param_86 = _197_fa_vt[3].w;\n        float4 _1281 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1270.xy, _1270.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1281.xy, _1281.zw), param_78.xxxx);\n        if (_197_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _197_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _197_fa_env_horizon.w);\n    }\n    float param_90 = _197_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1341 = fa_tex_fix(param_92, param_93);\n    float2 _1353 = ddx(i.uv);\n    float2 _1357 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_197_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _197_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1353;\n        float2 param_97 = _1357;\n        float param_98 = _197_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1353;\n        float2 param_103 = _1357;\n        float4 param_104 = param_99;\n        float param_105 = _197_fa_vt[4].w;\n        float4 _1396 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1353;\n        float2 param_107 = _1357;\n        float4 param_108 = param_100;\n        float param_109 = _197_fa_vt[4].w;\n        float4 _1407 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1396.xy, _1396.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1407.xy, _1407.zw), param_101.xxxx);\n        if (_197_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _197_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _197_fa_env_horizon.w);\n    }\n    if (_197_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _197_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1477 = fa_tex_fix(param_115, param_116);\n    float _1950 = _197_fa_layers_a.x;\n    float _1951 = _197_fa_layers_a.y;\n    float _1954 = _197_fa_layers_a.z;\n    float _1953 = _197_fa_layers_b.w;\n    float _1956 = _197_fa_layers_c.x;\n    if (_197_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_197_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1950 *= _1341.y;\n            _1951 *= _1341.z;\n            _1953 *= occ_t.w;\n        }\n        if (_197_fa_layers_c.z > 1.5f)\n        {\n            _1954 *= mrt.x;\n            _1956 *= mrt.w;\n        }\n    }\n    Surface _1995 = { _915.xyz, _915.w, _1945, clamp(_197_fa_pbr.x * _1201.z, 0.0f, 1.0f), clamp(_197_fa_pbr.y * _1201.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_197_fa_maps.y * (_1341.x - 1.0f)), _197_fa_emissive.xyz + (_197_fa_model_emissive.xyz * _1477), _1950, _1951, _197_fa_layers_b.xyz, _1953, _1954, _197_fa_layers_a.w, _1956, _197_fa_layers_c.y, _197_fa_layers_d.xyz, _197_fa_tr_a.x, _197_fa_tr_a.y, _197_fa_tr_b.xyz, _197_fa_tr_a.z, _197_fa_layers_e.x, _197_fa_layers_e.y, _197_fa_layers_e.z, _197_fa_layers_f.xyz, _197_fa_layers_e.w, _1968 };\n    return _1995;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _686_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _203;\n    if (gl_FragCoord.x >= _197_fa_stereo_px.x)\n    {\n        _203 = _197_fa_stereo_px.x;\n    }\n    else\n    {\n        _203 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_203, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_197_fa_gi.w != 0.0f)\n    {\n        float _231 = fa_dither_noise();\n        bool _234;\n        if (_197_fa_gi.w > 0.0f)\n        {\n            _234 = _231 >= _197_fa_gi.w;\n        }\n        else\n        {\n            _234 = _231 < (-_197_fa_gi.w);\n        }\n        if (_234)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1816 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1816 = -_1816;\n    }\n    float2 param = fa_uv;\n    float2 _1645 = fa_retro_uv(param);\n    bool _1652 = _197_fa_stereo_px.x > 0.0f;\n    bool _1660;\n    if (_1652)\n    {\n        _1660 = gl_FragCoord.x >= _197_fa_stereo_px.x;\n    }\n    else\n    {\n        _1660 = _1652;\n    }\n    float4 _1661;\n    if (_1660)\n    {\n        _1661 = _197_fa_camera_pos_r;\n    }\n    else\n    {\n        _1661 = _197_fa_camera_pos;\n    }\n    float3 _1674 = normalize(_1661.xyz - fa_world_pos);\n    SurfaceInput _1829 = { fa_world_pos, _1816, fa_world_tangent, _1645, fa_vertex_color, _1674, gl_FrontFacing };\n    SurfaceInput param_1 = _1829;\n    Surface _1679 = fa_standard_surface(param_1);\n    float3 _1840 = _1679.normal;\n    SurfaceInput _1837 = { fa_world_pos, _1816, fa_world_tangent, _1645, fa_vertex_color, _1674, gl_FrontFacing };\n    SurfaceInput param_2 = _1837;\n    Surface param_3 = _1679;\n    surface(param_2, param_3);\n    _1840 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1689 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _1695 = normalize(_1840);\n    float3 _1710 = normalize(float3(dot(fa_pre_r0, _1695), dot(fa_pre_r1, _1695), dot(fa_pre_r2, _1695)));\n    float _1722 = _1710.z;\n    float2 e = _1710.xy / ((abs(_1710.x) + abs(_1710.y)) + abs(_1722)).xx;\n    if (_1722 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1765 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1772;\n    if (_1765)\n    {\n        _1772 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1772 = _1765;\n    }\n    if (_1772)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_197",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_686",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1138 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1138;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1145 = _870.world_pos;\n    float4 _880 = float4(_1145, 1.0f);\n    fa_world_pos = _1145;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1145 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_686",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1174 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1174;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1181 = _902.world_pos;\n    float4 _912 = float4(_1181, 1.0f);\n    fa_world_pos = _1181;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1181 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_197",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_686",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1640 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1640;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1647 = _1348.world_pos;\n    float4 _1358 = float4(_1647, 1.0f);\n    fa_world_pos = _1647;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1647 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_686",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _332 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _332;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _315 = _264.world_pos;\n    fa_world_pos = _315;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_315, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _691_fa_camera_pos : packoffset(c0);\n    float4 _691_fa_ambient : packoffset(c1);\n    float4 _691_fa_base_color : packoffset(c2);\n    float4 _691_fa_emissive : packoffset(c3);\n    float4 _691_fa_model_emissive : packoffset(c4);\n    float4 _691_fa_pbr : packoffset(c5);\n    float4 _691_fa_maps : packoffset(c6);\n    float4 _691_fa_fog : packoffset(c7);\n    float4 _691_fa_fog_b : packoffset(c8);\n    float4 _691_fa_fog_c : packoffset(c9);\n    float4 _691_fa_counts : packoffset(c10);\n    float4 _691_fa_env_sky : packoffset(c11);\n    float4 _691_fa_env_horizon : packoffset(c12);\n    float4 _691_fa_time : packoffset(c13);\n    float4 _691_fa_cl_vpx : packoffset(c14);\n    float4 _691_fa_cl_vpy : packoffset(c15);\n    float4 _691_fa_cl_vpw : packoffset(c16);\n    float4 _691_fa_cl_fwd : packoffset(c17);\n    float4 _691_fa_cl_grid : packoffset(c18);\n    float4 _691_fa_cl_info : packoffset(c19);\n    float4 _691_fa_layers_a : packoffset(c20);\n    float4 _691_fa_layers_b : packoffset(c21);\n    float4 _691_fa_layers_c : packoffset(c22);\n    float4 _691_fa_layers_d : packoffset(c23);\n    float4 _691_fa_ct_a : packoffset(c24);\n    float4 _691_fa_ct_b : packoffset(c25);\n    float4 _691_fa_ct_vpx : packoffset(c26);\n    float4 _691_fa_ct_vpy : packoffset(c27);\n    float4 _691_fa_ct_vpw : packoffset(c28);\n    float4 _691_fa_ct_fwd : packoffset(c29);\n    float4 _691_fa_tr_a : packoffset(c30);\n    float4 _691_fa_tr_b : packoffset(c31);\n    float4 _691_fa_probe_sh[9] : packoffset(c32);\n    float4 _691_fa_atlas : packoffset(c41);\n    float4 _691_fa_rpa_tile : packoffset(c42);\n    float4 _691_fa_rpa_pos : packoffset(c43);\n    float4 _691_fa_rpa_bx : packoffset(c44);\n    float4 _691_fa_rpa_by : packoffset(c45);\n    float4 _691_fa_rpa_bz : packoffset(c46);\n    float4 _691_fa_rpb_tile : packoffset(c47);\n    float4 _691_fa_rpb_pos : packoffset(c48);\n    float4 _691_fa_rpb_bx : packoffset(c49);\n    float4 _691_fa_rpb_by : packoffset(c50);\n    float4 _691_fa_rpb_bz : packoffset(c51);\n    float4 _691_fa_gi : packoffset(c52);\n    float4 _691_fa_gi_px : packoffset(c53);\n    float4 _691_fa_pv : packoffset(c54);\n    float4 _691_fa_retro : packoffset(c55);\n    float4 _691_fa_retro_b : packoffset(c56);\n    float4 _691_fa_layers_e : packoffset(c57);\n    float4 _691_fa_layers_f : packoffset(c58);\n    float4 _691_fa_leaf_a : packoffset(c59);\n    float4 _691_fa_leaf_b : packoffset(c60);\n    float4 _691_fa_weather : packoffset(c61);\n    float4 _691_fa_weather2 : packoffset(c62);\n    float4 _691_fa_vt[5] : packoffset(c63);\n    float4 _691_fa_weather3 : packoffset(c68);\n    float4 _691_fa_weather4 : packoffset(c69);\n    float4 _691_fa_camera_pos_r : packoffset(c70);\n    float4 _691_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _1704_alphaCutoff : packoffset(c0);\n    float _1704_fa_pad0 : packoffset(c0.y);\n    float _1704_fa_pad1 : packoffset(c0.z);\n    float _1704_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_hash_pos;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _214;\n    if (info.x < 0.0f)\n    {\n        _214 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _214 = info.x;\n    }\n    int _226 = int(_214);\n    int param = _226 + (level >> 1);\n    float4 _233 = fa_vt_texel(param);\n    float2 _238;\n    if ((level & 1) == 0)\n    {\n        _238 = _233.xy;\n    }\n    else\n    {\n        _238 = _233.zw;\n    }\n    float2 _259 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _262 = frac(uv);\n    float2 _277 = min(floor((_262 * _259) * 0.0078125f.xx), ceil(_259 * 0.0078125f.xx) - 1.0f.xx);\n    int _293 = (int(_238.x) + (int(_277.y) * int(_238.y))) + int(_277.x);\n    int param_1 = (_226 + 8) + (_293 >> 2);\n    float4 _302 = fa_vt_texel(param_1);\n    int _305 = _293 & 3;\n    float _309;\n    if (_305 == 0)\n    {\n        _309 = _302.x;\n    }\n    else\n    {\n        float _317;\n        if (_305 == 1)\n        {\n            _317 = _302.y;\n        }\n        else\n        {\n            float _325;\n            if (_305 == 2)\n            {\n                _325 = _302.z;\n            }\n            else\n            {\n                _325 = _302.w;\n            }\n            _317 = _325;\n        }\n        _309 = _317;\n    }\n    float _339 = max(_309 - 1.0f, 0.0f);\n    float _344 = floor(_339 * 0.000244140625f);\n    float _349 = _339 - (_344 * 4096.0f);\n    float _354 = floor(_349 * 0.015625f);\n    int _364 = int(_344);\n    float2 _375 = float2(max((int2(info.yz + 0.5f.xx) >> _364.xx), int2(1, 1)));\n    return float4((((float2(_349 - (_354 * 64.0f), _354) * 136.0f) + 4.0f.xx) + clamp((_262 * _375) - (min(float2(int2(_277 + 0.5f.xx) >> max((_364 - level), 0).xx), ceil(_375 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _375 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _435 = dx * info.yz;\n    float2 _440 = dy * info.yz;\n    float _444 = dot(_435, _435);\n    float _448 = dot(_440, _440);\n    float _470 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _480 = clamp((0.5f * log2(max(max(min(_444, _448), max(_444, _448) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _470);\n    float _483 = floor(_480);\n    weight = _480 - _483;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_483);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_483 + 1.0f, _470));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _510 = dx * tap.zw;\n    float2 _515 = dy * tap.zw;\n    float _523 = max(length(_510), length(_515)) * side;\n    float _527;\n    if (_523 > 4.0f)\n    {\n        _527 = 4.0f / _523;\n    }\n    else\n    {\n        _527 = 1.0f;\n    }\n    return float4(_510 * _527, _515 * _527);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _569 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _575 = min(_569, 128.0f.xx - _569);\n    float3 _590 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _599 = (min(_575.x, _575.y) < 2.0f).xxx;\n    return float4(float3(_599.x ? 0.0f.xxx.x : _590.x, _599.y ? 0.0f.xxx.y : _590.y, _599.z ? 0.0f.xxx.z : _590.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _656 = fa_linear_to_srgb(param);\n        c = _656;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _664 = fa_srgb_to_linear(param_1);\n            c = _664;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _680 = ddx(i.uv);\n    float2 _684 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_691_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _691_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _680;\n        float2 param_3 = _684;\n        float param_4 = _691_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _680;\n        float2 param_9 = _684;\n        float4 param_10 = param_5;\n        float param_11 = _691_fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _680;\n        float2 param_13 = _684;\n        float4 param_14 = param_6;\n        float param_15 = _691_fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _734.xy, _734.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _745.xy, _745.zw), param_7.xxxx);\n        if (_691_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _691_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_19 = _691_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1940 = base_t;\n    _1940.x = _804.x;\n    _1940.y = _804.y;\n    _1940.z = _804.z;\n    base_t = _1940;\n    float4 _819 = (_1940 * _691_fa_base_color) * i.vertex_color;\n    float3 _1878 = i.world_normal;\n    float2 _1901 = 0.0f.xx;\n    if (_691_fa_maps.z > 0.5f)\n    {\n        float2 _841 = ddx(i.uv);\n        float2 _845 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_691_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _691_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _691_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _691_fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _691_fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _884.xy, _884.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _895.xy, _895.zw), param_30.xxxx);\n            if (_691_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _691_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n        }\n        float param_42 = _691_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0f) - 1.0f.xxx;\n        bool _961 = _691_fa_layers_f.w > 0.5f;\n        bool _968;\n        if (_961)\n        {\n            _968 = _691_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1901 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _691_fa_maps.x;\n            float3 _1949 = _977;\n            _1949.x = _979.x;\n            _1949.y = _979.y;\n            m = _1949;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1949;\n            _1878 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = ddx(i.uv);\n    float2 _997 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_691_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _691_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _691_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _691_fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _691_fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1036.xy, _1036.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1047.xy, _1047.zw), param_55.xxxx);\n        if (_691_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _691_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_67 = _691_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1953 = mrt;\n    _1953.x = _1105.x;\n    _1953.y = _1105.y;\n    _1953.z = _1105.z;\n    mrt = _1953;\n    float2 _1131 = ddx(i.uv);\n    float2 _1135 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_691_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _691_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _691_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _691_fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _691_fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1174.xy, _1174.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1185.xy, _1185.zw), param_78.xxxx);\n        if (_691_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _691_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    float param_90 = _691_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = ddx(i.uv);\n    float2 _1261 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_691_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _691_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _691_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _691_fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _691_fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1300.xy, _1300.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1311.xy, _1311.zw), param_101.xxxx);\n        if (_691_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _691_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _691_fa_env_horizon.w);\n    }\n    if (_691_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _691_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1382 = fa_tex_fix(param_115, param_116);\n    float _1883 = _691_fa_layers_a.x;\n    float _1884 = _691_fa_layers_a.y;\n    float _1887 = _691_fa_layers_a.z;\n    float _1886 = _691_fa_layers_b.w;\n    float _1889 = _691_fa_layers_c.x;\n    if (_691_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_691_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1883 *= _1245.y;\n            _1884 *= _1245.z;\n            _1886 *= occ_t.w;\n        }\n        if (_691_fa_layers_c.z > 1.5f)\n        {\n            _1887 *= mrt.x;\n            _1889 *= mrt.w;\n        }\n    }\n    Surface _1928 = { _819.xyz, _819.w, _1878, clamp(_691_fa_pbr.x * _1105.z, 0.0f, 1.0f), clamp(_691_fa_pbr.y * _1105.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_691_fa_maps.y * (_1245.x - 1.0f)), _691_fa_emissive.xyz + (_691_fa_model_emissive.xyz * _1382), _1883, _1884, _691_fa_layers_b.xyz, _1886, _1887, _691_fa_layers_a.w, _1889, _691_fa_layers_c.y, _691_fa_layers_d.xyz, _691_fa_tr_a.x, _691_fa_tr_a.y, _691_fa_tr_b.xyz, _691_fa_tr_a.z, _691_fa_layers_e.x, _691_fa_layers_e.y, _691_fa_layers_e.z, _691_fa_layers_f.xyz, _691_fa_layers_e.w, _1901 };\n    return _1928;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_shadow_hash3(inout float3 p)\n{\n    p = frac(p * 0.103100001811981201171875f);\n    p += dot(p, p.zyx + 31.31999969482421875f.xxx).xxx;\n    return frac((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    float3 _1541 = ddx(fa_hash_pos);\n    float3 _1544 = ddy(fa_hash_pos);\n    float _1549 = log2(max(max(length(_1541), length(_1544)), 9.9999999747524270787835121154785e-07f));\n    float _1552 = frac(_1549);\n    float3 _1561 = fa_hash_pos * exp2(-floor(_1549));\n    float3 param = floor(_1561 + 0.37000000476837158203125f.xxx);\n    float _1567 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_1561 * 0.5f) + 0.37000000476837158203125f.xxx);\n    float _1576 = fa_shadow_hash3(param_1);\n    float _1578 = lerp(_1567, _1576, _1552);\n    float _1585 = clamp(min(_1552, 1.0f - _1552), 9.9999997473787516355514526367188e-05f, 0.5f);\n    if (_1578 < _1585)\n    {\n        return (_1578 * _1578) / ((2.0f * _1585) * (1.0f - _1585));\n    }\n    float _1603 = 1.0f - _1585;\n    if (_1578 < _1603)\n    {\n        return (_1578 - (0.5f * _1585)) / _1603;\n    }\n    float _1616 = 1.0f - _1578;\n    return 1.0f - ((_1616 * _1616) / ((2.0f * _1585) * _1603));\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _1749 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1749 = -_1749;\n    }\n    bool _1665 = _691_fa_stereo_px.x > 0.0f;\n    bool _1675;\n    if (_1665)\n    {\n        _1675 = gl_FragCoord.x >= _691_fa_stereo_px.x;\n    }\n    else\n    {\n        _1675 = _1665;\n    }\n    float4 _1676;\n    if (_1675)\n    {\n        _1676 = _691_fa_camera_pos_r;\n    }\n    else\n    {\n        _1676 = _691_fa_camera_pos;\n    }\n    float3 _1689 = normalize(_1676.xyz - fa_world_pos);\n    SurfaceInput _1762 = { fa_world_pos, _1749, fa_world_tangent, fa_uv, fa_vertex_color, _1689, gl_FrontFacing };\n    SurfaceInput param = _1762;\n    Surface _1694 = fa_standard_surface(param);\n    float _1772 = _1694.alpha;\n    SurfaceInput _1770 = { fa_world_pos, _1749, fa_world_tangent, fa_uv, fa_vertex_color, _1689, gl_FrontFacing };\n    SurfaceInput param_1 = _1770;\n    Surface param_2 = _1694;\n    surface(param_1, param_2);\n    _1772 = param_2.alpha;\n    float threshold = _1704_alphaCutoff;\n    float _1708 = fa_shadow_threshold();\n    if (_691_fa_layers_c.w > 1.5f)\n    {\n        threshold += ((((_1708 * 0.99800002574920654296875f) + (-0.499000012874603271484375f)) * 2.0f) * min(_1704_alphaCutoff, 1.0f - _1704_alphaCutoff));\n    }\n    if (_1772 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_hash_pos = stage_input.fa_hash_pos;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_162",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1704",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _196_fa_view_proj : packoffset(c0);\n    row_major float4x4 _196_fa_light_vp : packoffset(c4);\n    float4 _196_fa_uv_scale : packoffset(c8);\n    float4 _196_fa_time : packoffset(c9);\n    float4 _196_fa_lm_so : packoffset(c10);\n    float4 _196_fa_retro : packoffset(c11);\n    float4 _196_fa_weather : packoffset(c12);\n    float4 _196_fa_weather2 : packoffset(c13);\n    float4 _196_fa_wind_a : packoffset(c14);\n    float4 _196_fa_wind_b : packoffset(c15);\n    row_major float4x4 _196_fa_view_proj_r : packoffset(c16);\n    float4 _196_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _282_fa_skin_info : packoffset(c0);\n    float4 _282_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _268;\n    if (h <= (-3))\n    {\n        _268 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _268 = h;\n    }\n    return _268;\n}\n\nint fa_morph_header()\n{\n    int param = int(_282_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _292 = fa_morph_header();\n    if (_292 < 0)\n    {\n        return;\n    }\n    int param = _292;\n    float4 _301 = fa_pal_texel(param);\n    int _307 = min(int(_301.x), 64);\n    int _311 = int(_301.y);\n    int _316 = max(int(_301.z), 1);\n    int _320 = int(_301.w);\n    int _323 = _320 & 1;\n    int _324 = 1 + _323;\n    int _328 = _324 + ((_320 >> 1) & 1);\n    if (gl_VertexIndex >= _311)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _368;\n    for (int i = 0; i < _307; i++)\n    {\n        int param_1 = (_292 + 1) + (i >> 1);\n        float4 _363 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _368 = _363.xy;\n        }\n        else\n        {\n            _368 = _363.zw;\n        }\n        int _386 = ((int(_368.x) * _311) + gl_VertexIndex) * _328;\n        int param_2 = _386;\n        int param_3 = _316;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _368.y);\n        if (shading)\n        {\n            if (_323 != 0)\n            {\n                int param_4 = _386 + 1;\n                int param_5 = _316;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _368.y);\n            }\n            if ((_320 & 2) != 0)\n            {\n                int param_6 = _386 + _324;\n                int param_7 = _316;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _368.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _445 = tangent;\n    float3 _447 = _445.xyz + dt;\n    tangent.x = _447.x;\n    tangent.y = _447.y;\n    tangent.z = _447.z;\n    bool _461;\n    if (shading)\n    {\n        _461 = int(_282_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _461 = shading;\n    }\n    if (_461)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_320 & 2) != 0)\n        {\n            float4 _477 = tangent;\n            float4 _479 = tangent;\n            float4 _484 = tangent;\n            float3 _486 = _484.xyz * rsqrt(max(dot(_477.xyz, _479.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _486.x;\n            tangent.y = _486.y;\n            tangent.z = _486.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _665 = { mul(float4(position, 1.0f), model).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * _196_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _665;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _601 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _648 = _601.world_pos;\n    fa_world_pos = _648;\n    fa_world_normal = _601.world_normal;\n    fa_world_tangent = _601.world_tangent;\n    fa_uv = _601.uv;\n    fa_vertex_color = _601.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_648, 1.0f), _196_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "inst_name": "_196",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1704",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _630 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _630;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _613 = _566.world_pos;\n    fa_world_pos = _613;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_613, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "inst_name": "_181",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1704",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _211_fa_view_proj : packoffset(c0);\n    row_major float4x4 _211_fa_light_vp : packoffset(c4);\n    float4 _211_fa_uv_scale : packoffset(c8);\n    float4 _211_fa_time : packoffset(c9);\n    float4 _211_fa_lm_so : packoffset(c10);\n    float4 _211_fa_retro : packoffset(c11);\n    float4 _211_fa_weather : packoffset(c12);\n    float4 _211_fa_weather2 : packoffset(c13);\n    float4 _211_fa_wind_a : packoffset(c14);\n    float4 _211_fa_wind_b : packoffset(c15);\n    row_major float4x4 _211_fa_view_proj_r : packoffset(c16);\n    float4 _211_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _298_fa_skin_info : packoffset(c0);\n    float4 _298_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _264 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _264) & 65535u);\n    return float((weights[i >> 1] >> _264) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_298_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _312 = int(_298_fa_skin_layout.x);\n    if (_312 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _329 = asfloat(weights[i]);\n            int _342 = base + ((int(joints[i]) + ((_329 < 0.0f) ? 256 : 0)) * 3);\n            float _345 = abs(_329);\n            int param = _342;\n            r0 += (fa_pal_texel(param) * _345);\n            int param_1 = _342 + 1;\n            r1 += (fa_pal_texel(param_1) * _345);\n            int param_2 = _342 + 2;\n            r2 += (fa_pal_texel(param_2) * _345);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _312)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _396 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_396 == 0.0f)\n            {\n                break;\n            }\n            int _407 = base + (param_6 * 3);\n            total += _396;\n            int param_7 = _407;\n            r0 += (fa_pal_texel(param_7) * _396);\n            int param_8 = _407 + 1;\n            r1 += (fa_pal_texel(param_8) * _396);\n            int param_9 = _407 + 2;\n            r2 += (fa_pal_texel(param_9) * _396);\n        }\n        if ((_312 < 8) && (total > 0.0f))\n        {\n            float4 _445 = total.xxxx;\n            r0 /= _445;\n            r1 /= _445;\n            r2 /= _445;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _101 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_101 >> 16) & 255), float((_101 >> 8) & 255), float(_101 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _531;\n    if (h <= (-3))\n    {\n        _531 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _531 = h;\n    }\n    return _531;\n}\n\nint fa_morph_header()\n{\n    int param = int(_298_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _551 = fa_morph_header();\n    if (_551 < 0)\n    {\n        return;\n    }\n    int param = _551;\n    float4 _560 = fa_pal_texel(param);\n    int _566 = min(int(_560.x), 64);\n    int _570 = int(_560.y);\n    int _575 = max(int(_560.z), 1);\n    int _579 = int(_560.w);\n    int _582 = _579 & 1;\n    int _583 = 1 + _582;\n    int _587 = _583 + ((_579 >> 1) & 1);\n    if (gl_VertexIndex >= _570)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _627;\n    for (int i = 0; i < _566; i++)\n    {\n        int param_1 = (_551 + 1) + (i >> 1);\n        float4 _622 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _627 = _622.xy;\n        }\n        else\n        {\n            _627 = _622.zw;\n        }\n        int _645 = ((int(_627.x) * _570) + gl_VertexIndex) * _587;\n        int param_2 = _645;\n        int param_3 = _575;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _627.y);\n        if (shading)\n        {\n            if (_582 != 0)\n            {\n                int param_4 = _645 + 1;\n                int param_5 = _575;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _627.y);\n            }\n            if ((_579 & 2) != 0)\n            {\n                int param_6 = _645 + _583;\n                int param_7 = _575;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _627.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _704 = tangent;\n    float3 _706 = _704.xyz + dt;\n    tangent.x = _706.x;\n    tangent.y = _706.y;\n    tangent.z = _706.z;\n    bool _720;\n    if (shading)\n    {\n        _720 = int(_298_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _720 = shading;\n    }\n    if (_720)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_579 & 2) != 0)\n        {\n            float4 _736 = tangent;\n            float4 _738 = tangent;\n            float4 _743 = tangent;\n            float3 _745 = _743.xyz * rsqrt(max(dot(_736.xyz, _738.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _745.x;\n            tangent.y = _745.y;\n            tangent.z = _745.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _151 = cross(model[1].xyz, model[2].xyz);\n    float _156 = (dot(model[0].xyz, _151) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _937 = { mul(float4(position, 1.0f), model).xyz, (((_151 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _156, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _156), texcoord0 * _211_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _937;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _774 = int(fa_inst_m0.w);\n    fa_anim_header = _774;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = _774;\n    float4x4 _834 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_834, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _873 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _920 = _873.world_pos;\n    fa_world_pos = _920;\n    fa_world_normal = _873.world_normal;\n    fa_world_tangent = _873.world_tangent;\n    fa_uv = _873.uv;\n    fa_vertex_color = _873.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_920, 1.0f), _211_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "inst_name": "_211",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_298",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1704",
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
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
