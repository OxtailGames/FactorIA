{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6986[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _812_fa_camera_pos : packoffset(c0);\n    float4 _812_fa_ambient : packoffset(c1);\n    float4 _812_fa_base_color : packoffset(c2);\n    float4 _812_fa_emissive : packoffset(c3);\n    float4 _812_fa_model_emissive : packoffset(c4);\n    float4 _812_fa_pbr : packoffset(c5);\n    float4 _812_fa_maps : packoffset(c6);\n    float4 _812_fa_fog : packoffset(c7);\n    float4 _812_fa_fog_b : packoffset(c8);\n    float4 _812_fa_fog_c : packoffset(c9);\n    float4 _812_fa_counts : packoffset(c10);\n    float4 _812_fa_env_sky : packoffset(c11);\n    float4 _812_fa_env_horizon : packoffset(c12);\n    float4 _812_fa_time : packoffset(c13);\n    float4 _812_fa_cl_vpx : packoffset(c14);\n    float4 _812_fa_cl_vpy : packoffset(c15);\n    float4 _812_fa_cl_vpw : packoffset(c16);\n    float4 _812_fa_cl_fwd : packoffset(c17);\n    float4 _812_fa_cl_grid : packoffset(c18);\n    float4 _812_fa_cl_info : packoffset(c19);\n    float4 _812_fa_layers_a : packoffset(c20);\n    float4 _812_fa_layers_b : packoffset(c21);\n    float4 _812_fa_layers_c : packoffset(c22);\n    float4 _812_fa_layers_d : packoffset(c23);\n    float4 _812_fa_ct_a : packoffset(c24);\n    float4 _812_fa_ct_b : packoffset(c25);\n    float4 _812_fa_ct_vpx : packoffset(c26);\n    float4 _812_fa_ct_vpy : packoffset(c27);\n    float4 _812_fa_ct_vpw : packoffset(c28);\n    float4 _812_fa_ct_fwd : packoffset(c29);\n    float4 _812_fa_tr_a : packoffset(c30);\n    float4 _812_fa_tr_b : packoffset(c31);\n    float4 _812_fa_probe_sh[9] : packoffset(c32);\n    float4 _812_fa_atlas : packoffset(c41);\n    float4 _812_fa_rpa_tile : packoffset(c42);\n    float4 _812_fa_rpa_pos : packoffset(c43);\n    float4 _812_fa_rpa_bx : packoffset(c44);\n    float4 _812_fa_rpa_by : packoffset(c45);\n    float4 _812_fa_rpa_bz : packoffset(c46);\n    float4 _812_fa_rpb_tile : packoffset(c47);\n    float4 _812_fa_rpb_pos : packoffset(c48);\n    float4 _812_fa_rpb_bx : packoffset(c49);\n    float4 _812_fa_rpb_by : packoffset(c50);\n    float4 _812_fa_rpb_bz : packoffset(c51);\n    float4 _812_fa_gi : packoffset(c52);\n    float4 _812_fa_gi_px : packoffset(c53);\n    float4 _812_fa_pv : packoffset(c54);\n    float4 _812_fa_retro : packoffset(c55);\n    float4 _812_fa_retro_b : packoffset(c56);\n    float4 _812_fa_layers_e : packoffset(c57);\n    float4 _812_fa_layers_f : packoffset(c58);\n    float4 _812_fa_leaf_a : packoffset(c59);\n    float4 _812_fa_leaf_b : packoffset(c60);\n    float4 _812_fa_weather : packoffset(c61);\n    float4 _812_fa_weather2 : packoffset(c62);\n    float4 _812_fa_weather3 : packoffset(c63);\n    float4 _812_fa_weather4 : packoffset(c64);\n    float4 _812_fa_camera_pos_r : packoffset(c65);\n    float4 _812_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2674_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2674_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2674_fa_shadow_info[4] : packoffset(c20);\n    float4 _2674_fa_shadow_split : packoffset(c24);\n    float4 _2674_fa_shadow_cfg : packoffset(c25);\n    float4 _2674_fa_shadow_bias : packoffset(c26);\n    float4 _2674_fa_shadow_eye : packoffset(c27);\n    float4 _2674_fa_shadow_fwd : packoffset(c28);\n    float4 _2674_fa_shadow_lcfg : packoffset(c29);\n    float4 _2674_fa_vsm_win[12] : packoffset(c30);\n    float4 _2674_fa_vsm_ax : packoffset(c42);\n    float4 _2674_fa_vsm_ay : packoffset(c43);\n    float4 _2674_fa_vsm_az : packoffset(c44);\n    float4 _2674_fa_vsm_sel : packoffset(c45);\n    float4 _2674_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10218_alphaCutoff : packoffset(c0);\n    float _10218_fa_pad0 : packoffset(c0.y);\n    float _10218_fa_pad1 : packoffset(c0.z);\n    float _10218_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10280;\n    if (_812_fa_retro_b.z > 0.5f)\n    {\n        _10280 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10280 = uv;\n    }\n    return _10280;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1940 = _812_fa_cl_info.x < 0.0f;\n    bool _1947;\n    if (!_1940)\n    {\n        _1947 = _812_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1947 = _1940;\n    }\n    bool _1955;\n    if (!_1947)\n    {\n        _1955 = _812_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1955 = _1947;\n    }\n    bool _1962;\n    if (!_1955)\n    {\n        _1962 = _812_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1962 = _1955;\n    }\n    bool _1969;\n    if (!_1962)\n    {\n        _1969 = _812_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1969 = _1962;\n    }\n    if (_1969)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1979 = float4(world_pos, 1.0f);\n    float _1985 = dot(_812_fa_cl_vpw, _1979);\n    if (!(_1985 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2007 = float2(dot(_812_fa_cl_vpx, _1979), dot(_812_fa_cl_vpy, _1979)) / _1985.xx;\n    int _2011 = int(_812_fa_cl_grid.x);\n    int _2015 = int(_812_fa_cl_grid.y);\n    int param = (int(_812_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_812_fa_cl_fwd.xyz, world_pos) + _812_fa_cl_fwd.w, _812_fa_cl_grid.w) / _812_fa_cl_grid.w) * _812_fa_cl_grid.z)), 0, int(_812_fa_cl_info.y) - 1) * _2015) + clamp(int(floor(((_2007.y * 0.5f) + 0.5f) * _812_fa_cl_grid.y)), 0, _2015 - 1)) * _2011)) + clamp(int(floor(((_2007.x * 0.5f) + 0.5f) * _812_fa_cl_grid.x)), 0, _2011 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2091 = fa_cluster_texel(param);\n    return int2(int(_2091.x), int(_2091.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8968 = dot(_812_fa_ct_fwd.xyz, world_pos) + _812_fa_ct_fwd.w;\n    float _8971 = fwidth(_8968);\n    bool _8974 = _812_fa_ct_b.y > 0.5f;\n    bool _8981;\n    if (!_8974)\n    {\n        _8981 = _812_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8981 = _8974;\n    }\n    if (_8981)\n    {\n        fa_rt_slope = min(1.5f * _8971, 0.100000001490116119384765625f * _8968);\n    }\n    fa_cl_ndir = int(_812_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8996 = fa_cluster_lookup(param);\n    fa_cl_slot = _8996.x;\n    fa_cl_local = _8996.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10264 = fa_linear_to_srgb(param);\n        c = _10264;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10272 = fa_srgb_to_linear(param_1);\n            c = _10272;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _736;\n    if (i.front_facing)\n    {\n        _736 = i.world_normal;\n    }\n    else\n    {\n        _736 = -i.world_normal;\n    }\n    float3 _760 = normalize(i.world_tangent.xyz - (_736 * dot(_736, i.world_tangent.xyz)));\n    float3 _787 = normalize(((_760 * m.x) + ((cross(_736, _760) * i.world_tangent.w) * m.y)) + (_736 * m.z));\n    float3 _790;\n    if (i.front_facing)\n    {\n        _790 = _787;\n    }\n    else\n    {\n        _790 = -_787;\n    }\n    return _790;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _812_fa_env_horizon.w);\n    float param = _812_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10426 = fa_tex_fix(param_2, param_3);\n    float4 _15318 = base_t;\n    _15318.x = _10426.x;\n    _15318.y = _10426.y;\n    _15318.z = _10426.z;\n    base_t = _15318;\n    float4 _10440 = (_15318 * _812_fa_base_color) * i.vertex_color;\n    float3 _14982 = i.world_normal;\n    float2 _15005 = 0.0f.xx;\n    if (_812_fa_maps.z > 0.5f)\n    {\n        float param_4 = _812_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _812_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10475 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10475 * 2.0f) - 1.0f.xxx;\n        bool _10482 = _812_fa_layers_f.w > 0.5f;\n        bool _10489;\n        if (_10482)\n        {\n            _10489 = _812_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10489 = _10482;\n        }\n        if (_10489)\n        {\n            _15005 = m.xy;\n        }\n        else\n        {\n            float3 _10498 = m;\n            float2 _10500 = _10498.xy * _812_fa_maps.x;\n            float3 _15326 = _10498;\n            _15326.x = _10500.x;\n            _15326.y = _10500.y;\n            m = _15326;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _15326;\n            _14982 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _812_fa_env_horizon.w);\n    float param_10 = _812_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10530 = fa_tex_fix(param_12, param_13);\n    float4 _15329 = mrt;\n    _15329.x = _10530.x;\n    _15329.y = _10530.y;\n    _15329.z = _10530.z;\n    mrt = _15329;\n    float4 _10560 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _812_fa_env_horizon.w);\n    float param_14 = _812_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10560.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10571 = fa_tex_fix(param_16, param_17);\n    float param_18 = _812_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _812_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10603 = fa_tex_fix(param_20, param_21);\n    float _14987 = _812_fa_layers_a.x;\n    float _14988 = _812_fa_layers_a.y;\n    float _14991 = _812_fa_layers_a.z;\n    float _14990 = _812_fa_layers_b.w;\n    float _14993 = _812_fa_layers_c.x;\n    if (_812_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_812_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14987 *= _10571.y;\n            _14988 *= _10571.z;\n            _14990 *= _10560.w;\n        }\n        if (_812_fa_layers_c.z > 1.5f)\n        {\n            _14991 *= mrt.x;\n            _14993 *= mrt.w;\n        }\n    }\n    Surface _15032 = { _10440.xyz, _10440.w, _14982, clamp(_812_fa_pbr.x * _10530.z, 0.0f, 1.0f), clamp(_812_fa_pbr.y * _10530.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_812_fa_maps.y * (_10571.x - 1.0f)), _812_fa_emissive.xyz + (_812_fa_model_emissive.xyz * _10603), _14987, _14988, _812_fa_layers_b.xyz, _14990, _14991, _812_fa_layers_a.w, _14993, _812_fa_layers_c.y, _812_fa_layers_d.xyz, _812_fa_tr_a.x, _812_fa_tr_a.y, _812_fa_tr_b.xyz, _812_fa_tr_a.z, _812_fa_layers_e.x, _812_fa_layers_e.y, _812_fa_layers_e.z, _812_fa_layers_f.xyz, _812_fa_layers_e.w, _15005 };\n    return _15032;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2171 = rect.zw - rect.xy;\n    float2 _2175 = _2171 * atlas;\n    float2 _2179 = ddx * _2175;\n    float2 _2183 = ddy * _2175;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2171), clamp(0.5f * log2(max(max(dot(_2179, _2179), dot(_2183, _2183)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2216 = _812_fa_counts.y < 0.5f;\n    bool _2223;\n    if (!_2216)\n    {\n        _2223 = _812_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2223 = _2216;\n    }\n    if (_2223)\n    {\n        return;\n    }\n    float3 _2229 = ddx(world_pos);\n    float3 _2232 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2236 = fa_cluster_texel(param);\n    int _2240 = int(_2236.w);\n    if (_2240 < 1)\n    {\n        return;\n    }\n    int _2250 = int(_812_fa_counts.y + 0.5f);\n    int param_1 = _2250;\n    float4 _2254 = fa_light_texel(param_1);\n    float2 _2257 = _2254.yz;\n    int _2261 = int(_2254.w);\n    int param_2 = _2250 + 1;\n    float4 _2266 = fa_light_texel(param_2);\n    float _2267 = _2266.x;\n    int _2273 = int(_812_fa_counts.w + 0.5f) - 1;\n    int _2277 = int(_2236.z);\n    float3 _2542;\n    for (int k = 0; k < _2240; k++)\n    {\n        int _2290 = _2277 + k;\n        int param_3 = _2261 + (_2290 >> 2);\n        int _2307 = (_2250 + 2) + (int(fa_light_texel(param_3)[_2290 & 3]) * 7);\n        int param_4 = _2307 + 6;\n        float4 _2312 = fa_light_texel(param_4);\n        if (((int(_2312.w + 0.5f) >> _2273) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2307;\n        float4 _2327 = fa_light_texel(param_5);\n        int param_6 = _2307 + 1;\n        float4 _2332 = fa_light_texel(param_6);\n        int param_7 = _2307 + 2;\n        float4 _2337 = fa_light_texel(param_7);\n        float3 _2340 = _2327.xyz;\n        float _2345 = dot(_2340, world_pos) + _2327.w;\n        float3 _2347 = _2332.xyz;\n        float _2352 = dot(_2347, world_pos) + _2332.w;\n        float3 _2354 = _2337.xyz;\n        float _2359 = dot(_2354, world_pos) + _2337.w;\n        bool _2364 = abs(_2345) > 0.5f;\n        bool _2372;\n        if (!_2364)\n        {\n            _2372 = abs(_2352) > 0.5f;\n        }\n        else\n        {\n            _2372 = _2364;\n        }\n        bool _2380;\n        if (!_2372)\n        {\n            _2380 = abs(_2359) > 0.5f;\n        }\n        else\n        {\n            _2380 = _2372;\n        }\n        if (_2380)\n        {\n            continue;\n        }\n        float _2395 = clamp(dot(geo_normal, normalize(_2354)) * _2312.z, 0.0f, 1.0f);\n        if (_2395 <= 0.0f)\n        {\n            continue;\n        }\n        float _2415 = (clamp((0.5f - abs(_2359)) * 10.0f, 0.0f, 1.0f) * _2395) * _2312.x;\n        float2 _2423 = float2(_2345 + 0.5f, 0.5f - _2352);\n        float2 _2433 = float2(dot(_2340, _2229), dot(_2347, _2229));\n        float2 _2443 = float2(dot(_2340, _2232), dot(_2347, _2232));\n        int param_8 = _2307 + 5;\n        float4 _2448 = fa_light_texel(param_8);\n        int param_9 = _2307 + 3;\n        float4 _2453 = fa_light_texel(param_9);\n        int param_10 = _2307 + 4;\n        float4 _2458 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2448.xyz;\n        bool _2468 = _2453.z > _2453.x;\n        if (_2468)\n        {\n            float4 param_11 = _2453;\n            float2 param_12 = _2423;\n            float2 param_13 = _2257;\n            float2 param_14 = _2433;\n            float2 param_15 = _2443;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2267 > 0.5f) && (_2267 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2494 = fa_dc_to_linear(param_16);\n                float4 _15083 = tx;\n                _15083.x = _2494.x;\n                _15083.y = _2494.y;\n                _15083.z = _2494.z;\n                tx = _15083;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2415 * tex_a) * _2448.w, 0.0f, 1.0f).xxx);\n        if (_2458.z > _2458.x)\n        {\n            float4 param_17 = _2458;\n            float2 param_18 = _2423;\n            float2 param_19 = _2257;\n            float2 param_20 = _2433;\n            float2 param_21 = _2443;\n            float4 _2538 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2267 > 1.5f)\n            {\n                float3 param_22 = _2538.xyz;\n                float3 _2548 = fa_dc_to_srgb(param_22);\n                _2542 = _2548;\n            }\n            else\n            {\n                _2542 = _2538.xyz;\n            }\n            float3 _2557 = (_2542 * 2.0f) - 1.0f.xxx;\n            float2 _2562 = _2557.xy * _2312.y;\n            float3 _2584 = (normalize(_2340) * _2562.x) + (normalize(_2347) * _2562.y);\n            float3 _2587 = normalize(normal);\n            normal = normalize(lerp(_2587, normalize((_2587 * max(_2557.z, 0.0500000007450580596923828125f)) + (_2584 - (_2587 * dot(_2587, _2584)))), clamp(_2415 * (_2468 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10932 = ix < org.x;\n    bool _10941;\n    if (!_10932)\n    {\n        _10941 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10941 = _10932;\n    }\n    bool _10949;\n    if (!_10941)\n    {\n        _10949 = iz < org.y;\n    }\n    else\n    {\n        _10949 = _10941;\n    }\n    bool _10958;\n    if (!_10949)\n    {\n        _10958 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10958 = _10949;\n    }\n    if (_10958)\n    {\n        return 0.0f;\n    }\n    int _10968 = ((ix & 31) * 32) + (iz & 31);\n    int _10973 = base + (_10968 >> 2);\n    float4 _10984 = fa_light_tex.Load(int3(int2(_10973 & 1023, _10973 >> 10), 0));\n    int _10987 = _10968 & 3;\n    float _10991;\n    if (_10987 == 0)\n    {\n        _10991 = _10984.x;\n    }\n    else\n    {\n        float _10999;\n        if (_10987 == 1)\n        {\n            _10999 = _10984.y;\n        }\n        else\n        {\n            float _11007;\n            if (_10987 == 2)\n            {\n                _11007 = _10984.z;\n            }\n            else\n            {\n                _11007 = _10984.w;\n            }\n            _10999 = _11007;\n        }\n        _10991 = _10999;\n    }\n    return float(y < (_10991 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_812_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11037 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11042 = _11037.xz - 0.5f.xx;\n    float2 _11045 = floor(_11042);\n    float2 _11049 = _11042 - _11045;\n    int _11053 = int(_11045.x);\n    int _11057 = int(_11045.y);\n    int _11061 = int(_812_fa_weather3.x);\n    int2 _11069 = int2(int(_812_fa_weather3.y), int(_812_fa_weather3.z));\n    int param = _11053;\n    int param_1 = _11057;\n    float _11077 = _11037.y;\n    float param_2 = _11077;\n    int param_3 = _11061;\n    int2 param_4 = _11069;\n    int _11085 = _11053 + 1;\n    int param_5 = _11085;\n    int param_6 = _11057;\n    float param_7 = _11077;\n    int param_8 = _11061;\n    int2 param_9 = _11069;\n    int _11099 = _11057 + 1;\n    int param_10 = _11053;\n    int param_11 = _11099;\n    float param_12 = _11077;\n    int param_13 = _11061;\n    int2 param_14 = _11069;\n    int param_15 = _11085;\n    int param_16 = _11099;\n    float param_17 = _11077;\n    int param_18 = _11061;\n    int2 param_19 = _11069;\n    float _11129 = _11049.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11129), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11129), _11049.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _812_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10719 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10729 = _10719 + dot(_10719, _10719.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10729.x + _10729.y) * _10729.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10743 = floor(p);\n    float2 _10746 = frac(p);\n    float2 _10754 = (_10746 * _10746) * (3.0f.xx - (_10746 * 2.0f));\n    float2 _10759 = mod(_10743, period.xx);\n    float2 _10766 = mod(_10743 + 1.0f.xx, period.xx);\n    float2 param = _10759;\n    float2 param_1 = float2(_10766.x, _10759.y);\n    float _10778 = _10754.x;\n    float2 param_2 = float2(_10759.x, _10766.y);\n    float2 param_3 = _10766;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10778), lerp(fa_hash21(param_2), fa_hash21(param_3), _10778), _10754.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10821 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10821 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10829 = xz * 3.0f;\n    float2 _10835 = mod(floor(_10829), 3840.0f.xx);\n    float2 param = _10835 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10853 = frac(_10829) - 0.5f.xx;\n    float2 param_1 = _10835 + 3.0f.xx;\n    float2 param_2 = _10835 + 29.0f.xx;\n    float2 _10871 = _10853 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10835 + 17.0f.xx;\n    float _10883 = frac((_812_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10886 = length(_10871);\n    float _10891 = _10886 - (_10883 * 0.3499999940395355224609375f);\n    return (_10871 / max(_10886, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10891 * 70.0f) * (((1.0f - _10883) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10891)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10853.x), abs(_10853.y))))) * _10821);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11145 = clamp(_812_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11145;\n    float _11149 = clamp(_812_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11149;\n    float _11153 = clamp(_812_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11153;\n    if (((_11145 <= 0.0f) && (_11149 <= 0.0f)) && (_11153 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11171 = 1.0f - fa_shelter(param);\n    float _11173 = wet;\n    float _11174 = _11173 * _11171;\n    wet = _11174;\n    float _11176 = snow;\n    float _11177 = _11176 * _11171;\n    snow = _11177;\n    float _11179 = pud;\n    float _11180 = _11179 * _11171;\n    pud = _11180;\n    if (((_11174 <= 0.0f) && (_11177 <= 0.0f)) && (_11180 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11195 = s.normal;\n    float _11199 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11195).y);\n    float _11202 = s.metallic;\n    float _11204 = 1.0f - clamp(_11202, 0.0f, 1.0f);\n    float _11208 = 1.0f - _11199;\n    float _11209 = wet * _11208;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11209) * _11204));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11209);\n    float _11232 = (0.300000011920928955078125f * _11209) * _11204;\n    if (_11232 > s.clearcoat)\n    {\n        s.clearcoat = _11232;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11245;\n    if (pud > 0.0f)\n    {\n        _11245 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11245 = 0.0f;\n    }\n    if (_11245 > 0.0f)\n    {\n        float2 _11263 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11263 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11263 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11296 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11245) * _11208;\n        if (_11296 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11296.xxx);\n            float _11311 = clamp(_812_fa_weather2.x, 0.0f, 1.0f);\n            if (_11311 > 0.0f)\n            {\n                float2 param_5 = _11263;\n                float param_6 = _11311;\n                float param_7 = fa_footprint;\n                float2 _11323 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11323.x, 0.0f, _11323.y) * _11296);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11296));\n            s.metallic *= (1.0f - _11296);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11296);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11296);\n            s.clearcoat = max(s.clearcoat, _11296);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_812_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11199 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11208;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11199);\n    s.clearcoat *= _11208;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _10218_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _818;\n    if (gl_FragCoord.x >= _812_fa_stereo_px.x)\n    {\n        _818 = _812_fa_stereo_px.x;\n    }\n    else\n    {\n        _818 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_818, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_812_fa_gi.w != 0.0f)\n    {\n        float _846 = fa_dither_noise();\n        bool _849;\n        if (_812_fa_gi.w > 0.0f)\n        {\n            _849 = _846 >= _812_fa_gi.w;\n        }\n        else\n        {\n            _849 = _846 < (-_812_fa_gi.w);\n        }\n        if (_849)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12024 = float(3 << rootLevel);\n    float span = _12024;\n    float3 _12030 = floor(rel / _12024.xxx);\n    bool _12033 = any(bool3(_12030.x < 0.0f.xxx.x, _12030.y < 0.0f.xxx.y, _12030.z < 0.0f.xxx.z));\n    bool _12041;\n    if (!_12033)\n    {\n        _12041 = any(bool3(_12030.x >= dims.x, _12030.y >= dims.y, _12030.z >= dims.z));\n    }\n    else\n    {\n        _12041 = _12033;\n    }\n    if (_12041)\n    {\n        return 0;\n    }\n    int _12061 = int((_12030.x + (dims.x * (_12030.y + (dims.y * _12030.z)))) + 0.5f);\n    int param = base + (_12061 / 4);\n    int code = int(fa_light_texel(param)[_12061 & 3]);\n    float3 org = _12030 * span;\n    int _12079 = rootLevel + 2;\n    for (int k = 0; (k < _12079) && (code > 0); k++)\n    {\n        float _12092 = span;\n        float _12093 = _12092 * 0.5f;\n        span = _12093;\n        float3 _12095 = org;\n        float3 _12100 = step(_12095 + _12093.xxx, rel);\n        org = _12095 + (_12100 * _12093);\n        int _12118 = int(((_12100.x + (2.0f * _12100.y)) + (4.0f * _12100.z)) + 0.5f);\n        int param_1 = (base + code) + (_12118 / 4);\n        code = int(fa_light_texel(param_1)[_12118 & 3]);\n    }\n    int _12135;\n    if (code < 0)\n    {\n        _12135 = -code;\n    }\n    else\n    {\n        _12135 = 0;\n    }\n    return _12135;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6131_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6131_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6092 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6095 = _6092.x;\n    float _6097 = _6092.z;\n    float2 e = float2(_6095, _6097);\n    if (_6092.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6097)) * ((_6095 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6095)) * ((_6097 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _12150 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _12158 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _12166 = fa_light_texel(param_2);\n    float _12170 = max(_12150.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12178 = (fa_world_pos - _12150.xyz) / _12170.xxx;\n    int _12185 = region + int(_12166.x + 0.5f);\n    int param_3 = _12185;\n    float3 param_4 = _12178;\n    float3 param_5 = _12158.xyz;\n    int param_6 = int(_12158.w + 0.5f);\n    int _12199 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12199 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _12213 = _12178 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _12217 = _12185 + _12199;\n    int param_7 = _12217;\n    float4 _12219 = fa_light_texel(param_7);\n    bool _12223 = _12219.x < 0.0f;\n    int _12226;\n    if (_12223)\n    {\n        _12226 = min(int(_12219.y + 0.5f), 8);\n    }\n    else\n    {\n        _12226 = 1;\n    }\n    float _12240 = 0.3257350027561187744140625f * n.y;\n    float _12244 = 0.3257350027561187744140625f * n.z;\n    float _12248 = 0.3257350027561187744140625f * n.x;\n    float _12255 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12262 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12271 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12278 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12291 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _12301 = 8 + int(_12166.w);\n    int _12313;\n    float _12469;\n    float _12482;\n    float _12496;\n    for (int i = 0; i < _12226; i++)\n    {\n        if (_12223)\n        {\n            int param_8 = (_12217 + 1) + (i / 4);\n            _12313 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12313 = _12199;\n        }\n        float4 brick = _12219;\n        if (_12223)\n        {\n            int param_9 = _12185 + _12313;\n            brick = fa_light_texel(param_9);\n        }\n        int _12346 = int(brick.x + 0.5f);\n        int _12349 = _12346 & 15;\n        float _12353 = float(1 << _12349);\n        bool _12356 = !_12223;\n        bool _12362;\n        if (_12356)\n        {\n            _12362 = (_12346 & 16) != 0;\n        }\n        else\n        {\n            _12362 = _12356;\n        }\n        bool _12366 = (_12346 & 32) != 0;\n        float3 spot = _12178;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_12223)\n        {\n            float3 _12375 = spot;\n            float3 _12384 = clamp(_12375, brick.yzw, brick.yzw + (3.0f * _12353).xxx);\n            float _12391 = 1.0f - (length(_12375 - _12384) / _12353);\n            within = _12391;\n            spot = _12384;\n            if (!(_12391 > 0.0f))\n            {\n                continue;\n            }\n            float _12401 = 1.0f - within;\n            pull = within / max(_12401 * _12401, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _12170 * _12353;\n            info.x = float(_12349);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _12428 = (spot - brick.yzw) / _12353.xxx;\n        float3 _12431 = floor(_12428);\n        float3 _12432 = clamp(_12431, 0.0f.xxx, 2.0f.xxx);\n        float3 _12437 = clamp(_12428 - _12432, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _12301; k++)\n        {\n            float _12455 = float(k & 1);\n            float _12459 = float((k >> 1) & 1);\n            float _12463 = float((k >> 2) & 1);\n            if (_12455 > 0.5f)\n            {\n                _12469 = _12437.x;\n            }\n            else\n            {\n                _12469 = 1.0f - _12437.x;\n            }\n            if (_12459 > 0.5f)\n            {\n                _12482 = _12437.y;\n            }\n            else\n            {\n                _12482 = 1.0f - _12437.y;\n            }\n            if (_12463 > 0.5f)\n            {\n                _12496 = _12437.z;\n            }\n            else\n            {\n                _12496 = 1.0f - _12437.z;\n            }\n            float w = (_12469 * _12482) * _12496;\n            float3 _12510 = _12432 + float3(_12455, _12459, _12463);\n            int _12523 = int(((_12510.x + (4.0f * _12510.y)) + (16.0f * _12510.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12185 + _12313) + 1) + (_12523 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12543 = int(blocks[_12523 & 3]);\n            if (_12543 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12543 < 0))\n            {\n                continue;\n            }\n            float2 _12570 = float2(float(_12543 % 102) * 10.0f, 1024.0f + (float(_12543 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_12366)\n            {\n                float2 param_11 = _12570 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12593 = ((_12213 - (brick.yzw + (_12510 * _12353))) * _12170) - moved;\n            float _12596 = length(_12593);\n            if (_12596 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12605 = _12593 / _12596.xxx;\n                float _12612 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12605, n)) * 0.5f);\n                w *= (_12612 * _12612);\n                if (!_12362)\n                {\n                    float3 param_12 = _12605;\n                    float2 param_13 = (_12570 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12633 = fa_gi_fetch(param_13);\n                    float _12640 = min(_12596 / _12166.y, 1.0f);\n                    float _12643 = _12633.x;\n                    if (_12640 > _12643)\n                    {\n                        float _12656 = max(_12633.y - (_12643 * _12643), 0.0f);\n                        float _12661 = _12640 - _12643;\n                        float _12670 = _12656 / max(_12656 + (_12661 * _12661), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12670 * _12670) * _12670);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12570 + float2(0.5f, 10.5f);\n            float4 _12690 = fa_gi_fetch(param_14);\n            float2 param_15 = _12570 + float2(1.5f, 10.5f);\n            float4 _12695 = fa_gi_fetch(param_15);\n            float2 param_16 = _12570 + float2(2.5f, 10.5f);\n            float4 _12700 = fa_gi_fetch(param_16);\n            float2 param_17 = _12570 + float2(3.5f, 10.5f);\n            float4 _12705 = fa_gi_fetch(param_17);\n            float2 param_18 = _12570 + float2(4.5f, 10.5f);\n            float4 _12710 = fa_gi_fetch(param_18);\n            float2 param_19 = _12570 + float2(5.5f, 10.5f);\n            float4 _12715 = fa_gi_fetch(param_19);\n            float2 param_20 = _12570 + float2(6.5f, 10.5f);\n            here += ((((((((((_12690.xyz * 0.2820948064327239990234375f) + (float3(_12690.w, _12695.xy) * _12240)) + (float3(_12695.zw, _12700.x) * _12244)) + (_12700.yzw * _12248)) + (_12705.xyz * _12255)) + (float3(_12705.w, _12710.xy) * _12262)) + (float3(_12710.zw, _12715.x) * _12271)) + (_12715.yzw * _12278)) + (fa_gi_fetch(param_20).xyz * _12291)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12806 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12806 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12806 / total));\n        weights += _12806;\n        if (_12356 || (_12806 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12431, 1.0f.xxx), 2.0f);\n        }\n        if (_12223 && (_12806 > strongest))\n        {\n            strongest = _12806;\n            spacing = _12170 * _12353;\n            info.x = float(_12349);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _12166.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12880 = !moving;\n    bool _12887;\n    if (_12880)\n    {\n        _12887 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12887 = _12880;\n    }\n    if (_12887)\n    {\n        return;\n    }\n    float4 _12892 = slot;\n    float _12894 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12892;\n    spacing = _12894;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12903 = left * layer.w;\n    bool _12906 = !(left > 0.001000000047497451305389404296875f);\n    bool _12913;\n    if (!_12906)\n    {\n        _12913 = !(_12903 > 0.0f);\n    }\n    else\n    {\n        _12913 = _12906;\n    }\n    if (_12913)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12903);\n    left -= _12903;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12931 = int(_812_fa_pv.x + 0.5f);\n    int _12936 = int(_812_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12936) && (i < 8); i++)\n    {\n        int param = _12931;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12978 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _12978;\n        if (!(_12978.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12936 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6912 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6920 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6923 = int(_6912);\n    int _6926 = int(_6920);\n    float _6936 = _6920 - float(_6926);\n    int _6990 = (_6923 * 9) + _6926;\n    int _7010 = ((_6923 + 1) * 9) + _6926;\n    return lerp(lerp(_6986[_6990], _6986[_6990 + 1], _6936), lerp(_6986[_7010], _6986[_7010 + 1], _6936), _6912 - float(_6923));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14891 = false;\n    float _14892 = 1.0f;\n    float _14893 = 1.0f;\n    float _14894 = 1.0f;\n    float _14895 = 0.0f;\n    float _14896 = 0.0f;\n    float _14897 = 0.0f;\n    float _14898 = 0.0f;\n    float _14900 = 1.0f;\n    bool _14901 = false;\n    float3 _14902 = 0.0f.xxx;\n    float _14903 = 1.0f;\n    float _14904 = 1.0f;\n    float _14905 = 1.0f;\n    float _14906 = 0.0f;\n    float _14907 = 0.0f;\n    float3 _14908 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14909 = float3(0.0f, 0.0f, 1.0f);\n    float _14910 = 1.0f;\n    float _14911 = 1.0f;\n    bool _14912 = false;\n    float _14913 = 0.0f;\n    float3 _14914 = float3(1.0f, 0.0f, 0.0f);\n    float _14915 = 0.0f;\n    float _14916 = 0.0f;\n    float3 _14917 = 1.0f.xxx;\n    float _14918 = 0.0f;\n    float _7069 = clamp(s.specular, 0.0f, 1.0f);\n    float _7073 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7078 = (_7069 != 1.0f) || (_7073 != 1.5f);\n    bool _7086;\n    if (!_7078)\n    {\n        _7086 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7086 = _7078;\n    }\n    if (_7086)\n    {\n        float _7094 = (_7073 - 1.0f) / (_7073 + 1.0f);\n        f0 = lerp(min((_7094 * _7094).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7069, s.albedo, metallic.xxx);\n        _14892 = lerp(_7069, 1.0f, metallic);\n        _14891 = true;\n    }\n    float _7121 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7121 > 0.0f)\n    {\n        float _7129 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14895 = _7121;\n        _14896 = _7129;\n        float _7136 = _7129 * _7129;\n        _14897 = _7136;\n        _14898 = _7136 * _7136;\n        float _7148 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14900 = _7148;\n        _14893 = 1.0f - (_7121 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7148, 0.0f, 1.0f), 5.0f))));\n        _14891 = true;\n    }\n    float3 _7167 = max(s.sheen_color, 0.0f.xxx);\n    float _7176 = max(_7167.x, max(_7167.y, _7167.z));\n    if (_7176 > 0.0f)\n    {\n        float _7184 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14901 = true;\n        _14902 = _7167;\n        _14903 = _7184;\n        _14904 = _7184 * _7184;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7184;\n        float _7201 = fa_sheen_albedo(param, param_1);\n        _14906 = _7201;\n        _14905 = 1.0f - min(_7176 * _7201, 1.0f);\n        _14891 = true;\n    }\n    _14894 = _14893 * _14905;\n    float _7220 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7220 != 0.0f)\n    {\n        float3 _7235 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7235;\n        if (dot(_7235, _7235) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7247 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7247.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7247.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7247.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7251 = t;\n        float3 _7252 = normalize(_7251);\n        t = _7252;\n        float3 _7277 = normalize((_7252 * cos(s.anisotropy_rotation)) + ((cross(n, _7252) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14908 = _7277;\n        _14909 = cross(n, _7277);\n        float _7287 = roughness * roughness;\n        float _7293 = lerp(_7287, 1.0f, _7220 * _7220);\n        bool _7295 = _7220 > 0.0f;\n        _14910 = _7295 ? _7293 : _7287;\n        _14911 = _7295 ? _7287 : _7293;\n        _14907 = _7220;\n        _14891 = true;\n    }\n    float _7312 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7312 > 0.0f)\n    {\n        float3 _7327 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7327;\n        if (dot(_7327, _7327) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7338 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7338.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7338.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7338.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7342 = t_1;\n        float3 _7343 = normalize(_7342);\n        t_1 = _7343;\n        float3 _7352 = cross(n, _7343) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14914 = normalize((t_1 * s.hair_flow.x) + (_7352 * s.hair_flow.y));\n        }\n        else\n        {\n            _14914 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7352 * sin(s.anisotropy_rotation)));\n        }\n        _14912 = true;\n        _14913 = _7312;\n        _14915 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14916 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14917 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14918 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7312;\n        _14891 = true;\n    }\n    FaLayers _14947 = { _14891, _14892, _14893, _14894, _14895, _14896, _14897, _14898, i.world_normal, _14900, _14901, _14902, _14903, _14904, _14905, _14906, _14907, _14908, _14909, _14910, _14911, _14912, _14913, _14914, _14915, _14916, _14917, _14918 };\n    return _14947;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_812_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6072 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6072;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_812_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6724 = (1.0f - _812_fa_rpa_tile.w) - _812_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6729 = _812_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6724 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6729)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _812_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6724;\n            }\n        }\n        else\n        {\n            amb = _812_fa_ambient.xyz * _6724;\n        }\n    }\n    bool _6779 = _812_fa_rpa_tile.w > 0.0f;\n    if (_6779)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _812_fa_rpa_tile.xy;\n            float param_4 = _812_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _812_fa_rpa_tile.w);\n        }\n    }\n    bool _6810 = _812_fa_rpb_tile.w > 0.0f;\n    if (_6810)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _812_fa_rpb_tile.xy;\n            float param_7 = _812_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _812_fa_rpb_tile.w);\n        }\n    }\n    if ((_6729 || _6779) || _6810)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11411 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11416 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11421 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11426 = fa_light_texel(param_3);\n    bool _11429 = _11426.z < 0.5f;\n    bool _11437;\n    if (!_11429)\n    {\n        _11437 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11437 = _11429;\n    }\n    if (_11437)\n    {\n        return 0.0f.xxx;\n    }\n    float _11444 = max(_11411.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11447 = _11416.xyz;\n    float3 _11451 = _11411.xyz;\n    float3 _11455 = (fa_world_pos - _11451) / _11444.xxx;\n    float3 _11464 = min(_11455 + 0.5f.xxx, (_11447 - 0.5f.xxx) - _11455);\n    float _11473 = min(_11464.x, min(_11464.y, _11464.z));\n    if (!(_11473 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11488 = _11447 - 1.0f.xxx;\n    float3 _11489 = clamp(_11455, 0.0f.xxx, _11488);\n    float3 _11497 = min(floor(_11489), max(_11447 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11501 = _11489 - _11497;\n    float3 _11512 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11444));\n    int _11517 = int(_11421.y + 0.5f);\n    float _11522 = 0.3257350027561187744140625f * n.y;\n    float _11526 = 0.3257350027561187744140625f * n.z;\n    float _11530 = 0.3257350027561187744140625f * n.x;\n    float _11537 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11544 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11553 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11560 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11573 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11580 = 8 + int(_11426.w);\n    float _11607;\n    float _11620;\n    float _11634;\n    for (int k = 0; k < _11580; k++)\n    {\n        float _11593 = float(k & 1);\n        float _11597 = float((k >> 1) & 1);\n        float _11601 = float((k >> 2) & 1);\n        if (_11593 > 0.5f)\n        {\n            _11607 = _11501.x;\n        }\n        else\n        {\n            _11607 = 1.0f - _11501.x;\n        }\n        if (_11597 > 0.5f)\n        {\n            _11620 = _11501.y;\n        }\n        else\n        {\n            _11620 = 1.0f - _11501.y;\n        }\n        if (_11601 > 0.5f)\n        {\n            _11634 = _11501.z;\n        }\n        else\n        {\n            _11634 = 1.0f - _11501.z;\n        }\n        float _11644 = (_11607 * _11620) * _11634;\n        if (!(_11644 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11657 = min(_11497 + float3(_11593, _11597, _11601), _11488);\n        int _11677 = int(((_11421.x + _11657.x) + (_11416.x * (_11657.y + (_11416.y * _11657.z)))) + 0.5f);\n        float2 _11691 = float2(float(_11677 % _11517) * 10.0f, 1024.0f + (float(_11677 / _11517) * 11.0f));\n        float2 param_4 = _11691 + float2(9.5f, 10.5f);\n        float4 _11699 = fa_gi_fetch(param_4);\n        bool _11702 = _11699.y < 0.5f;\n        bool _11711;\n        if (!_11702)\n        {\n            _11711 = _11699.x > _11426.y;\n        }\n        else\n        {\n            _11711 = _11702;\n        }\n        if (_11711)\n        {\n            continue;\n        }\n        float3 _11723 = _11512 - (_11451 + (_11657 * _11444));\n        float _11726 = length(_11723);\n        float3 _11732 = _11723 / max(_11726, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11742 = max(9.9999997473787516355514526367188e-05f, (dot(-_11732, n) + 1.0f) * 0.5f);\n        float w = _11644 * (_11742 * _11742);\n        float3 param_5 = _11732;\n        float2 param_6 = (_11691 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11761 = fa_gi_fetch(param_6);\n        float _11768 = _11726 / max(_11421.z, 9.9999997473787516355514526367188e-05f);\n        float _11771 = _11761.x;\n        if (_11768 > _11771)\n        {\n            float _11784 = max(_11761.y - (_11771 * _11771), 0.0f);\n            float _11789 = _11768 - _11771;\n            float _11798 = _11784 / max(_11784 + (_11789 * _11789), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11798 * _11798) * _11798);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11691 + float2(0.5f, 10.5f);\n        float2 param_8 = _11691 + float2(1.5f, 10.5f);\n        float2 param_9 = _11691 + float2(2.5f, 10.5f);\n        float2 param_10 = _11691 + float2(3.5f, 10.5f);\n        float2 param_11 = _11691 + float2(4.5f, 10.5f);\n        float2 param_12 = _11691 + float2(5.5f, 10.5f);\n        float2 param_13 = _11691 + float2(6.5f, 10.5f);\n        float2 param_14 = _11691 + float2(7.5f, 10.5f);\n        float2 param_15 = _11691 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11522)) + (fa_gi_fetch(param_9).xyz * _11526)) + (fa_gi_fetch(param_10).xyz * _11530)) + (fa_gi_fetch(param_11).xyz * _11537)) + (fa_gi_fetch(param_12).xyz * _11544)) + (fa_gi_fetch(param_13).xyz * _11553)) + (fa_gi_fetch(param_14).xyz * _11560)) + (fa_gi_fetch(param_15).xyz * _11573)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11473 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11921;\n    if (_812_fa_gi.z > 0.5f)\n    {\n        _11921 = _11426.x;\n    }\n    else\n    {\n        _11921 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11421.w * _11921);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11941 = _812_fa_stereo_px.x > 0.0f;\n    bool _11949;\n    if (_11941)\n    {\n        _11949 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n    }\n    else\n    {\n        _11949 = _11941;\n    }\n    float4 _11950;\n    if (_11949)\n    {\n        _11950 = _812_fa_camera_pos_r;\n    }\n    else\n    {\n        _11950 = _812_fa_camera_pos;\n    }\n    float3 _11962 = normalize(_11950.xyz - fa_world_pos);\n    int _11967 = int(_812_fa_gi.x + 0.5f);\n    int _11972 = int(_812_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11972) && (k < 8); k++)\n    {\n        int param = _11967 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11962;\n        float3 _11997 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12002 = param_3 * left;\n        acc += (_11997 * _12002);\n        left -= _12002;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _13315 = 1.0f - fa_pv_cover;\n    float left = _13315;\n    if ((_812_fa_gi.y > 0.5f) && (_13315 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _13330 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13330;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_812_fa_gi_px.x > 0.5f)\n    {\n        float4 _13371 = float4(fa_world_pos, 1.0f);\n        float2 _13390 = float2(dot(_812_fa_ct_vpx, _13371), dot(_812_fa_ct_vpy, _13371)) / max(dot(_812_fa_ct_vpw, _13371), 9.9999997473787516355514526367188e-05f).xx;\n        float _13399;\n        if (_812_fa_ct_a.y > 0.5f)\n        {\n            _13399 = (_13390.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _13399 = 0.5f - (_13390.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_13390.x * 0.5f) + 0.5f, _13399) * _812_fa_ct_a.zw), int2(0, 0), int2(_812_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_812_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _812_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_812_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_812_fa_cl_info.x) + int(_812_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_812_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8898;\n    if (fa_lm.z > 0.5f)\n    {\n        _8898 = 0.0f;\n    }\n    else\n    {\n        _8898 = (1.0f - clamp(_812_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8914 = _812_fa_gi_px.y > 0.5f;\n    if ((_8898 >= 1.0f) && (!_8914))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8929 = fa_light_texel(param_1);\n    bool _8944;\n    if (_8914)\n    {\n        _8944 = (int(_8929.y + 0.5f) & (int(_812_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8944 = _8914;\n    }\n    if (_8944)\n    {\n        return 0.0f;\n    }\n    bool _8949 = _8898 < 1.0f;\n    bool _8955;\n    if (_8949)\n    {\n        _8955 = _8929.w > 0.5f;\n    }\n    else\n    {\n        _8955 = _8949;\n    }\n    return _8955 ? _8898 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9217 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9223;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9223 = normalize(_9217);\n    }\n    else\n    {\n        _9223 = normalize(_9217 - world_pos);\n    }\n    float3 _9238;\n    if (dot(gn, _9223) < 0.0f)\n    {\n        _9238 = -gn;\n    }\n    else\n    {\n        _9238 = gn;\n    }\n    return _9238;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1054_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1054_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1173 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1186 = (c - (ru * hx)) - p;\n        float3 _1192 = ru * (2.0f * hx);\n        float _1198 = max(dot(_1192, _1192), 9.9999999392252902907785028219223e-09f);\n        float _1202 = dot(_1186, _1192);\n        float t = clamp((-_1202) / _1198, 0.0f, 1.0f);\n        if (_1173)\n        {\n            float _1217 = dot(r, _1192);\n            float _1223 = _1198 - (_1217 * _1217);\n            if (abs(_1223) > (9.9999997473787516355514526367188e-06f * _1198))\n            {\n                t = clamp(((dot(r, _1186) * _1217) - _1202) / _1223, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1186) + (_1192 * t);\n    }\n    float3 q = p;\n    float _1255 = dot(r, axis);\n    bool _1263;\n    if (_1173)\n    {\n        _1263 = abs(_1255) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1263 = _1173;\n    }\n    if (_1263)\n    {\n        float _1273 = dot(c - p, axis) / _1255;\n        if (_1273 > 0.0f)\n        {\n            q = p + (r * _1273);\n        }\n    }\n    float3 _1286 = q - c;\n    float2 xy = float2(dot(_1286, ru), dot(_1286, uu));\n    if (shape > 0.5f)\n    {\n        float _1301 = length(xy);\n        if (_1301 > hx)\n        {\n            xy *= (hx / _1301);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _866 = abs(d);\n    float _868 = _866.x;\n    float _870 = _866.y;\n    bool _871 = _868 >= _870;\n    bool _879;\n    if (_871)\n    {\n        _879 = _868 >= _866.z;\n    }\n    else\n    {\n        _879 = _871;\n    }\n    int _880;\n    if (_879)\n    {\n        _880 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _893;\n        if (_870 >= _866.z)\n        {\n            _893 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _893 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _880 = _893;\n    }\n    return _880;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1092 = dot(d, right);\n    float _1096 = dot(d, up);\n    float _1107;\n    if (((_1092 * _1092) + (_1096 * _1096)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1107 = atan2(_1096, _1092) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1107 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1107 - floor(_1107)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1339 = fa_light_base(param);\n    bool _1343 = _812_fa_ambient.w > 4.5f;\n    int param_1 = _1339;\n    float4 _1347 = fa_light_texel(param_1);\n    int param_2 = _1339 + 1;\n    float4 _1352 = fa_light_texel(param_2);\n    float _1355 = _1352.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1365 = _1343 && (_1355 > 2.5f);\n    fa_light_is_area = _1365;\n    bool _1367 = _1355 < 0.5f;\n    float3 l;\n    if (_1367)\n    {\n        l = normalize(_1347.xyz);\n        if (_1343)\n        {\n            int param_3 = _1339 + 6;\n            float4 _1381 = fa_light_texel(param_3);\n            if (_1381.z > 0.5f)\n            {\n                int param_4 = _1339 + 4;\n                float4 _1391 = fa_light_texel(param_4);\n                int param_5 = _1339 + 5;\n                float4 _1396 = fa_light_texel(param_5);\n                float2 param_6 = _1381.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1391.xyz) * _1391.w, (-dot(world_pos, _1396.xyz)) * _1396.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1426 = _1347.xyz;\n        float3 _1428 = _1426 - world_pos;\n        float3 to_light = _1428;\n        float _1431 = length(_1428);\n        float reach = _1431;\n        bool front = true;\n        if (_1365)\n        {\n            int param_8 = _1339 + 7;\n            reach = max(_1431 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1339 + 4;\n            float4 _1455 = fa_light_texel(param_9);\n            int param_10 = _1339 + 5;\n            float4 _1460 = fa_light_texel(param_10);\n            int param_11 = _1339 + 6;\n            float4 _1465 = fa_light_texel(param_11);\n            float _1466 = _1465.w;\n            int param_12 = _1339 + 2;\n            float3 _1473 = normalize(fa_light_texel(param_12).xyz);\n            bool _1475 = _1466 > 1.5f;\n            bool _1483;\n            if (!_1475)\n            {\n                _1483 = dot(_1473, to_light) < 0.0f;\n            }\n            else\n            {\n                _1483 = _1475;\n            }\n            front = _1483;\n            float3 r = 0.0f.xxx;\n            bool _1488 = _812_fa_stereo_px.x > 0.0f;\n            bool _1496;\n            if (_1488)\n            {\n                _1496 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n            }\n            else\n            {\n                _1496 = _1488;\n            }\n            float4 _1497;\n            if (_1496)\n            {\n                _1497 = _812_fa_camera_pos_r;\n            }\n            else\n            {\n                _1497 = _812_fa_camera_pos;\n            }\n            float3 _1510 = _1497.xyz - world_pos;\n            bool _1514 = dot(n, n) > 0.5f;\n            bool _1522;\n            if (_1514)\n            {\n                _1522 = dot(_1510, _1510) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1522 = _1514;\n            }\n            if (_1522)\n            {\n                r = reflect(-normalize(_1510), normalize(n));\n            }\n            float3 param_13 = _1426;\n            float3 param_14 = _1473;\n            float3 param_15 = _1455.xyz;\n            float3 param_16 = _1460.xyz;\n            float param_17 = _1455.w;\n            float param_18 = _1460.w;\n            float param_19 = _1466;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1558 = length(to_light);\n        dist = _1558;\n        l = to_light / max(_1558, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1572 = reach / max(_1347.w, 0.001000000047497451305389404296875f);\n        float _1578 = clamp(1.0f - (_1572 * _1572), 0.0f, 1.0f);\n        float _1580;\n        if (front)\n        {\n            _1580 = _1578 * _1578;\n        }\n        else\n        {\n            _1580 = 0.0f;\n        }\n        atten = _1580;\n        bool _1591 = _1355 < 2.5f;\n        if ((_1355 > 1.5f) && _1591)\n        {\n            int param_22 = _1339 + 2;\n            float4 _1599 = fa_light_texel(param_22);\n            float _1609 = _1599.w;\n            int param_23 = _1339 + 3;\n            float4 _1614 = fa_light_texel(param_23);\n            float _1615 = _1614.x;\n            float cos_inner = _1615;\n            if (_1615 > 1.5f)\n            {\n                cos_inner = lerp(_1609, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1609, cos_inner, dot(-l, normalize(_1599.xyz)));\n        }\n        if (_1343 && (_1355 < 1.5f))\n        {\n            int param_24 = _1339 + 6;\n            float4 _1639 = fa_light_texel(param_24);\n            if (_1639.z > 0.5f)\n            {\n                float3 _1647 = -to_light;\n                int param_25 = _1339 + 4;\n                int param_26 = _1339 + 5;\n                float3 _1661 = fa_light_texel(param_25).xyz;\n                float3 _1665 = fa_light_texel(param_26).xyz;\n                float3 _1674 = float3(dot(_1647, _1661), dot(_1647, _1665), dot(_1647, cross(_1661, _1665)));\n                float3 param_27 = _1674;\n                int _1678 = fa_cube_face(param_27);\n                int param_28 = _1678;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1705 = float2(dot(_1674, cross(param_29, param_30)), dot(_1674, param_30)) / max(dot(_1674, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1709 = _1678 / 3;\n                float2 param_31 = _1639.xy + (float2(float(_1678 - (_1709 * 3)), float(_1709)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1705.x), 0.5f - (0.5f * _1705.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1339 + 7;\n            float4 _1739 = fa_light_texel(param_33);\n            if (_1739.z > 0.5f)\n            {\n                int param_34 = _1339 + 2;\n                int param_35 = _1339 + 4;\n                int param_36 = _1339 + 5;\n                float2 param_37 = _1739.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1343 && _1591)\n            {\n                int param_42 = _1339 + 6;\n                float4 _1786 = fa_light_texel(param_42);\n                int param_43 = _1339 + 7;\n                float4 _1791 = fa_light_texel(param_43);\n                bool _1794 = _1786.z > 0.5f;\n                bool _1801;\n                if (!_1794)\n                {\n                    _1801 = _1791.z > 0.5f;\n                }\n                else\n                {\n                    _1801 = _1794;\n                }\n                if (_1801)\n                {\n                    int param_44 = _1339 + 2;\n                    float4 _1808 = fa_light_texel(param_44);\n                    float3 _1812 = normalize(_1808.xyz);\n                    int param_45 = _1339 + 4;\n                    float4 _1817 = fa_light_texel(param_45);\n                    int param_46 = _1339 + 5;\n                    float4 _1822 = fa_light_texel(param_46);\n                    if (_1794)\n                    {\n                        float3 _1830 = -to_light;\n                        float _1837 = _1808.w;\n                        float _1853 = 0.5f / max(dot(_1830, _1812) * (sqrt(max(1.0f - (_1837 * _1837), 0.0f)) / max(_1837, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1786.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1830, _1817.xyz) * _1853), 0.5f - (dot(_1830, _1822.xyz) * _1853));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1791.z > 0.5f)\n                    {\n                        float2 param_49 = _1791.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1812;\n                        float3 param_52 = _1817.xyz;\n                        float3 param_53 = _1822.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14879 = _1352.xyz * atten;\n    if (_1343)\n    {\n        _14879 *= fa_light_tint;\n    }\n    int _1922;\n    if (_1367)\n    {\n        _1922 = 0;\n    }\n    else\n    {\n        _1922 = ((_1355 > 1.5f) && (_1355 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14890 = { l, _14879, atten, 1.0f, dist, _1922 };\n    return _14890;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2662;\n    if (i == 0)\n    {\n        _2662 = _2674_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2680;\n        if (i == 1)\n        {\n            _2680 = _2674_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2688;\n            if (i == 2)\n            {\n                _2688 = _2674_fa_shadow_split.z;\n            }\n            else\n            {\n                _2688 = _2674_fa_shadow_split.w;\n            }\n            _2680 = _2688;\n        }\n        _2662 = _2680;\n    }\n    return _2662;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2674_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3130 = fa_vsm_texel(param);\n    int _3133 = entry & 3;\n    float _3136;\n    if (_3133 == 0)\n    {\n        _3136 = _3130.x;\n    }\n    else\n    {\n        float _3144;\n        if (_3133 == 1)\n        {\n            _3144 = _3130.y;\n        }\n        else\n        {\n            float _3152;\n            if (_3133 == 2)\n            {\n                _3152 = _3130.z;\n            }\n            else\n            {\n                _3152 = _3130.w;\n            }\n            _3144 = _3152;\n        }\n        _3136 = _3144;\n    }\n    return _3136;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3179 = 0.125f * exp2(float(level));\n    float _3185 = exp2(float(got - level));\n    float _3208 = _3179 * _3185;\n    return float4(_2674_fa_vsm_win[got].xy + (floor((page + floor(((_2674_fa_vsm_win[level].xy - _2674_fa_vsm_win[got].xy) / _3179.xx) + 0.5f.xx)) / _3185.xx) * _3208), _3208, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3227 = 0.125f * exp2(float(level));\n    float2 _3236 = floor((at - _2674_fa_vsm_win[level].xy) / _3227.xx);\n    float _3238 = _3236.x;\n    bool _3239 = _3238 < 0.0f;\n    bool _3246;\n    if (!_3239)\n    {\n        _3246 = _3236.y < 0.0f;\n    }\n    else\n    {\n        _3246 = _3239;\n    }\n    bool _3253;\n    if (!_3246)\n    {\n        _3253 = _3238 >= 64.0f;\n    }\n    else\n    {\n        _3253 = _3246;\n    }\n    bool _3260;\n    if (!_3253)\n    {\n        _3260 = _3236.y >= 64.0f;\n    }\n    else\n    {\n        _3260 = _3253;\n    }\n    if (_3260)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3276 = (int2(_2674_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3236)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3276.y * 64) + _3276.x;\n    float _3288 = fa_vsm_entry(param, param_1);\n    if (_3288 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3300 = (int(_3288 + 0.5f) >> 14) & 15;\n    if (_3300 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3300;\n        float2 param_4 = _3236;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3288);\n    }\n    return float4(_2674_fa_vsm_win[level].xy + (_3236 * _3227), _3227, _3288);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3337 = int(found.w + 0.5f);\n    int _3345 = (_3337 & 16383) - 1;\n    int _3351 = int(_2674_fa_vsm_az.w + 0.5f);\n    float _3355 = found.z * 0.0078125f;\n    float _3360;\n    if (_2674_fa_shadow_bias.y > 0.0f)\n    {\n        _3360 = _2674_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3360 = found.z * 0.01171875f;\n    }\n    float _3373 = _3360 * b.z;\n    int _3399 = _3345 / _3351;\n    float2 _3410 = float2(float(_3345 - (_3399 * _3351)), float(_3399)) * 136.0f;\n    uv = ((_3410 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3373)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2674_fa_vsm_atlas.xy;\n    rect = float4((_3410 + 0.5f.xx) / _2674_fa_vsm_atlas.xy, (_3410 + 135.5f.xx) / _2674_fa_vsm_atlas.xy);\n    float _3444 = max(_2674_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3449;\n    if (_2674_fa_shadow_bias.x > 0.0f)\n    {\n        _3449 = _2674_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3449 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3373)) - _2674_fa_vsm_ax.w) * _2674_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3449 * (1.0f + (0.5f * b.w))) / _3444), _3355, _3444, ((_3355 * min(b.w, 3.0f)) * 0.5f) / _3444);\n    fa_vsm_fresh = float(_3337 >> 18);\n    return (_3337 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2977 = max(_2674_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2982 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2988 = sqrt(1.0f - (_2982 * _2982));\n    float _2996 = min(_2988 / max(_2982, 0.20000000298023223876953125f), 4.0f);\n    float _3001;\n    if (_2674_fa_shadow_bias.y > 0.0f)\n    {\n        _3001 = _2674_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3001 = 1.5f * _2674_fa_shadow_info[ci].x;\n    }\n    float4 _3026 = mul(float4(world + (n * (_3001 * _2988)), 1.0f), _2674_fa_shadow_mat[ci]);\n    rect = _2674_fa_shadow_rect[ci];\n    uv = _3026.xy;\n    z = 0.0f.xxxx;\n    float _3034 = _3026.x;\n    bool _3037 = _3034 < rect.x;\n    bool _3046;\n    if (!_3037)\n    {\n        _3046 = _3034 > rect.z;\n    }\n    else\n    {\n        _3046 = _3037;\n    }\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3026.y < rect.y;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    bool _3064;\n    if (!_3055)\n    {\n        _3064 = _3026.y > rect.w;\n    }\n    else\n    {\n        _3064 = _3055;\n    }\n    bool _3071;\n    if (!_3064)\n    {\n        _3071 = _3026.z > 1.0f;\n    }\n    else\n    {\n        _3071 = _3064;\n    }\n    if (_3071)\n    {\n        return false;\n    }\n    float _3080;\n    if (_2674_fa_shadow_bias.x > 0.0f)\n    {\n        _3080 = _2674_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3080 = 1.5f * _2674_fa_shadow_info[ci].x;\n    }\n    z = float4(_3026.z - ((_3080 * (1.0f + (0.5f * _2996))) / _2977), _2674_fa_shadow_info[ci].x, _2977, ((_2674_fa_shadow_info[ci].x * min(_2996, 3.0f)) * 0.5f) / _2977);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2721 = fa_shadow_depth(param, param_1);\n    float _2725;\n    if (conv.x < 0.5f)\n    {\n        _2725 = _2721;\n    }\n    else\n    {\n        _2725 = (conv.y * conv.z) / (conv.z - (_2721 * (conv.z - conv.y)));\n    }\n    return _2725;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2626;\n    if (gl_FragCoord.x >= _812_fa_stereo_px.x)\n    {\n        _2626 = _812_fa_stereo_px.x;\n    }\n    else\n    {\n        _2626 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2626, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2771 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2777 = float2(cos(_2771), sin(_2771));\n    float2 dir = _2777;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2786;\n        if (k < 0.0f)\n        {\n            _2786 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        float _2808 = clamp((_2786 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2826 = sqrt((float(i) + 0.5f) * 0.0625f) * _2808;\n            float2 param_3 = uv + (dir * (_2674_fa_shadow_bias.zw * _2826));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2840 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2840 < (zr - (_2826 * plane)))\n            {\n                sum += _2840;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2868 = sum / cnt;\n        float _2878;\n        if (k < 0.0f)\n        {\n            _2878 = (-k) / max(_2868, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2878 = k;\n        }\n        fa_shadow_want = ((max(zr - _2868, 0.0f) * unit) * _2878) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2777;\n    }\n    float lit = 0.0f;\n    int _2912 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2912; i_1++)\n    {\n        float _2931 = sqrt((float(i_1) + 0.5f) / float(_2912)) * radius;\n        float2 param_7 = uv + (dir * (_2674_fa_shadow_bias.zw * _2931));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2931 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2912);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_812_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4433 = int(_2674_fa_shadow_cfg.x + 0.5f);\n    if (_4433 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4442 = _2674_fa_shadow_lcfg.y > 0.5f;\n    float _4452 = dot(world - _2674_fa_shadow_eye.xyz, _2674_fa_shadow_fwd.xyz);\n    float _4455;\n    if (_4442)\n    {\n        _4455 = _2674_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4433 - 1;\n        _4455 = fa_shadow_split_at(param);\n    }\n    if (_4452 > _4455)\n    {\n        return 1.0f;\n    }\n    int _4477 = int(_2674_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4442)\n    {\n        int _4494 = int(_2674_fa_vsm_sel.w + 0.5f);\n        float _4509 = log2(max(((_2674_fa_vsm_sel.x * _4452) + _2674_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2674_fa_vsm_sel.z;\n        int _4514 = clamp(int(floor(_4509)), 0, _4494);\n        own = _4514;\n        if (((_2674_fa_shadow_cfg.y > 0.0f) && (_4509 > 0.0f)) && (_4514 < _4494))\n        {\n            t = clamp((frac(_4509) - (1.0f - _2674_fa_shadow_cfg.y)) / _2674_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4539 = (_4477 == 2) && (own < _4494);\n        wide = _4539;\n        int _4541;\n        if (_4539)\n        {\n            _4541 = min((own + 2), _4494);\n        }\n        else\n        {\n            _4541 = own;\n        }\n        m = _4541;\n        end = _4494 + 1;\n        tries = _4494 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4557 = _4433 > 1;\n        bool _4564;\n        if (_4557)\n        {\n            _4564 = _4452 > _2674_fa_shadow_split.x;\n        }\n        else\n        {\n            _4564 = _4557;\n        }\n        if (_4564)\n        {\n            m = 1;\n        }\n        bool _4568 = _4433 > 2;\n        bool _4575;\n        if (_4568)\n        {\n            _4575 = _4452 > _2674_fa_shadow_split.y;\n        }\n        else\n        {\n            _4575 = _4568;\n        }\n        if (_4575)\n        {\n            m = 2;\n        }\n        bool _4579 = _4433 > 3;\n        bool _4586;\n        if (_4579)\n        {\n            _4586 = _4452 > _2674_fa_shadow_split.z;\n        }\n        else\n        {\n            _4586 = _4579;\n        }\n        if (_4586)\n        {\n            m = 3;\n        }\n        int _4590 = min(_4433, 4);\n        end = _4590;\n        tries = _4590;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4442)\n    {\n        pa = float4(dot(world, _2674_fa_vsm_ax.xyz), dot(world, _2674_fa_vsm_ay.xyz), dot(n, _2674_fa_vsm_ax.xyz), dot(n, _2674_fa_vsm_ay.xyz));\n        float _4626 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4632 = sqrt(1.0f - (_4626 * _4626));\n        pb = float4(dot(world, _2674_fa_vsm_az.xyz), dot(n, _2674_fa_vsm_az.xyz), _4632, min(_4632 / max(_4626, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4725;\n    int _4796;\n    float _4824;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4442)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4679 = fa_vsm_page_at(param_1, param_2);\n            float _4681 = _4679.w;\n            bool _4682 = _4681 >= 0.0f;\n            has = _4682;\n            none = (_4681 > (-1.5f)) && (!_4682);\n            if (_4682)\n            {\n                float4 param_3 = _4679;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4702 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4702;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4718 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4718;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4725 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4725 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4477;\n            float param_25 = _2674_fa_shadow_cfg.w;\n            float param_26 = _4725;\n            float _4767 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4767;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4796 = end;\n            }\n            else\n            {\n                _4796 = m + 1;\n            }\n            m = _4796;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4442)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2674_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4824 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4824 = _2674_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4843 = _2674_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4824, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4452 - (fa_shadow_split_at(param_29) - _4843)) / _4843, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4442)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4442)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4892 = max(_2674_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2674_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4452 - (_2674_fa_shadow_split.x - _4892)) / _4892, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4913;\n        if ((found + 1) < _4433)\n        {\n            _4913 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4913 = 1.0f;\n        }\n        s = lerp(s, _4913, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5087 = _812_fa_ct_b.y > 0.5f;\n    bool _5093;\n    if (_5087)\n    {\n        _5093 = _812_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5093 = _5087;\n    }\n    if (_5093)\n    {\n        float _5107 = dot(_812_fa_ct_fwd.xyz, fa_world_pos) + _812_fa_ct_fwd.w;\n        float4 _5115 = float4(fa_world_pos, 1.0f);\n        float _5121 = dot(_812_fa_ct_vpw, _5115);\n        if (_5121 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5140 = float2(dot(_812_fa_ct_vpx, _5115), dot(_812_fa_ct_vpy, _5115)) / _5121.xx;\n            float _5145 = (_5140.x * 0.5f) + 0.5f;\n            float _5149;\n            if (_812_fa_ct_a.y > 0.5f)\n            {\n                _5149 = (_5140.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5149 = 0.5f - (_5140.y * 0.5f);\n            }\n            bool _5165 = _5145 >= 0.0f;\n            bool _5171;\n            if (_5165)\n            {\n                _5171 = _5145 < 1.0f;\n            }\n            else\n            {\n                _5171 = _5165;\n            }\n            bool _5177;\n            if (_5171)\n            {\n                _5177 = _5149 >= 0.0f;\n            }\n            else\n            {\n                _5177 = _5171;\n            }\n            bool _5183;\n            if (_5177)\n            {\n                _5183 = _5149 < 1.0f;\n            }\n            else\n            {\n                _5183 = _5177;\n            }\n            if (_5183)\n            {\n                float4 _5207 = fa_screen_tex.Load(int3(clamp(int2(float2(_5145, _5149) * _812_fa_ct_a.zw), int2(0, 0), int2(_812_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5210 = _5207.w > 0.5f;\n                bool _5226;\n                if (_5210)\n                {\n                    _5226 = abs(_5107 - _5207.x) <= (((0.00200000009499490261077880859375f * _5107) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5226 = _5210;\n                }\n                if (_5226)\n                {\n                    rt_hit = true;\n                    rt_vis = _5207.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5235 = _812_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5235)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5248 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5248;\n    }\n    if (rt_hit)\n    {\n        float _5253;\n        if (_5235)\n        {\n            _5253 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5253 = rt_vis;\n        }\n        return _5253;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5271 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5278 = fa_screen_tex.Load(int3(_5271, 0));\n    bool _5281 = _5278.w > 0.5f;\n    bool _5291;\n    if (_5281)\n    {\n        _5291 = abs(d - _5278.x) <= tol;\n    }\n    else\n    {\n        _5291 = _5281;\n    }\n    if (_5291)\n    {\n        best = min(best, mod(floor(_5278.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5271;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3508 = int(face.y + 0.5f);\n    int _3519 = 32 >> _3508;\n    int _3522 = 32 >> ((want < _3508) ? _3508 : want);\n    int n = _3522;\n    float2 _3534 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3546 = int2(clamp(floor(_3534 * float(_3522)), 0.0f.xx, float(_3522 - 1).xx));\n    int2 page = _3546;\n    int _3564 = (((((_3519 * _3519) - (_3522 * _3522)) * 4) / 3) + (_3546.y * _3522)) + _3546.x;\n    int param = int(face.x + 0.5f) + (_3564 >> 2);\n    float4 _3574 = fa_light_texel(param);\n    int _3577 = _3564 & 3;\n    float _3581;\n    if (_3577 == 0)\n    {\n        _3581 = _3574.x;\n    }\n    else\n    {\n        float _3589;\n        if (_3577 == 1)\n        {\n            _3589 = _3574.y;\n        }\n        else\n        {\n            float _3597;\n            if (_3577 == 2)\n            {\n                _3597 = _3574.z;\n            }\n            else\n            {\n                _3597 = _3574.w;\n            }\n            _3589 = _3597;\n        }\n        _3581 = _3589;\n    }\n    if (_3581 < 0.5f)\n    {\n        return -1;\n    }\n    int _3616 = int(_3581 + 0.5f);\n    int _3620 = (_3616 >> 14) & 15;\n    int _3622 = 32 >> _3620;\n    n = _3622;\n    float _3625 = float(_3622);\n    page = int2(clamp(floor(_3534 * _3625), 0.0f.xx, float(_3622 - 1).xx));\n    int _3637 = (_3616 & 16383) - 1;\n    int _3642 = int(_2674_fa_vsm_az.w + 0.5f);\n    float _3653 = ((2.0f * face.z) * q.z) / (_3625 * 128.0f);\n    float _3658;\n    if (biases.y > 0.0f)\n    {\n        _3658 = biases.y;\n    }\n    else\n    {\n        _3658 = 1.5f * _3653;\n    }\n    float3 _3672 = q + (dq * _3658);\n    float _3680 = _3672.z;\n    int _3700 = _3637 / _3642;\n    float2 _3710 = float2(float(_3637 - (_3700 * _3642)), float(_3700)) * 136.0f;\n    uv = ((_3710 + 4.0f.xx) + clamp(((((_3672.xy / ((2.0f * face.z) * max(_3680, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2674_fa_vsm_atlas.xy;\n    rect = float4((_3710 + 0.5f.xx) / _2674_fa_vsm_atlas.xy, (_3710 + 135.5f.xx) / _2674_fa_vsm_atlas.xy);\n    float _3740;\n    if (biases.x > 0.0f)\n    {\n        _3740 = biases.x;\n    }\n    else\n    {\n        _3740 = 1.5f * _3653;\n    }\n    z = float4(_3680 - (_3740 * (1.0f + (0.5f * biases.z))), _3653, (_3653 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3616 >> 18);\n    return _3620;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3774 = _812_fa_pbr.z < 0.5f;\n    bool _3781;\n    if (!_3774)\n    {\n        _3781 = _2674_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3781 = _3774;\n    }\n    if (_3781)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2674_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3794 = fa_light_texel(param);\n    float _3795 = _3794.x;\n    if (_3795 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3804 = int(_3795 + 0.5f);\n    int param_1 = _3804;\n    float4 _3808 = fa_light_texel(param_1);\n    int param_2 = _3804 + 1;\n    float4 _3813 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3816 = _3808.y;\n    if (_3816 > 0.0f)\n    {\n        float _3833 = 1.0f - smoothstep(0.75f * _3816, _3816, length(world - _2674_fa_shadow_eye.xyz));\n        fade = _3833;\n        if (_3833 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3841 = _3808.x;\n    bool _3842 = _3841 > 2.5f;\n    int face = 0;\n    bool _3846 = _3841 > 3.5f;\n    bool _3858;\n    if (!_3846)\n    {\n        bool _3851 = !_3842;\n        bool _3857;\n        if (_3851)\n        {\n            _3857 = _3841 > 1.5f;\n        }\n        else\n        {\n            _3857 = _3851;\n        }\n        _3858 = _3857;\n    }\n    else\n    {\n        _3858 = _3846;\n    }\n    if (_3858)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3872 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3878 = sqrt(1.0f - (_3872 * _3872));\n    int _3883 = int(_3808.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3842)\n    {\n        int param_4 = _3804 + 2;\n        float4 _3902 = fa_light_texel(param_4);\n        int param_5 = (_3804 + 3) + face;\n        float4 _3909 = fa_light_texel(param_5);\n        if (_3909.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3920 = world - lpos;\n        float3 axis;\n        if (_3846)\n        {\n            int param_6 = face;\n            float3 param_7 = _3920;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3878;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3804 + 4;\n            float3 _3950 = fa_light_texel(param_12).xyz;\n            int param_13 = _3804 + 5;\n            float3 _3956 = fa_light_texel(param_13).xyz;\n            int param_14 = _3804 + 6;\n            float3 _3962 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3920, _3950), dot(_3920, _3956), dot(_3920, _3962));\n            float3 _3982 = float3(dot(n, _3950), dot(n, _3956), dot(n, _3962));\n            axis = _3982;\n            dq = _3982 * _3878;\n        }\n        planes = _3902.xy;\n        bool _3992 = q.z < _3902.x;\n        bool _4001;\n        if (!_3992)\n        {\n            _4001 = q.z > planes.y;\n        }\n        else\n        {\n            _4001 = _3992;\n        }\n        bool _4014;\n        if (!_4001)\n        {\n            _4014 = abs(q.x) > (_3902.w * q.z);\n        }\n        else\n        {\n            _4014 = _4001;\n        }\n        bool _4027;\n        if (!_4014)\n        {\n            _4027 = abs(q.y) > (_3902.w * q.z);\n        }\n        else\n        {\n            _4027 = _4014;\n        }\n        if (_4027)\n        {\n            return 1.0f;\n        }\n        float _4034 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3813.xy, min(sqrt(1.0f - (_4034 * _4034)) / max(abs(dot(n, _3920)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3909.xy, _3902.w, 0.0f);\n        int _4107 = clamp(int(floor(log2(max(max((_2674_fa_vsm_sel.x * dot(world - _2674_fa_shadow_eye.xyz, _2674_fa_shadow_fwd.xyz)) + _2674_fa_vsm_sel.y, 0.0f) / max(_3902.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3813.z)), int(_3909.z + 0.5f), 5);\n        own = _4107;\n        bool _4112 = (_3883 == 2) && (_4107 < 5);\n        wide = _4112;\n        tries = _4112 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4121 = (_3804 + 2) + (face * 6);\n        int param_15 = _4121;\n        int param_16 = _4121 + 1;\n        int param_17 = _4121 + 3;\n        float4 _4135 = fa_light_texel(param_17);\n        int param_18 = _4121 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4121 + 5;\n        float4 _4144 = fa_light_texel(param_19);\n        float _4156 = _4144.x * max(dot(_4135, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4173 = clamp(dot(n, _4135.xyz), -1.0f, 1.0f);\n        float _4192 = min(sqrt(1.0f - (_4173 * _4173)) / max(abs(dot(n, world - lpos)) / max(dot(_4135, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4195 = _3813.y;\n        float _4197;\n        if (_4195 > 0.0f)\n        {\n            _4197 = _4195;\n        }\n        else\n        {\n            _4197 = 1.5f * _4156;\n        }\n        float4 _4217 = float4(world + (n * (_4197 * _3878)), 1.0f);\n        float _4221 = dot(_4135, _4217);\n        if (_4221 < _4144.y)\n        {\n            return 1.0f;\n        }\n        float2 _4238 = float2(dot(fa_light_texel(param_15), _4217), dot(fa_light_texel(param_16), _4217)) / _4221.xx;\n        uv = _4238;\n        bool _4243 = _4238.x < rect.x;\n        bool _4252;\n        if (!_4243)\n        {\n            _4252 = uv.x > rect.z;\n        }\n        else\n        {\n            _4252 = _4243;\n        }\n        bool _4261;\n        if (!_4252)\n        {\n            _4261 = uv.y < rect.y;\n        }\n        else\n        {\n            _4261 = _4252;\n        }\n        bool _4270;\n        if (!_4261)\n        {\n            _4270 = uv.y > rect.w;\n        }\n        else\n        {\n            _4270 = _4261;\n        }\n        if (_4270)\n        {\n            return 1.0f;\n        }\n        float _4276 = _3813.x;\n        float _4278;\n        if (_4276 > 0.0f)\n        {\n            _4278 = _4276;\n        }\n        else\n        {\n            _4278 = 1.5f * _4156;\n        }\n        z = float4(_4221 - (_4278 * (1.0f + (0.5f * _4192))), _4156, (_4156 * min(_4192, 3.0f)) * 0.5f, 0.0f);\n        planes = _4144.yz;\n    }\n    float s = -1.0f;\n    int _4318;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4350;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3842)\n        {\n            if (wide)\n            {\n                _4318 = min((own + 2), 5);\n            }\n            else\n            {\n                _4318 = own;\n            }\n            int param_20 = _4318;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4339 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4339;\n            if (_4339 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4350 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4350 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3883;\n        float param_37 = _3808.w;\n        float param_38 = _4350;\n        float _4393 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4393 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4393;\n        if (_3842)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4413;\n    if (s < 0.0f)\n    {\n        _4413 = 1.0f;\n    }\n    else\n    {\n        _4413 = lerp(1.0f, s, fade);\n    }\n    return _4413;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5655 = _812_fa_ct_b.w > 0.5f;\n    bool _5661;\n    if (_5655)\n    {\n        _5661 = _812_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5661 = _5655;\n    }\n    bool _5667;\n    if (_5661)\n    {\n        _5667 = _2674_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5667 = _5661;\n    }\n    if (_5667)\n    {\n        int param = (int(_2674_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5679 = fa_light_texel(param);\n        float _5680 = _5679.z;\n        if (_5680 > 0.5f)\n        {\n            traced = true;\n            float _5693 = dot(_812_fa_ct_fwd.xyz, world) + _812_fa_ct_fwd.w;\n            float _5698 = fa_rt_slope;\n            float _5699 = ((0.00200000009499490261077880859375f * _5693) + 0.00999999977648258209228515625f) + _5698;\n            float4 _5705 = float4(world, 1.0f);\n            float _5710 = dot(_812_fa_ct_vpw, _5705);\n            if (_5710 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5727 = float2(dot(_812_fa_ct_vpx, _5705), dot(_812_fa_ct_vpy, _5705)) / _5710.xx;\n                float _5732 = (_5727.x * 0.5f) + 0.5f;\n                float _5736;\n                if (_812_fa_ct_a.y > 0.5f)\n                {\n                    _5736 = (_5727.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5736 = 0.5f - (_5727.y * 0.5f);\n                }\n                bool _5752 = _5732 >= 0.0f;\n                bool _5758;\n                if (_5752)\n                {\n                    _5758 = _5732 < 1.0f;\n                }\n                else\n                {\n                    _5758 = _5752;\n                }\n                bool _5764;\n                if (_5758)\n                {\n                    _5764 = _5736 >= 0.0f;\n                }\n                else\n                {\n                    _5764 = _5758;\n                }\n                bool _5770;\n                if (_5764)\n                {\n                    _5770 = _5736 < 1.0f;\n                }\n                else\n                {\n                    _5770 = _5764;\n                }\n                if (_5770)\n                {\n                    int2 _5777 = int2(_812_fa_ct_a.zw);\n                    int2 _5788 = clamp(int2(float2(_5732, _5736) * _812_fa_ct_a.zw), int2(0, 0), _5777 - int2(1, 1));\n                    float _5792;\n                    if (_5680 < 1.5f)\n                    {\n                        _5792 = 1.0f;\n                    }\n                    else\n                    {\n                        _5792 = (_5680 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5807 = fa_screen_tex.Load(int3(_5788, 0));\n                    bool _5810 = _5807.w > 0.5f;\n                    bool _5820;\n                    if (_5810)\n                    {\n                        _5820 = abs(_5693 - _5807.x) <= _5699;\n                    }\n                    else\n                    {\n                        _5820 = _5810;\n                    }\n                    if (_5820)\n                    {\n                        best = mod(floor(_5807.z / _5792), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5788;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5788 + int2(-1, -1);\n                        int2 param_2 = _5777;\n                        float param_3 = _5693;\n                        float param_4 = _5699;\n                        float param_5 = _5792;\n                        float param_6 = best;\n                        float _5845 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5845;\n                        int2 param_7 = _5788 + int2(0, -1);\n                        int2 param_8 = _5777;\n                        float param_9 = _5693;\n                        float param_10 = _5699;\n                        float param_11 = _5792;\n                        float param_12 = _5845;\n                        float _5859 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5859;\n                        int2 param_13 = _5788 + int2(1, -1);\n                        int2 param_14 = _5777;\n                        float param_15 = _5693;\n                        float param_16 = _5699;\n                        float param_17 = _5792;\n                        float param_18 = _5859;\n                        float _5873 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5873;\n                        int2 param_19 = _5788 + int2(-1, 0);\n                        int2 param_20 = _5777;\n                        float param_21 = _5693;\n                        float param_22 = _5699;\n                        float param_23 = _5792;\n                        float param_24 = _5873;\n                        float _5887 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5887;\n                        int2 param_25 = _5788 + int2(1, 0);\n                        int2 param_26 = _5777;\n                        float param_27 = _5693;\n                        float param_28 = _5699;\n                        float param_29 = _5792;\n                        float param_30 = _5887;\n                        float _5901 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5901;\n                        int2 param_31 = _5788 + int2(-1, 1);\n                        int2 param_32 = _5777;\n                        float param_33 = _5693;\n                        float param_34 = _5699;\n                        float param_35 = _5792;\n                        float param_36 = _5901;\n                        float _5915 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5915;\n                        int2 param_37 = _5788 + int2(0, 1);\n                        int2 param_38 = _5777;\n                        float param_39 = _5693;\n                        float param_40 = _5699;\n                        float param_41 = _5792;\n                        float param_42 = _5915;\n                        float _5929 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5929;\n                        int2 param_43 = _5788 + int2(1, 1);\n                        int2 param_44 = _5777;\n                        float param_45 = _5693;\n                        float param_46 = _5699;\n                        float param_47 = _5792;\n                        float param_48 = _5929;\n                        float _5943 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5943;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5946 = !traced;\n    bool _5953;\n    if (!_5946)\n    {\n        _5953 = _812_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5953 = _5946;\n    }\n    if (_5953)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5966 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5966;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8097 = _812_fa_ct_a.x < 0.5f;\n    bool _8104;\n    if (!_8097)\n    {\n        _8104 = _2674_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2674_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8117 = fa_light_texel(param);\n    float _8118 = _8117.y;\n    float len = _8118;\n    if (_8118 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8128 = _812_fa_stereo_px.x > 0.0f;\n    bool _8136;\n    if (_8128)\n    {\n        _8136 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n    }\n    else\n    {\n        _8136 = _8128;\n    }\n    float4 _8137;\n    if (_8136)\n    {\n        _8137 = _812_fa_camera_pos_r;\n    }\n    else\n    {\n        _8137 = _812_fa_camera_pos;\n    }\n    float _8148 = length(world - _8137.xyz);\n    float _8157 = 1.0f - smoothstep(0.5f * _812_fa_ct_b.x, _812_fa_ct_b.x, _8148);\n    if (_8157 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8163 = len;\n    float _8166 = min(_8163, 0.89999997615814208984375f * dist);\n    len = _8166;\n    float _8171 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8148);\n    float _8176 = _8171 + (0.5f * _8166);\n    float3 _8182 = world + (gn * _8171);\n    float _8184 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8245;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8199 = (float(k) + _8184) * 0.083333335816860198974609375f;\n        float3 _8207 = _8182 + (l * (_8199 * len));\n        float4 _8213 = float4(_8207, 1.0f);\n        float _8218 = dot(_812_fa_ct_vpw, _8213);\n        if (_8218 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8236 = float2(dot(_812_fa_ct_vpx, _8213), dot(_812_fa_ct_vpy, _8213)) / _8218.xx;\n        float _8240 = _8236.x * 0.5f;\n        float _8241 = _8240 + 0.5f;\n        if (_812_fa_ct_a.y > 0.5f)\n        {\n            _8245 = (_8236.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8245 = 0.5f - (_8236.y * 0.5f);\n        }\n        bool _8261 = _8241 < 0.0f;\n        bool _8268;\n        if (!_8261)\n        {\n            _8268 = _8241 >= 1.0f;\n        }\n        else\n        {\n            _8268 = _8261;\n        }\n        bool _8275;\n        if (!_8268)\n        {\n            _8275 = _8245 < 0.0f;\n        }\n        else\n        {\n            _8275 = _8268;\n        }\n        bool _8282;\n        if (!_8275)\n        {\n            _8282 = _8245 >= 1.0f;\n        }\n        else\n        {\n            _8282 = _8275;\n        }\n        if (_8282)\n        {\n            break;\n        }\n        float4 _8306 = fa_screen_tex.Load(int3(clamp(int2(float2(_8241, _8245) * _812_fa_ct_a.zw), int2(0, 0), int2(_812_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8306.w < 0.5f)\n        {\n            continue;\n        }\n        float _8324 = (dot(_812_fa_ct_fwd.xyz, _8207) + _812_fa_ct_fwd.w) - _8306.x;\n        if ((_8324 > _8171) && (_8324 < _8176))\n        {\n            occ = max(occ, (1.0f - (_8199 * _8199)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8241, 0.5f - _8240), min(_8245, 1.0f - _8245))));\n        }\n    }\n    return 1.0f - (occ * _8157);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9022 = fa_baked_keep(param);\n    if (_9022 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14960 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14960;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9048 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14962 = _9048.color;\n    float _14963 = _9048.attenuation;\n    float _14964 = _9048.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9052 = shadow_always || fa_light_is_area;\n    bool _9059;\n    if (!_9052)\n    {\n        _9059 = _2674_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9059 = _9052;\n    }\n    bool _9068;\n    if (!_9059)\n    {\n        _9068 = dot(seen, _9048.direction) > 0.0f;\n    }\n    else\n    {\n        _9068 = _9059;\n    }\n    bool _9077;\n    if (!_9068)\n    {\n        _9077 = dot(coat, _9048.direction) > 0.0f;\n    }\n    else\n    {\n        _9077 = _9068;\n    }\n    bool _9084;\n    if (_9077)\n    {\n        _9084 = _9048.type == 0;\n    }\n    else\n    {\n        _9084 = _9077;\n    }\n    if (_9084 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9048.direction;\n        float _9095 = fa_shadow_factor(param_5, param_6);\n        _14964 = _9095;\n        _14962 = (_14962 * _9095) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9112;\n        if (_9077)\n        {\n            _9112 = _9048.type != 0;\n        }\n        else\n        {\n            _9112 = _9077;\n        }\n        bool _9118;\n        if (_9112)\n        {\n            _9118 = _14963 > 0.0f;\n        }\n        else\n        {\n            _9118 = _9112;\n        }\n        if (_9118)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9048.direction;\n            float _9137 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14964 = _9137;\n            _14962 = (_14962 * _9137) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9156;\n    if (_9077)\n    {\n        _9156 = _812_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9156 = _9077;\n    }\n    bool _9162;\n    if (_9156)\n    {\n        _9162 = _14963 > 0.0f;\n    }\n    else\n    {\n        _9162 = _9156;\n    }\n    if (_9162)\n    {\n        float _9169;\n        if (_9048.type == 0)\n        {\n            _9169 = 1000000000.0f;\n        }\n        else\n        {\n            _9169 = _9048._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9048.direction;\n        float param_18 = _9169;\n        float _9187 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14964 *= _9187;\n        _14962 *= _9187;\n    }\n    float _9200 = _14963;\n    float _9201 = _9200 * _9022;\n    _14963 = _9201;\n    float3 _9205 = _14962;\n    float3 _9206 = _9205 * _9022;\n    _14962 = _9206;\n    LightSample _14979 = { _9048.direction, _9206, _9201, _14964, _9048._distance, _9048.type };\n    return _14979;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9277 = v - (n * dot(v, n));\n    float3 t = _9277;\n    float _9281 = dot(_9277, _9277);\n    float l2 = _9281;\n    if (_9281 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9291;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9291 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9291 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9291;\n        l2 = dot(_9291, _9291);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9678;\n    if ((j == 0) || (j == 7))\n    {\n        _9678 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9688;\n        if ((j == 3) || (j == 4))\n        {\n            _9688 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9688 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9678 = _9688;\n    }\n    float _9709;\n    if ((j == 1) || (j == 2))\n    {\n        _9709 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9718;\n        if ((j == 5) || (j == 6))\n        {\n            _9718 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9718 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9709 = _9718;\n    }\n    return (pc + (ex * _9678)) + (ey * _9709);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9326 = dot(a, a);\n    float _9330 = dot(b, b);\n    if ((_9326 < 1.0000000195414813782625560981111e-24f) || (_9330 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9344 = a * rsqrt(_9326);\n    float3 _9349 = b * rsqrt(_9330);\n    float _9353 = dot(_9344, _9349);\n    float _9356 = abs(_9353);\n    float g = (((((((((((0.0416471660137176513671875f * _9356) - 0.1924748718738555908203125f) * _9356) + 0.4179156124591827392578125f) * _9356) - 0.616057217121124267578125f) * _9356) + 0.777722418308258056640625f) * _9356) - 0.999542415142059326171875f) * _9356) + 1.570791721343994140625f;\n    if (_9353 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9353 * _9353), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9344, _9349) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9413 = a.z > 0.0f;\n    bool _9417 = b.z > 0.0f;\n    if (_9413 && _9417)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9413 != _9417)\n        {\n            float3 _9452 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9452.z = 0.0f;\n            if (_9413)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9452;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9452;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9452;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9452;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9501 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9527 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9553 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9579 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9501;\n    float3 param_1 = _9527;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9527;\n    float3 param_7 = _9553;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9553;\n    float3 param_13 = _9579;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9579;\n    float3 param_19 = _9501;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9747 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9765;\n    for (int k = 0; k < (2 * _9747); k++)\n    {\n        bool _9762 = k >= _9747;\n        if (_9762)\n        {\n            _9765 = k - _9747;\n        }\n        else\n        {\n            _9765 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9747 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9811 = 2 * _9765;\n            int param_4 = _9811 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9811 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9811 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9848 = _9762.xxxx;\n        float4 param_16 = float4(_9848.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9848.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9848.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9848.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9859 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9762)\n        {\n            float2 _15295 = sum;\n            _15295.y = _15295.y + _9859;\n            sum = _15295;\n        }\n        else\n        {\n            float2 _15298 = sum;\n            _15298.x = _15298.x + _9859;\n            sum = _15298;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9883 = fa_light_base(param);\n    int param_1 = _9883;\n    int param_2 = _9883 + 1;\n    int param_3 = _9883 + 2;\n    int param_4 = _9883 + 4;\n    float4 _9905 = fa_light_texel(param_4);\n    int param_5 = _9883 + 5;\n    float4 _9910 = fa_light_texel(param_5);\n    int param_6 = _9883 + 6;\n    float4 _9915 = fa_light_texel(param_6);\n    float _9916 = _9915.w;\n    float3 _9921 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9923 = _9916 < 1.5f;\n    bool _9930;\n    if (_9923)\n    {\n        _9930 = dot(normalize(fa_light_texel(param_3).xyz), _9921) >= 0.0f;\n    }\n    else\n    {\n        _9930 = _9923;\n    }\n    if (_9930)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9939 = (_9916 > 0.5f) && _9923;\n    float _9943 = _9939 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9946 = _9905.xyz;\n    float _9948 = _9905.w;\n    float3 _9954 = _9910.xyz;\n    float _9956 = _9910.w;\n    float3 up = _9954 * (_9956 * _9943);\n    float _9962;\n    if (_9939)\n    {\n        _9962 = (3.1415927410125732421875f * _9948) * _9948;\n    }\n    else\n    {\n        _9962 = (4.0f * _9948) * _9956;\n    }\n    if (_9916 > 1.5f)\n    {\n        float3 _9988 = cross(_9946, -_9921);\n        float3 perp = _9988;\n        float _9992 = dot(_9988, _9988);\n        float3 _9995;\n        if (_9992 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9995 = perp * rsqrt(_9992);\n        }\n        else\n        {\n            _9995 = _9954;\n        }\n        perp = _9995;\n        up = _9995 * _9956;\n    }\n    float _10016 = max(_9962, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10026 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10026;\n    float3 param_10 = n;\n    float3 param_11 = _9921;\n    float3 param_12 = _10026;\n    float3 param_13 = n;\n    float3 param_14 = _9946 * (_9948 * _9943);\n    float3 param_15 = _10026;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10057 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10057;\n    float2 param_21 = _10057 + float2(64.0f, 0.0f);\n    float4 _10067 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9916;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10079 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10079.x) + (((f0 * _10067.x) + ((f90.xxx - f0) * _10067.y)) * _10079.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9921, _9921)) + _10016) / _10016) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7708 = 1.0f / alpha;\n    return ((2.0f + _7708) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7708)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7743 = max(dot(L.nc, l), 0.0f);\n    float _7749 = max(dot(L.nc, h), 0.0f);\n    float _7758 = ((_7749 * _7749) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7758) * _7758)) * (0.5f / max(lerp((2.0f * _7743) * L.coat_ndv, _7743 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7743)) * _7743;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10116;\n    if (L.sheen_on)\n    {\n        _10116 = L.sheen_scale;\n    }\n    else\n    {\n        _10116 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10116);\n    float3 _10129 = normalize(l + v);\n    int param = li;\n    float3 _10140 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10149 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10129), 0.0f);\n        float param_3 = _10149;\n        float param_4 = ndv;\n        result += ((L.sheen * _10140) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10149)) * _10149) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10129;\n        float param_8 = max(dot(v, _10129), 0.0f);\n        result += (_10140 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7611 = tdh / at;\n    float _7615 = bdh / ab;\n    float _7627 = ((_7611 * _7611) + (_7615 * _7615)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7627) * _7627);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7811 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7815 = max(_7811 * 0.25f, 1.0f);\n    float _7837 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7841 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7837) * pow(sqrt(max(1.0f - (_7837 * _7837), 0.0f)), _7811)) * (_7811 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7841) * pow(sqrt(max(1.0f - (_7841 * _7841), 0.0f)), _7815)) * (_7815 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7888 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7901 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7967 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7967) * _7967);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7901 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7888);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7901;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7901 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7888, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7888));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5313 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5320 = fa_screen_tex.Load(int3(_5313, 0));\n    float _5326 = abs(d - _5320.x);\n    if ((_5320.w > 0.5f) && (_5326 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5326;\n        fa_rt_many_px = _5313;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5343 = float4(world, 1.0f);\n    float2 _5362 = float2(dot(_812_fa_ct_vpx, _5343), dot(_812_fa_ct_vpy, _5343)) / max(dot(_812_fa_ct_vpw, _5343), 9.9999997473787516355514526367188e-05f).xx;\n    float _5371;\n    if (_812_fa_ct_a.y > 0.5f)\n    {\n        _5371 = (_5362.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5371 = 0.5f - (_5362.y * 0.5f);\n    }\n    int2 _5389 = int2(_812_fa_ct_a.zw);\n    int2 _5400 = clamp(int2(float2((_5362.x * 0.5f) + 0.5f, _5371) * _812_fa_ct_a.zw), int2(0, 0), _5389 - int2(1, 1));\n    float _5409 = dot(_812_fa_ct_fwd.xyz, world) + _812_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5400;\n    int2 param_1 = _5389;\n    float param_2 = _5409;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5409)))\n    {\n        int2 param_3 = _5400 + int2(-1, 0);\n        int2 param_4 = _5389;\n        float param_5 = _5409;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5400 + int2(1, 0);\n        int2 param_7 = _5389;\n        float param_8 = _5409;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5400 + int2(0, -1);\n        int2 param_10 = _5389;\n        float param_11 = _5409;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5400 + int2(0, 1);\n        int2 param_13 = _5389;\n        float param_14 = _5409;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5400 + int2(-1, -1);\n        int2 param_16 = _5389;\n        float param_17 = _5409;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5400 + int2(1, -1);\n        int2 param_19 = _5389;\n        float param_20 = _5409;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5400 + int2(-1, 1);\n        int2 param_22 = _5389;\n        float param_23 = _5409;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5400 + int2(1, 1);\n        int2 param_25 = _5389;\n        float param_26 = _5409;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5400 + int2(-2, 0);\n        int2 param_28 = _5389;\n        float param_29 = _5409;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5400 + int2(2, 0);\n        int2 param_31 = _5389;\n        float param_32 = _5409;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5400 + int2(0, -2);\n        int2 param_34 = _5389;\n        float param_35 = _5409;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5400 + int2(0, 2);\n        int2 param_37 = _5389;\n        float param_38 = _5409;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5400 + int2(-2, -2);\n        int2 param_40 = _5389;\n        float param_41 = _5409;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5400 + int2(2, -2);\n        int2 param_43 = _5389;\n        float param_44 = _5409;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5400 + int2(-2, 2);\n        int2 param_46 = _5389;\n        float param_47 = _5409;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5400 + int2(2, 2);\n        int2 param_49 = _5389;\n        float param_50 = _5409;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5400 + int2(-3, 0);\n        int2 param_52 = _5389;\n        float param_53 = _5409;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5400 + int2(3, 0);\n        int2 param_55 = _5389;\n        float param_56 = _5409;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5400 + int2(0, -3);\n        int2 param_58 = _5389;\n        float param_59 = _5409;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5400 + int2(0, 3);\n        int2 param_61 = _5389;\n        float param_62 = _5409;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5623 = _5389.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5623, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5623, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6876 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6879 = _6876.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6879 * _6879, exp2((-9.27999973297119140625f) * ndv)) * _6879) + _6876.y)) + _6876.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6311 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6318 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6325 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6331 = dot(bx.xyz, d);\n    float _6335 = dot(by.xyz, d);\n    float _6339 = dot(bz.xyz, d);\n    float _6345;\n    if (_6331 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6345 = (1.0f - _6311) / _6331;\n    }\n    else\n    {\n        float _6359;\n        if (_6331 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6359 = ((-1.0f) - _6311) / _6331;\n        }\n        else\n        {\n            _6359 = 1000000015047466219876688855040.0f;\n        }\n        _6345 = _6359;\n    }\n    float tx = _6345;\n    float _6376;\n    if (_6335 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6376 = (1.0f - _6318) / _6335;\n    }\n    else\n    {\n        float _6389;\n        if (_6335 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6389 = ((-1.0f) - _6318) / _6335;\n        }\n        else\n        {\n            _6389 = 1000000015047466219876688855040.0f;\n        }\n        _6376 = _6389;\n    }\n    float ty = _6376;\n    float _6405;\n    if (_6339 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6405 = (1.0f - _6325) / _6339;\n    }\n    else\n    {\n        float _6418;\n        if (_6339 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6418 = ((-1.0f) - _6325) / _6339;\n        }\n        else\n        {\n            _6418 = 1000000015047466219876688855040.0f;\n        }\n        _6405 = _6418;\n    }\n    float _6430 = tx;\n    float _6433 = (_6430 > 0.0f) ? _6430 : 1000000015047466219876688855040.0f;\n    tx = _6433;\n    float _6434 = ty;\n    float _6437 = (_6434 > 0.0f) ? _6434 : 1000000015047466219876688855040.0f;\n    ty = _6437;\n    float _6447 = min(_6433, min(_6437, (_6405 > 0.0f) ? _6405 : 1000000015047466219876688855040.0f));\n    if (_6447 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6463 = (fa_world_pos + (d * _6447)) - posw.xyz;\n    float3 _6468;\n    if (dot(_6463, _6463) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6468 = normalize(_6463);\n    }\n    else\n    {\n        _6468 = d;\n    }\n    return _6468;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6144;\n    if (lv == 0)\n    {\n        _6144 = 0.0f;\n    }\n    else\n    {\n        _6144 = res + 2.0f;\n    }\n    float _6154;\n    if (lv == 0)\n    {\n        _6154 = 0.0f;\n    }\n    else\n    {\n        _6154 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6144, _6154)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6200;\n    if (res > 64.5f)\n    {\n        _6200 = 5.0f;\n    }\n    else\n    {\n        _6200 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6215 = clamp(rough, 0.0f, 1.0f) * (_6200 - 1.0f);\n    int _6222 = int(min(floor(_6215), _6200 - 2.0f));\n    float _6227 = _6215 - float(_6222);\n    float3 param = d;\n    float2 _6231 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6222;\n    float2 param_4 = _6231;\n    float3 _6241 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6227 < 0.00200000009499490261077880859375f)\n    {\n        return _6241;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6222 + 1;\n    float2 param_8 = _6231;\n    return lerp(_6241, fa_probe_level(param_5, param_6, param_7, param_8), _6227.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6494 = (1.0f - _812_fa_rpa_tile.w) - _812_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6498 = _6494 > 0.0005000000237487256526947021484375f;\n    bool _6504;\n    if (_6498)\n    {\n        _6504 = _812_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6504 = _6498;\n    }\n    if (_6504)\n    {\n        float _6510 = rough * rough;\n        float _6539 = 0.60000002384185791015625f * _6510;\n        outc = lerp(lerp(_812_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_812_fa_env_horizon.xyz, _812_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6510)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6539, 0.0500000007450580596923828125f + _6539, d.y).xxx), ((_812_fa_env_sky.xyz + _812_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6510 * 0.60000002384185791015625f).xxx) * _6494;\n    }\n    float4 _6603;\n    float4 _6624;\n    float4 _6638;\n    float4 _6652;\n    float4 _6666;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _812_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6494;\n        bool _6593;\n        if (_6498)\n        {\n            _6593 = _812_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6593 = _6498;\n        }\n        bool run = _6593;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6603 = _812_fa_rpa_tile;\n            }\n            else\n            {\n                _6603 = _812_fa_rpb_tile;\n            }\n            origin = _6603.xy;\n            res = _6603.z;\n            wgt = _6603.w;\n            run = _6603.w > 0.0f;\n            if (t == 1)\n            {\n                _6624 = _812_fa_rpa_pos;\n            }\n            else\n            {\n                _6624 = _812_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6638 = _812_fa_rpa_bx;\n            }\n            else\n            {\n                _6638 = _812_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6652 = _812_fa_rpa_by;\n            }\n            else\n            {\n                _6652 = _812_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6666 = _812_fa_rpa_bz;\n            }\n            else\n            {\n                _6666 = _812_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6624;\n                float4 param_2 = _6638;\n                float4 param_3 = _6652;\n                float4 param_4 = _6666;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7431 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7431, _7431) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7431), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7459;\n            if (L.aniso >= 0.0f)\n            {\n                _7459 = L.b;\n            }\n            else\n            {\n                _7459 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7459, v), _7459), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7490 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7490.x) + (L.f90.xxx * _7490.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7560 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7560.x) + _7560.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _13212 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_13212 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _13212);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_812_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_812_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8427 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8431 = fa_xm_origin(param_1);\n    float2 _8437 = (uv * _8427) - 0.5f.xx;\n    float2 _8440 = frac(_8437);\n    float2 _8443 = floor(_8437);\n    float2 param_2 = _8427;\n    float2 param_3 = _8431;\n    float2 param_4 = _8443;\n    float2 param_5 = _8427;\n    float2 param_6 = _8431;\n    float2 param_7 = _8443 + float2(1.0f, 0.0f);\n    float2 param_8 = _8427;\n    float2 param_9 = _8431;\n    float2 param_10 = _8443 + float2(0.0f, 1.0f);\n    float2 param_11 = _8427;\n    float2 param_12 = _8431;\n    float2 param_13 = _8443 + 1.0f.xx;\n    float3 _8485 = _8440.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8485), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8485), _8440.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8504 = max(_812_fa_tr_b.w - 1.0f, 0.0f);\n    float _8508 = clamp(lod, 0.0f, _8504);\n    int _8512 = int(floor(_8508));\n    int param = _8512;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8522 = float(_8512);\n    float _8523 = _8508 - _8522;\n    bool _8525 = _8523 > 0.001000000047497451305389404296875f;\n    bool _8532;\n    if (_8525)\n    {\n        _8532 = _8522 < _8504;\n    }\n    else\n    {\n        _8532 = _8525;\n    }\n    if (_8532)\n    {\n        int param_2 = _8512 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8523.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8558 = fa_env_brdf(param, param_1);\n    float3 _8582 = ((1.0f.xxx - clamp((f0 * _8558.x) + (f90.xxx * _8558.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8582;\n    float _8588 = max(s.thickness, 0.0f);\n    bool _8593 = _8588 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8593)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8588);\n    }\n    bool _8618 = _812_fa_tr_a.w > 1.5f;\n    bool _8624;\n    if (_8618)\n    {\n        _8624 = _812_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8624 = _8618;\n    }\n    bool _8631;\n    if (!_8624)\n    {\n        _8631 = _812_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8631 = _8624;\n    }\n    if (_8631)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8646 = float4(fa_world_pos, 1.0f);\n    float _8651 = dot(_812_fa_ct_vpw, _8646);\n    float2 uv0 = 0.5f.xx;\n    if (_8651 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8669 = float2(dot(_812_fa_ct_vpx, _8646), dot(_812_fa_ct_vpy, _8646)) / _8651.xx;\n        float _8677;\n        if (_812_fa_ct_a.y > 0.5f)\n        {\n            _8677 = (_8669.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8677 = 0.5f - (_8669.y * 0.5f);\n        }\n        uv0 = float2((_8669.x * 0.5f) + 0.5f, _8677);\n    }\n    if (_812_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8698 = fa_xm_size(param_2);\n        float2 _8706 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8698);\n        if (fa_screen_tex.Load(int3(int2(_8706), 0)).w > 0.5f)\n        {\n            int _8726 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8748 = abs(dx) > _8726;\n                    bool _8756;\n                    if (!_8748)\n                    {\n                        _8756 = abs(dy) > _8726;\n                    }\n                    else\n                    {\n                        _8756 = _8748;\n                    }\n                    if (_8756)\n                    {\n                        continue;\n                    }\n                    float4 _8777 = fa_screen_tex.Load(int3(int2(clamp(_8706 + float2(float(dx), float(dy)), 0.0f.xx, _8698 - 1.0f.xx)), 0));\n                    if (_8777.w > 0.5f)\n                    {\n                        acc += _8777.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8582 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8593)\n    {\n        float4 _8825 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8588), 1.0f);\n        float _8830 = dot(_812_fa_ct_vpw, _8825);\n        uv = 0.5f.xx;\n        if (_8830 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8847 = float2(dot(_812_fa_ct_vpx, _8825), dot(_812_fa_ct_vpy, _8825)) / _8830.xx;\n            float _8855;\n            if (_812_fa_ct_a.y > 0.5f)\n            {\n                _8855 = (_8847.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8855 = 0.5f - (_8847.y * 0.5f);\n            }\n            uv = float2((_8847.x * 0.5f) + 0.5f, _8855);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_812_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2674_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2674_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4957 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4960;\n            if (_4957 == 0)\n            {\n                _4960 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4968;\n                if (_4957 == 1)\n                {\n                    _4968 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4976;\n                    if (_4957 == 2)\n                    {\n                        _4976 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4984;\n                        if (_4957 == 3)\n                        {\n                            _4984 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4994 = (_4957 == 4).xxx;\n                            _4984 = float3(_4994.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4994.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4994.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4976 = _4984;\n                    }\n                    _4968 = _4976;\n                }\n                _4960 = _4968;\n            }\n            paint = lerp(_4960, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5016 = int(_2674_fa_shadow_cfg.x + 0.5f);\n    float _5026 = dot(world - _2674_fa_shadow_eye.xyz, _2674_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5029 = _5016 > 0;\n    bool _5038;\n    if (_5029)\n    {\n        int param = _5016 - 1;\n        _5038 = _5026 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5038 = _5029;\n    }\n    if (_5038)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5042 = _5016 > 1;\n        bool _5049;\n        if (_5042)\n        {\n            _5049 = _5026 > _2674_fa_shadow_split.x;\n        }\n        else\n        {\n            _5049 = _5042;\n        }\n        if (_5049)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5053 = _5016 > 2;\n        bool _5060;\n        if (_5053)\n        {\n            _5060 = _5026 > _2674_fa_shadow_split.y;\n        }\n        else\n        {\n            _5060 = _5053;\n        }\n        if (_5060)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5064 = _5016 > 3;\n        bool _5071;\n        if (_5064)\n        {\n            _5071 = _5026 > _2674_fa_shadow_split.z;\n        }\n        else\n        {\n            _5071 = _5064;\n        }\n        if (_5071)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_812_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _13264 = int(fa_pv_info.x + 0.5f);\n    float3 _13268;\n    if (_13264 == 0)\n    {\n        _13268 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _13275;\n        if (_13264 == 1)\n        {\n            _13275 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _13285 = (_13264 == 2).xxx;\n            _13275 = float3(_13285.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _13285.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _13285.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _13268 = _13275;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _13268 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10296 = int2(frag) & int2(3, 3);\n    int _10299 = _10296.x;\n    int _10302 = _10296.y;\n    int _10303 = _10302 & 1;\n    int _10316 = _10302 >> 1;\n    return (float((4 * ((2 * ((_10299 & 1) ^ _10303)) + _10303)) + ((2 * ((_10299 >> 1) ^ _10316)) + _10316)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10339 = _812_fa_retro.z > 0.5f;\n    if (_10339)\n    {\n        float3 param = c;\n        float3 _10344 = fa_linear_to_srgb(param);\n        c = _10344;\n    }\n    float _10349 = exp2(_812_fa_retro.x) - 1.0f;\n    float _10354;\n    if (_812_fa_retro.y > 0.5f)\n    {\n        float _10364;\n        if (gl_FragCoord.x >= _812_fa_stereo_px.x)\n        {\n            _10364 = _812_fa_stereo_px.x;\n        }\n        else\n        {\n            _10364 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10364, 0.0f);\n        _10354 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10354 = 0.5f;\n    }\n    c = floor((c * _10349) + _10354.xxx) / _10349.xxx;\n    if (_10339)\n    {\n        float3 param_2 = c;\n        float3 _10394 = fa_srgb_to_linear(param_2);\n        c = _10394;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _14483 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14483 = -_14483;\n    }\n    float2 param = fa_uv;\n    float2 _13517 = fa_retro_uv(param);\n    bool _13524 = _812_fa_stereo_px.x > 0.0f;\n    bool _13532;\n    if (_13524)\n    {\n        _13532 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n    }\n    else\n    {\n        _13532 = _13524;\n    }\n    float4 _13533;\n    if (_13532)\n    {\n        _13533 = _812_fa_camera_pos_r;\n    }\n    else\n    {\n        _13533 = _812_fa_camera_pos;\n    }\n    float3 _13545 = normalize(_13533.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _14496 = { fa_world_pos, _14483, fa_world_tangent, _13517, fa_vertex_color, _13545, gl_FrontFacing };\n    SurfaceInput param_2 = _14496;\n    Surface _13553 = fa_standard_surface(param_2);\n    float3 _14514 = _13553.albedo;\n    float _14515 = _13553.alpha;\n    float3 _14516 = _13553.normal;\n    float _14517 = _13553.metallic;\n    float _14518 = _13553.roughness;\n    float _14519 = _13553.occlusion;\n    float3 _14520 = _13553.emission;\n    float _14521 = _13553.clearcoat;\n    float _14522 = _13553.clearcoat_roughness;\n    float3 _14523 = _13553.sheen_color;\n    float _14524 = _13553.sheen_roughness;\n    float _14525 = _13553.anisotropy;\n    float _14526 = _13553.anisotropy_rotation;\n    float _14527 = _13553.specular;\n    float _14528 = _13553.ior;\n    float3 _14529 = _13553.specular_color;\n    float _14530 = _13553.transmission;\n    float _14531 = _13553.thickness;\n    float3 _14532 = _13553.attenuation_color;\n    float _14533 = _13553.attenuation_distance;\n    float _14534 = _13553.hair;\n    float _14535 = _13553.hair_shift;\n    float _14536 = _13553.hair_secondary_shift;\n    float3 _14537 = _13553.hair_secondary_color;\n    float _14538 = _13553.hair_wrap;\n    float2 _14539 = _13553.hair_flow;\n    SurfaceInput _14504 = { fa_world_pos, _14483, fa_world_tangent, _13517, fa_vertex_color, _13545, gl_FrontFacing };\n    SurfaceInput param_3 = _14504;\n    Surface param_4 = _13553;\n    surface(param_3, param_4);\n    _14514 = param_4.albedo;\n    _14515 = param_4.alpha;\n    _14516 = param_4.normal;\n    _14517 = param_4.metallic;\n    _14518 = param_4.roughness;\n    _14519 = param_4.occlusion;\n    _14520 = param_4.emission;\n    _14521 = param_4.clearcoat;\n    _14522 = param_4.clearcoat_roughness;\n    _14523 = param_4.sheen_color;\n    _14524 = param_4.sheen_roughness;\n    _14525 = param_4.anisotropy;\n    _14526 = param_4.anisotropy_rotation;\n    _14527 = param_4.specular;\n    _14528 = param_4.ior;\n    _14529 = param_4.specular_color;\n    _14530 = param_4.transmission;\n    _14531 = param_4.thickness;\n    _14532 = param_4.attenuation_color;\n    _14533 = param_4.attenuation_distance;\n    _14534 = param_4.hair;\n    _14535 = param_4.hair_shift;\n    _14536 = param_4.hair_secondary_shift;\n    _14537 = param_4.hair_secondary_color;\n    _14538 = param_4.hair_wrap;\n    _14539 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _14483;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14514 = param_7;\n    _14516 = param_8;\n    if (_812_fa_emissive.w < 0.5f)\n    {\n        Surface _14645 = { _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539 };\n        Surface param_9 = _14645;\n        float3 param_10 = _14483;\n        fa_apply_weather(param_9, param_10);\n        _14514 = param_9.albedo;\n        _14515 = param_9.alpha;\n        _14516 = param_9.normal;\n        _14517 = param_9.metallic;\n        _14518 = param_9.roughness;\n        _14519 = param_9.occlusion;\n        _14520 = param_9.emission;\n        _14521 = param_9.clearcoat;\n        _14522 = param_9.clearcoat_roughness;\n        _14523 = param_9.sheen_color;\n        _14524 = param_9.sheen_roughness;\n        _14525 = param_9.anisotropy;\n        _14526 = param_9.anisotropy_rotation;\n        _14527 = param_9.specular;\n        _14528 = param_9.ior;\n        _14529 = param_9.specular_color;\n        _14530 = param_9.transmission;\n        _14531 = param_9.thickness;\n        _14532 = param_9.attenuation_color;\n        _14533 = param_9.attenuation_distance;\n        _14534 = param_9.hair;\n        _14535 = param_9.hair_shift;\n        _14536 = param_9.hair_secondary_shift;\n        _14537 = param_9.hair_secondary_color;\n        _14538 = param_9.hair_wrap;\n        _14539 = param_9.hair_flow;\n    }\n    float param_11 = _14515;\n    float _13592 = fa_alpha_clip(param_11);\n    _14515 = _13592;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_812_fa_emissive.w > 0.5f)\n    {\n        result = _14514;\n    }\n    else\n    {\n        float3 _13611 = normalize(_14516);\n        bool _13617 = _812_fa_pv.y > 0.5f;\n        bool _13623;\n        if (_13617)\n        {\n            _13623 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13623 = _13617;\n        }\n        if (_13623)\n        {\n            float3 param_12 = _13611;\n            float3 param_13 = _13545;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _13634 = clamp(_14517, 0.0f, 1.0f);\n        float _13638 = clamp(_14518, 0.0500000007450580596923828125f, 1.0f);\n        float _13642 = _13638 * _13638;\n        float _13646 = _13642 * _13642;\n        float _13651 = max(dot(_13611, _13545), 9.9999997473787516355514526367188e-05f);\n        float _13657 = 1.0f - _13634;\n        float _13658 = clamp(_14530, 0.0f, 1.0f) * _13657;\n        float3 _13667 = (_14514 * _13657) * (1.0f - _13658);\n        float3 _13674 = lerp(0.039999999105930328369140625f.xxx, _14514, _13634.xxx);\n        float3 f0 = _13674;\n        SurfaceInput _14512 = { fa_world_pos, _14483, fa_world_tangent, _13517, fa_vertex_color, _13545, gl_FrontFacing };\n        SurfaceInput param_14 = _14512;\n        Surface _14698 = { _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539 };\n        Surface param_15 = _14698;\n        float3 param_16 = _13611;\n        float3 param_17 = _13545;\n        float param_18 = _13634;\n        float param_19 = _13638;\n        float3 param_20 = _13674;\n        FaLayers _13690 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        float3 param_21 = _13611;\n        float3 lit = (fa_indirect_diffuse(param_21) * _13667) * _14519;\n        if (_13690.on)\n        {\n            lit *= _13690.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_812_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _13788;\n        float _13859;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_22 = ln;\n            int _13731 = fa_cl_light(param_22);\n            int param_23 = _13731;\n            if (fa_baked_keep(param_23) <= 0.0f)\n            {\n                continue;\n            }\n            bool _13745 = (_812_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _13752;\n            if (_13745)\n            {\n                int param_24 = _13731;\n                _13752 = !fa_light_looped(param_24);\n            }\n            else\n            {\n                _13752 = _13745;\n            }\n            if (_13752)\n            {\n                continue;\n            }\n            float3 sgn = _14483;\n            bool _13761 = _812_fa_leaf_a.x > 0.0f;\n            bool _13768;\n            if (_13761)\n            {\n                int param_25 = _13731;\n                _13768 = fa_light_type(param_25) < 2.5f;\n            }\n            else\n            {\n                _13768 = _13761;\n            }\n            if (_13768)\n            {\n                int param_26 = _13731;\n                float3 param_27 = fa_world_pos;\n                float3 param_28 = _14483;\n                sgn = fa_leaf_shadow_normal(param_26, param_27, param_28);\n            }\n            bool _13787;\n            if (_13690.on)\n            {\n                _13787 = _13690.coat > 0.0f;\n            }\n            else\n            {\n                _13787 = _13690.on;\n            }\n            if (_13787)\n            {\n                _13788 = _13690.nc;\n            }\n            else\n            {\n                _13788 = _13611;\n            }\n            bool _13808;\n            if (!_13761)\n            {\n                _13808 = _13690.on && _13690.hair_on;\n            }\n            else\n            {\n                _13808 = _13761;\n            }\n            int param_29 = _13731;\n            float3 param_30 = fa_world_pos;\n            float3 param_31 = sgn;\n            float3 param_32 = _13611;\n            float3 param_33 = _13788;\n            bool param_34 = _13808;\n            LightSample _13823 = fa_light_shadowed(param_29, param_30, param_31, param_32, param_33, param_34);\n            float _13830 = dot(_13611, _13823.direction);\n            float _13831 = max(_13830, 0.0f);\n            float _13837 = _13823.attenuation * _13823.shadow;\n            float3 _13842 = normalize(_13823.direction + _13545);\n            float _13847 = max(dot(_13611, _13842), 0.0f);\n            float _13852 = max(dot(_13545, _13842), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13690.on)\n                {\n                    _13859 = _13690.f90;\n                }\n                else\n                {\n                    _13859 = 1.0f;\n                }\n                int param_35 = _13731;\n                float3 param_36 = fa_world_pos;\n                float3 param_37 = _13611;\n                float3 param_38 = _13545;\n                float3 param_39 = _13667;\n                float3 param_40 = f0;\n                float param_41 = _13859;\n                float param_42 = _13638;\n                float param_43 = _13651;\n                float param_44 = _13837;\n                float3 area = fa_area_shade(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44);\n                if (_13690.on)\n                {\n                    FaLayers param_45 = _13690;\n                    float3 param_46 = area;\n                    int param_47 = _13731;\n                    float3 param_48 = _13611;\n                    float3 param_49 = _13545;\n                    float3 param_50 = _13823.direction;\n                    float param_51 = _13651;\n                    float param_52 = _13837;\n                    area = fa_area_layers(param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13690.on)\n                {\n                    FaLayers param_53 = _13690;\n                    float3 param_54 = _13667;\n                    float3 param_55 = f0;\n                    float3 param_56 = _13611;\n                    float3 param_57 = _13545;\n                    float3 param_58 = _13823.direction;\n                    float3 param_59 = _13842;\n                    float param_60 = _13831;\n                    float param_61 = _13651;\n                    float param_62 = _13847;\n                    float param_63 = _13852;\n                    float param_64 = _13642;\n                    float param_65 = _13646;\n                    int param_66 = _13731;\n                    lit += (fa_layers_light(param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65) * ((fa_light_rgb(param_66) * fa_light_tint) * _13837));\n                }\n                else\n                {\n                    float _13963 = ((_13847 * _13847) * (_13646 - 1.0f)) + 1.0f;\n                    int param_67 = _13731;\n                    lit += (((_13667 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13852, 5.0f))) * (((_13646 / ((3.1415927410125732421875f * _13963) * _13963)) * (0.5f / max(lerp((2.0f * _13831) * _13651, _13831 + _13651, _13642), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13831))) * (fa_light_rgb(param_67) * fa_light_tint)) * (_13831 * _13837));\n                }\n            }\n            if (_13761 && (!fa_light_is_area))\n            {\n                float _14031 = clamp(-_13830, 0.0f, 1.0f);\n                if (_14031 > 0.0f)\n                {\n                    int param_68 = _13731;\n                    lit += (((_13667 * _812_fa_leaf_b.xyz) * (fa_light_rgb(param_68) * fa_light_tint)) * (((_13837 * _14031) * pow(clamp(dot(_13545, -_13823.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _812_fa_leaf_a.y)) * _812_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_812_fa_gi_px.z > 0.5f)\n        {\n            float3 param_69 = fa_world_pos;\n            float3 param_70 = _13667;\n            float3 param_71 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _14083 = fa_rt_many(param_69, param_70, param_71);\n            lit += _14083;\n        }\n        FaLayers param_72 = _13690;\n        float3 param_73 = _13611;\n        float3 param_74 = _13545;\n        float3 param_75 = f0;\n        float param_76 = _13638;\n        float param_77 = _14519;\n        float3 param_78 = _13611;\n        float param_79 = _13638;\n        lit += (fa_layers_ibl(param_72, param_73, param_74, param_75, param_76, param_77) * fa_pv_reflect(param_78, param_79));\n        if (_13658 > 0.0f)\n        {\n            float _14114;\n            if (_13690.on)\n            {\n                _14114 = _13690.f90;\n            }\n            else\n            {\n                _14114 = 1.0f;\n            }\n            float _14122;\n            if (_13690.on)\n            {\n                _14122 = _13690.base_scale;\n            }\n            else\n            {\n                _14122 = 1.0f;\n            }\n            Surface _14725 = { _14514, _14515, _14516, _14517, _14518, _14519, _14520, _14521, _14522, _14523, _14524, _14525, _14526, _14527, _14528, _14529, _14530, _14531, _14532, _14533, _14534, _14535, _14536, _14537, _14538, _14539 };\n            Surface param_80 = _14725;\n            float3 param_81 = _13611;\n            float3 param_82 = _13545;\n            float param_83 = _13638;\n            float3 param_84 = f0;\n            float param_85 = _14114;\n            float param_86 = _14122;\n            float param_87 = _13658;\n            float param_88 = fa_tr_blend;\n            float3 _14146 = fa_transmitted(param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88);\n            fa_tr_blend = param_88;\n            lit += _14146;\n        }\n        result = lit;\n    }\n    float3 _14153 = result;\n    float3 _14154 = _14153 + _14520;\n    result = _14154;\n    float3 param_89 = _14154;\n    float3 param_90 = fa_world_pos;\n    float3 _14160 = fa_shadow_debug(param_89, param_90);\n    result = _14160;\n    float3 param_91 = _14160;\n    result = fa_pv_debug(param_91);\n    bool _14166 = _812_fa_fog.w > 0.0f;\n    bool _14173;\n    if (!_14166)\n    {\n        _14173 = _812_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _14173 = _14166;\n    }\n    if (_14173)\n    {\n        bool _14189;\n        if (_13524)\n        {\n            _14189 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n        }\n        else\n        {\n            _14189 = _13524;\n        }\n        float4 _14190;\n        if (_14189)\n        {\n            _14190 = _812_fa_camera_pos_r;\n        }\n        else\n        {\n            _14190 = _812_fa_camera_pos;\n        }\n        float3 _14200 = fa_world_pos - _14190.xyz;\n        float _14206 = dot(_14200, _812_fa_fog_c.xyz);\n        bool _14210 = _812_fa_fog_c.w > 0.5f;\n        float _14211;\n        if (_14210)\n        {\n            _14211 = _14206;\n        }\n        else\n        {\n            _14211 = length(_14200);\n        }\n        float _14223 = _14211 - _812_fa_fog_b.x;\n        if (_14223 > 0.0f)\n        {\n            float _14232 = _812_fa_fog.w * _14223;\n            float tau = _14232 * _14232;\n            if (_812_fa_fog_b.y > 0.0f)\n            {\n                float _14248;\n                if (_14210)\n                {\n                    _14248 = fa_world_pos.y - (_812_fa_fog_c.y * _14206);\n                }\n                else\n                {\n                    bool _14268;\n                    if (_13524)\n                    {\n                        _14268 = gl_FragCoord.x >= _812_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _14268 = _13524;\n                    }\n                    float4 _14269;\n                    if (_14268)\n                    {\n                        _14269 = _812_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _14269 = _812_fa_camera_pos;\n                    }\n                    _14248 = _14269.y;\n                }\n                float _14288 = lerp(_14248, fa_world_pos.y, clamp(_812_fa_fog_b.x / _14211, 0.0f, 1.0f));\n                float _14292 = fa_world_pos.y - _14288;\n                float _14297 = _14288 - _812_fa_fog_b.z;\n                float _14302 = fa_world_pos.y - _812_fa_fog_b.z;\n                bool _14305 = _14297 <= 0.0f;\n                bool _14306 = !_14305;\n                bool _14312;\n                if (_14306)\n                {\n                    _14312 = _812_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14312 = _14305;\n                }\n                float _14313;\n                if (_14312)\n                {\n                    _14313 = _812_fa_fog_b.y;\n                }\n                else\n                {\n                    _14313 = _812_fa_fog_b.y * exp(-min(_812_fa_fog_b.w * _14297, 80.0f));\n                }\n                bool _14340;\n                if (_14306)\n                {\n                    _14340 = _812_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14340 = _14305;\n                }\n                float _14341;\n                if (_14340)\n                {\n                    _14341 = _812_fa_fog_b.y * _14297;\n                }\n                else\n                {\n                    _14341 = (_812_fa_fog_b.y * (1.0f - exp(-min(_812_fa_fog_b.w * _14297, 80.0f)))) / _812_fa_fog_b.w;\n                }\n                bool _14366 = _14302 <= 0.0f;\n                bool _14373;\n                if (!_14366)\n                {\n                    _14373 = _812_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14373 = _14366;\n                }\n                float _14374;\n                if (_14373)\n                {\n                    _14374 = _812_fa_fog_b.y * _14302;\n                }\n                else\n                {\n                    _14374 = (_812_fa_fog_b.y * (1.0f - exp(-min(_812_fa_fog_b.w * _14302, 80.0f)))) / _812_fa_fog_b.w;\n                }\n                float _14401;\n                if (abs(_14292) < 0.001000000047497451305389404296875f)\n                {\n                    _14401 = _14313;\n                }\n                else\n                {\n                    _14401 = (_14374 - _14341) / _14292;\n                }\n                tau += (_14223 * max(_14401, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_812_fa_retro.w > 0.5f)\n            {\n                f = clamp((_14211 - _812_fa_retro_b.x) / max(_812_fa_retro_b.y - _812_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _812_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _14454 = 1.0f - fa_tr_blend;\n        result /= _14454.xxx;\n        _14515 *= _14454;\n    }\n    if (_812_fa_retro.x > 0.0f)\n    {\n        float3 param_92 = result;\n        float3 _14471 = fa_retro_depth(param_92);\n        result = _14471;\n    }\n    fa_frag_color = float4(result, _14515);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_812",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2674",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10218",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _788 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _788;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _795 = _602.world_pos;\n    fa_world_pos = _795;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_795, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _808 = clip;\n        inside = _808.w + (_649 * _808.x);\n        _808.x = (0.5f * _808.x) + ((0.5f * _649) * _808.w);\n        clip = _808;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_812",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2674",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10218",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_812",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2674",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10218",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1057 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1057;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1064 = _861.world_pos;\n    fa_world_pos = _1064;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1064, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1089 = clip;\n        inside = _1089.w + (_908 * _1089.x);\n        _1089.x = (0.5f * _1089.x) + ((0.5f * _908) * _1089.w);\n        clip = _1089;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_812",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2674",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10218",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _159_fa_camera_pos : packoffset(c0);\n    float4 _159_fa_ambient : packoffset(c1);\n    float4 _159_fa_base_color : packoffset(c2);\n    float4 _159_fa_emissive : packoffset(c3);\n    float4 _159_fa_model_emissive : packoffset(c4);\n    float4 _159_fa_pbr : packoffset(c5);\n    float4 _159_fa_maps : packoffset(c6);\n    float4 _159_fa_fog : packoffset(c7);\n    float4 _159_fa_fog_b : packoffset(c8);\n    float4 _159_fa_fog_c : packoffset(c9);\n    float4 _159_fa_counts : packoffset(c10);\n    float4 _159_fa_env_sky : packoffset(c11);\n    float4 _159_fa_env_horizon : packoffset(c12);\n    float4 _159_fa_time : packoffset(c13);\n    float4 _159_fa_cl_vpx : packoffset(c14);\n    float4 _159_fa_cl_vpy : packoffset(c15);\n    float4 _159_fa_cl_vpw : packoffset(c16);\n    float4 _159_fa_cl_fwd : packoffset(c17);\n    float4 _159_fa_cl_grid : packoffset(c18);\n    float4 _159_fa_cl_info : packoffset(c19);\n    float4 _159_fa_layers_a : packoffset(c20);\n    float4 _159_fa_layers_b : packoffset(c21);\n    float4 _159_fa_layers_c : packoffset(c22);\n    float4 _159_fa_layers_d : packoffset(c23);\n    float4 _159_fa_ct_a : packoffset(c24);\n    float4 _159_fa_ct_b : packoffset(c25);\n    float4 _159_fa_ct_vpx : packoffset(c26);\n    float4 _159_fa_ct_vpy : packoffset(c27);\n    float4 _159_fa_ct_vpw : packoffset(c28);\n    float4 _159_fa_ct_fwd : packoffset(c29);\n    float4 _159_fa_tr_a : packoffset(c30);\n    float4 _159_fa_tr_b : packoffset(c31);\n    float4 _159_fa_probe_sh[9] : packoffset(c32);\n    float4 _159_fa_atlas : packoffset(c41);\n    float4 _159_fa_rpa_tile : packoffset(c42);\n    float4 _159_fa_rpa_pos : packoffset(c43);\n    float4 _159_fa_rpa_bx : packoffset(c44);\n    float4 _159_fa_rpa_by : packoffset(c45);\n    float4 _159_fa_rpa_bz : packoffset(c46);\n    float4 _159_fa_rpb_tile : packoffset(c47);\n    float4 _159_fa_rpb_pos : packoffset(c48);\n    float4 _159_fa_rpb_bx : packoffset(c49);\n    float4 _159_fa_rpb_by : packoffset(c50);\n    float4 _159_fa_rpb_bz : packoffset(c51);\n    float4 _159_fa_gi : packoffset(c52);\n    float4 _159_fa_gi_px : packoffset(c53);\n    float4 _159_fa_pv : packoffset(c54);\n    float4 _159_fa_retro : packoffset(c55);\n    float4 _159_fa_retro_b : packoffset(c56);\n    float4 _159_fa_layers_e : packoffset(c57);\n    float4 _159_fa_layers_f : packoffset(c58);\n    float4 _159_fa_leaf_a : packoffset(c59);\n    float4 _159_fa_leaf_b : packoffset(c60);\n    float4 _159_fa_weather : packoffset(c61);\n    float4 _159_fa_weather2 : packoffset(c62);\n    float4 _159_fa_weather3 : packoffset(c63);\n    float4 _159_fa_weather4 : packoffset(c64);\n    float4 _159_fa_camera_pos_r : packoffset(c65);\n    float4 _159_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _232_alphaCutoff : packoffset(c0);\n    float _232_fa_pad0 : packoffset(c0.y);\n    float _232_fa_pad1 : packoffset(c0.z);\n    float _232_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _308;\n    if (_159_fa_retro_b.z > 0.5f)\n    {\n        _308 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _308 = uv;\n    }\n    return _308;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _291 = fa_linear_to_srgb(param);\n        c = _291;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _300 = fa_srgb_to_linear(param_1);\n            c = _300;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _80;\n    if (i.front_facing)\n    {\n        _80 = i.world_normal;\n    }\n    else\n    {\n        _80 = -i.world_normal;\n    }\n    float3 _105 = normalize(i.world_tangent.xyz - (_80 * dot(_80, i.world_tangent.xyz)));\n    float3 _133 = normalize(((_105 * m.x) + ((cross(_80, _105) * i.world_tangent.w) * m.y)) + (_80 * m.z));\n    float3 _136;\n    if (i.front_facing)\n    {\n        _136 = _133;\n    }\n    else\n    {\n        _136 = -_133;\n    }\n    return _136;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param = _159_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _352 = fa_tex_fix(param_2, param_3);\n    float4 _1067 = base_t;\n    _1067.x = _352.x;\n    _1067.y = _352.y;\n    _1067.z = _352.z;\n    base_t = _1067;\n    float4 _368 = (_1067 * _159_fa_base_color) * i.vertex_color;\n    float3 _1010 = i.world_normal;\n    float2 _1033 = 0.0f.xx;\n    if (_159_fa_maps.z > 0.5f)\n    {\n        float param_4 = _159_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _406 = fa_tex_fix(param_6, param_7);\n        float3 m = (_406 * 2.0f) - 1.0f.xxx;\n        bool _413 = _159_fa_layers_f.w > 0.5f;\n        bool _420;\n        if (_413)\n        {\n            _420 = _159_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _420 = _413;\n        }\n        if (_420)\n        {\n            _1033 = m.xy;\n        }\n        else\n        {\n            float3 _429 = m;\n            float2 _431 = _429.xy * _159_fa_maps.x;\n            float3 _1075 = _429;\n            _1075.x = _431.x;\n            _1075.y = _431.y;\n            m = _1075;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1075;\n            _1010 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param_10 = _159_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _462 = fa_tex_fix(param_12, param_13);\n    float4 _1078 = mrt;\n    _1078.x = _462.x;\n    _1078.y = _462.y;\n    _1078.z = _462.z;\n    mrt = _1078;\n    float4 _494 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param_14 = _159_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _494.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _506 = fa_tex_fix(param_16, param_17);\n    float param_18 = _159_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _538 = fa_tex_fix(param_20, param_21);\n    float _1015 = _159_fa_layers_a.x;\n    float _1016 = _159_fa_layers_a.y;\n    float _1019 = _159_fa_layers_a.z;\n    float _1018 = _159_fa_layers_b.w;\n    float _1021 = _159_fa_layers_c.x;\n    if (_159_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_159_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1015 *= _506.y;\n            _1016 *= _506.z;\n            _1018 *= _494.w;\n        }\n        if (_159_fa_layers_c.z > 1.5f)\n        {\n            _1019 *= mrt.x;\n            _1021 *= mrt.w;\n        }\n    }\n    Surface _1060 = { _368.xyz, _368.w, _1010, clamp(_159_fa_pbr.x * _462.z, 0.0f, 1.0f), clamp(_159_fa_pbr.y * _462.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_159_fa_maps.y * (_506.x - 1.0f)), _159_fa_emissive.xyz + (_159_fa_model_emissive.xyz * _538), _1015, _1016, _159_fa_layers_b.xyz, _1018, _1019, _159_fa_layers_a.w, _1021, _159_fa_layers_c.y, _159_fa_layers_d.xyz, _159_fa_tr_a.x, _159_fa_tr_a.y, _159_fa_tr_b.xyz, _159_fa_tr_a.z, _159_fa_layers_e.x, _159_fa_layers_e.y, _159_fa_layers_e.z, _159_fa_layers_f.xyz, _159_fa_layers_e.w, _1033 };\n    return _1060;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _232_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _165;\n    if (gl_FragCoord.x >= _159_fa_stereo_px.x)\n    {\n        _165 = _159_fa_stereo_px.x;\n    }\n    else\n    {\n        _165 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_165, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_159_fa_gi.w != 0.0f)\n    {\n        float _193 = fa_dither_noise();\n        bool _196;\n        if (_159_fa_gi.w > 0.0f)\n        {\n            _196 = _193 >= _159_fa_gi.w;\n        }\n        else\n        {\n            _196 = _193 < (-_159_fa_gi.w);\n        }\n        if (_196)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _881 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _881 = -_881;\n    }\n    float2 param = fa_uv;\n    float2 _708 = fa_retro_uv(param);\n    bool _715 = _159_fa_stereo_px.x > 0.0f;\n    bool _723;\n    if (_715)\n    {\n        _723 = gl_FragCoord.x >= _159_fa_stereo_px.x;\n    }\n    else\n    {\n        _723 = _715;\n    }\n    float4 _724;\n    if (_723)\n    {\n        _724 = _159_fa_camera_pos_r;\n    }\n    else\n    {\n        _724 = _159_fa_camera_pos;\n    }\n    float3 _737 = normalize(_724.xyz - fa_world_pos);\n    SurfaceInput _894 = { fa_world_pos, _881, fa_world_tangent, _708, fa_vertex_color, _737, gl_FrontFacing };\n    SurfaceInput param_1 = _894;\n    Surface _742 = fa_standard_surface(param_1);\n    float3 _905 = _742.normal;\n    SurfaceInput _902 = { fa_world_pos, _881, fa_world_tangent, _708, fa_vertex_color, _737, gl_FrontFacing };\n    SurfaceInput param_2 = _902;\n    Surface param_3 = _742;\n    surface(param_2, param_3);\n    _905 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _752 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _758 = normalize(_905);\n    float3 _773 = normalize(float3(dot(fa_pre_r0, _758), dot(fa_pre_r1, _758), dot(fa_pre_r2, _758)));\n    float _785 = _773.z;\n    float2 e = _773.xy / ((abs(_773.x) + abs(_773.y)) + abs(_785)).xx;\n    if (_785 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _828 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _835;\n    if (_828)\n    {\n        _835 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _835 = _828;\n    }\n    if (_835)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
          },
          {
            "slot": 5,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1111 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1111;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1118 = _843.world_pos;\n    float4 _853 = float4(_1118, 1.0f);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1118 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1610 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1610;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1617 = _1321.world_pos;\n    float4 _1331 = float4(_1617, 1.0f);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1617 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _330 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _330;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_313, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _232_fa_camera_pos : packoffset(c0);\n    float4 _232_fa_ambient : packoffset(c1);\n    float4 _232_fa_base_color : packoffset(c2);\n    float4 _232_fa_emissive : packoffset(c3);\n    float4 _232_fa_model_emissive : packoffset(c4);\n    float4 _232_fa_pbr : packoffset(c5);\n    float4 _232_fa_maps : packoffset(c6);\n    float4 _232_fa_fog : packoffset(c7);\n    float4 _232_fa_fog_b : packoffset(c8);\n    float4 _232_fa_fog_c : packoffset(c9);\n    float4 _232_fa_counts : packoffset(c10);\n    float4 _232_fa_env_sky : packoffset(c11);\n    float4 _232_fa_env_horizon : packoffset(c12);\n    float4 _232_fa_time : packoffset(c13);\n    float4 _232_fa_cl_vpx : packoffset(c14);\n    float4 _232_fa_cl_vpy : packoffset(c15);\n    float4 _232_fa_cl_vpw : packoffset(c16);\n    float4 _232_fa_cl_fwd : packoffset(c17);\n    float4 _232_fa_cl_grid : packoffset(c18);\n    float4 _232_fa_cl_info : packoffset(c19);\n    float4 _232_fa_layers_a : packoffset(c20);\n    float4 _232_fa_layers_b : packoffset(c21);\n    float4 _232_fa_layers_c : packoffset(c22);\n    float4 _232_fa_layers_d : packoffset(c23);\n    float4 _232_fa_ct_a : packoffset(c24);\n    float4 _232_fa_ct_b : packoffset(c25);\n    float4 _232_fa_ct_vpx : packoffset(c26);\n    float4 _232_fa_ct_vpy : packoffset(c27);\n    float4 _232_fa_ct_vpw : packoffset(c28);\n    float4 _232_fa_ct_fwd : packoffset(c29);\n    float4 _232_fa_tr_a : packoffset(c30);\n    float4 _232_fa_tr_b : packoffset(c31);\n    float4 _232_fa_probe_sh[9] : packoffset(c32);\n    float4 _232_fa_atlas : packoffset(c41);\n    float4 _232_fa_rpa_tile : packoffset(c42);\n    float4 _232_fa_rpa_pos : packoffset(c43);\n    float4 _232_fa_rpa_bx : packoffset(c44);\n    float4 _232_fa_rpa_by : packoffset(c45);\n    float4 _232_fa_rpa_bz : packoffset(c46);\n    float4 _232_fa_rpb_tile : packoffset(c47);\n    float4 _232_fa_rpb_pos : packoffset(c48);\n    float4 _232_fa_rpb_bx : packoffset(c49);\n    float4 _232_fa_rpb_by : packoffset(c50);\n    float4 _232_fa_rpb_bz : packoffset(c51);\n    float4 _232_fa_gi : packoffset(c52);\n    float4 _232_fa_gi_px : packoffset(c53);\n    float4 _232_fa_pv : packoffset(c54);\n    float4 _232_fa_retro : packoffset(c55);\n    float4 _232_fa_retro_b : packoffset(c56);\n    float4 _232_fa_layers_e : packoffset(c57);\n    float4 _232_fa_layers_f : packoffset(c58);\n    float4 _232_fa_leaf_a : packoffset(c59);\n    float4 _232_fa_leaf_b : packoffset(c60);\n    float4 _232_fa_weather : packoffset(c61);\n    float4 _232_fa_weather2 : packoffset(c62);\n    float4 _232_fa_weather3 : packoffset(c63);\n    float4 _232_fa_weather4 : packoffset(c64);\n    float4 _232_fa_camera_pos_r : packoffset(c65);\n    float4 _232_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _642_alphaCutoff : packoffset(c0);\n    float _642_fa_pad0 : packoffset(c0.y);\n    float _642_fa_pad1 : packoffset(c0.z);\n    float _642_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _197 = fa_linear_to_srgb(param);\n        c = _197;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _206 = fa_srgb_to_linear(param_1);\n            c = _206;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _64;\n    if (i.front_facing)\n    {\n        _64 = i.world_normal;\n    }\n    else\n    {\n        _64 = -i.world_normal;\n    }\n    float3 _89 = normalize(i.world_tangent.xyz - (_64 * dot(_64, i.world_tangent.xyz)));\n    float3 _117 = normalize(((_89 * m.x) + ((cross(_64, _89) * i.world_tangent.w) * m.y)) + (_64 * m.z));\n    float3 _120;\n    if (i.front_facing)\n    {\n        _120 = _117;\n    }\n    else\n    {\n        _120 = -_117;\n    }\n    return _120;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param = _232_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _248 = fa_tex_fix(param_2, param_3);\n    float4 _843 = base_t;\n    _843.x = _248.x;\n    _843.y = _248.y;\n    _843.z = _248.z;\n    base_t = _843;\n    float4 _264 = (_843 * _232_fa_base_color) * i.vertex_color;\n    float3 _792 = i.world_normal;\n    float2 _815 = 0.0f.xx;\n    if (_232_fa_maps.z > 0.5f)\n    {\n        float param_4 = _232_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _303 = fa_tex_fix(param_6, param_7);\n        float3 m = (_303 * 2.0f) - 1.0f.xxx;\n        bool _310 = _232_fa_layers_f.w > 0.5f;\n        bool _317;\n        if (_310)\n        {\n            _317 = _232_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _317 = _310;\n        }\n        if (_317)\n        {\n            _815 = m.xy;\n        }\n        else\n        {\n            float3 _326 = m;\n            float2 _328 = _326.xy * _232_fa_maps.x;\n            float3 _851 = _326;\n            _851.x = _328.x;\n            _851.y = _328.y;\n            m = _851;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _851;\n            _792 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param_10 = _232_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _359 = fa_tex_fix(param_12, param_13);\n    float4 _854 = mrt;\n    _854.x = _359.x;\n    _854.y = _359.y;\n    _854.z = _359.z;\n    mrt = _854;\n    float4 _391 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param_14 = _232_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _391.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _403 = fa_tex_fix(param_16, param_17);\n    float param_18 = _232_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _435 = fa_tex_fix(param_20, param_21);\n    float _797 = _232_fa_layers_a.x;\n    float _798 = _232_fa_layers_a.y;\n    float _801 = _232_fa_layers_a.z;\n    float _800 = _232_fa_layers_b.w;\n    float _803 = _232_fa_layers_c.x;\n    if (_232_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_232_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _797 *= _403.y;\n            _798 *= _403.z;\n            _800 *= _391.w;\n        }\n        if (_232_fa_layers_c.z > 1.5f)\n        {\n            _801 *= mrt.x;\n            _803 *= mrt.w;\n        }\n    }\n    Surface _842 = { _264.xyz, _264.w, _792, clamp(_232_fa_pbr.x * _359.z, 0.0f, 1.0f), clamp(_232_fa_pbr.y * _359.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_232_fa_maps.y * (_403.x - 1.0f)), _232_fa_emissive.xyz + (_232_fa_model_emissive.xyz * _435), _797, _798, _232_fa_layers_b.xyz, _800, _801, _232_fa_layers_a.w, _803, _232_fa_layers_c.y, _232_fa_layers_d.xyz, _232_fa_tr_a.x, _232_fa_tr_a.y, _232_fa_tr_b.xyz, _232_fa_tr_a.z, _232_fa_layers_e.x, _232_fa_layers_e.y, _232_fa_layers_e.z, _232_fa_layers_f.xyz, _232_fa_layers_e.w, _815 };\n    return _842;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _663 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _663 = -_663;\n    }\n    bool _602 = _232_fa_stereo_px.x > 0.0f;\n    bool _612;\n    if (_602)\n    {\n        _612 = gl_FragCoord.x >= _232_fa_stereo_px.x;\n    }\n    else\n    {\n        _612 = _602;\n    }\n    float4 _613;\n    if (_612)\n    {\n        _613 = _232_fa_camera_pos_r;\n    }\n    else\n    {\n        _613 = _232_fa_camera_pos;\n    }\n    float3 _626 = normalize(_613.xyz - fa_world_pos);\n    SurfaceInput _676 = { fa_world_pos, _663, fa_world_tangent, fa_uv, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param = _676;\n    SurfaceInput _684 = { fa_world_pos, _663, fa_world_tangent, fa_uv, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_1 = _684;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _642_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
          },
          {
            "slot": 5,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_625, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_192",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _628 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _628;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _611 = _566.world_pos;\n    fa_world_pos = _611;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mul(float4(_611, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _911 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _911;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _894 = _849.world_pos;\n    fa_world_pos = _894;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mul(float4(_894, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_207",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
    }
  }
}
