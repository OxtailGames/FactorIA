{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5638[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _586_fa_camera_pos : packoffset(c0);\n    float4 _586_fa_ambient : packoffset(c1);\n    float4 _586_fa_base_color : packoffset(c2);\n    float4 _586_fa_emissive : packoffset(c3);\n    float4 _586_fa_model_emissive : packoffset(c4);\n    float4 _586_fa_pbr : packoffset(c5);\n    float4 _586_fa_maps : packoffset(c6);\n    float4 _586_fa_fog : packoffset(c7);\n    float4 _586_fa_fog_b : packoffset(c8);\n    float4 _586_fa_fog_c : packoffset(c9);\n    float4 _586_fa_counts : packoffset(c10);\n    float4 _586_fa_env_sky : packoffset(c11);\n    float4 _586_fa_env_horizon : packoffset(c12);\n    float4 _586_fa_time : packoffset(c13);\n    float4 _586_fa_cl_vpx : packoffset(c14);\n    float4 _586_fa_cl_vpy : packoffset(c15);\n    float4 _586_fa_cl_vpw : packoffset(c16);\n    float4 _586_fa_cl_fwd : packoffset(c17);\n    float4 _586_fa_cl_grid : packoffset(c18);\n    float4 _586_fa_cl_info : packoffset(c19);\n    float4 _586_fa_layers_a : packoffset(c20);\n    float4 _586_fa_layers_b : packoffset(c21);\n    float4 _586_fa_layers_c : packoffset(c22);\n    float4 _586_fa_layers_d : packoffset(c23);\n    float4 _586_fa_ct_a : packoffset(c24);\n    float4 _586_fa_ct_b : packoffset(c25);\n    float4 _586_fa_ct_vpx : packoffset(c26);\n    float4 _586_fa_ct_vpy : packoffset(c27);\n    float4 _586_fa_ct_vpw : packoffset(c28);\n    float4 _586_fa_ct_fwd : packoffset(c29);\n    float4 _586_fa_tr_a : packoffset(c30);\n    float4 _586_fa_tr_b : packoffset(c31);\n    float4 _586_fa_probe_sh[9] : packoffset(c32);\n    float4 _586_fa_atlas : packoffset(c41);\n    float4 _586_fa_rpa_tile : packoffset(c42);\n    float4 _586_fa_rpa_pos : packoffset(c43);\n    float4 _586_fa_rpa_bx : packoffset(c44);\n    float4 _586_fa_rpa_by : packoffset(c45);\n    float4 _586_fa_rpa_bz : packoffset(c46);\n    float4 _586_fa_rpb_tile : packoffset(c47);\n    float4 _586_fa_rpb_pos : packoffset(c48);\n    float4 _586_fa_rpb_bx : packoffset(c49);\n    float4 _586_fa_rpb_by : packoffset(c50);\n    float4 _586_fa_rpb_bz : packoffset(c51);\n    float4 _586_fa_gi : packoffset(c52);\n    float4 _586_fa_gi_px : packoffset(c53);\n    float4 _586_fa_retro : packoffset(c54);\n    float4 _586_fa_retro_b : packoffset(c55);\n    float4 _586_fa_layers_e : packoffset(c56);\n    float4 _586_fa_layers_f : packoffset(c57);\n    float4 _586_fa_leaf_a : packoffset(c58);\n    float4 _586_fa_leaf_b : packoffset(c59);\n    float4 _586_fa_weather : packoffset(c60);\n    float4 _586_fa_weather2 : packoffset(c61);\n    float4 _586_fa_weather3 : packoffset(c62);\n    float4 _586_fa_weather4 : packoffset(c63);\n    float4 _586_fa_camera_pos_r : packoffset(c64);\n    float4 _586_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2275_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2275_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2275_fa_shadow_info[4] : packoffset(c20);\n    float4 _2275_fa_shadow_split : packoffset(c24);\n    float4 _2275_fa_shadow_cfg : packoffset(c25);\n    float4 _2275_fa_shadow_bias : packoffset(c26);\n    float4 _2275_fa_shadow_eye : packoffset(c27);\n    float4 _2275_fa_shadow_fwd : packoffset(c28);\n    float4 _2275_fa_shadow_lcfg : packoffset(c29);\n    float4 _2275_fa_vsm_win[12] : packoffset(c30);\n    float4 _2275_fa_vsm_ax : packoffset(c42);\n    float4 _2275_fa_vsm_ay : packoffset(c43);\n    float4 _2275_fa_vsm_az : packoffset(c44);\n    float4 _2275_fa_vsm_sel : packoffset(c45);\n    float4 _2275_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6875;\n    if (_586_fa_retro_b.z > 0.5f)\n    {\n        _6875 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6875 = uv;\n    }\n    return _6875;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1537 = _586_fa_cl_info.x < 0.0f;\n    bool _1544;\n    if (!_1537)\n    {\n        _1544 = _586_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1544 = _1537;\n    }\n    bool _1552;\n    if (!_1544)\n    {\n        _1552 = _586_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1552 = _1544;\n    }\n    bool _1559;\n    if (!_1552)\n    {\n        _1559 = _586_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1559 = _1552;\n    }\n    bool _1566;\n    if (!_1559)\n    {\n        _1566 = _586_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1566 = _1559;\n    }\n    if (_1566)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1576 = float4(world_pos, 1.0f);\n    float _1582 = dot(_586_fa_cl_vpw, _1576);\n    if (!(_1582 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1604 = float2(dot(_586_fa_cl_vpx, _1576), dot(_586_fa_cl_vpy, _1576)) / _1582.xx;\n    int _1608 = int(_586_fa_cl_grid.x);\n    int _1612 = int(_586_fa_cl_grid.y);\n    int param = (int(_586_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_586_fa_cl_fwd.xyz, world_pos) + _586_fa_cl_fwd.w, _586_fa_cl_grid.w) / _586_fa_cl_grid.w) * _586_fa_cl_grid.z)), 0, int(_586_fa_cl_info.y) - 1) * _1612) + clamp(int(floor(((_1604.y * 0.5f) + 0.5f) * _586_fa_cl_grid.y)), 0, _1612 - 1)) * _1608)) + clamp(int(floor(((_1604.x * 0.5f) + 0.5f) * _586_fa_cl_grid.x)), 0, _1608 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1688 = fa_cluster_texel(param);\n    return int2(int(_1688.x), int(_1688.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6619 = dot(_586_fa_ct_fwd.xyz, world_pos) + _586_fa_ct_fwd.w;\n    float _6622 = fwidth(_6619);\n    bool _6625 = _586_fa_ct_b.y > 0.5f;\n    bool _6632;\n    if (!_6625)\n    {\n        _6632 = _586_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6632 = _6625;\n    }\n    if (_6632)\n    {\n        fa_rt_slope = min(1.5f * _6622, 0.100000001490116119384765625f * _6619);\n    }\n    fa_cl_ndir = int(_586_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6647 = fa_cluster_lookup(param);\n    fa_cl_slot = _6647.x;\n    fa_cl_local = _6647.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6859 = fa_linear_to_srgb(param);\n        c = _6859;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6867 = fa_srgb_to_linear(param_1);\n            c = _6867;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _469;\n    if (i.front_facing)\n    {\n        _469 = i.world_normal;\n    }\n    else\n    {\n        _469 = -i.world_normal;\n    }\n    float3 _493 = normalize(i.world_tangent.xyz - (_469 * dot(_469, i.world_tangent.xyz)));\n    float3 _520 = normalize(((_493 * m.x) + ((cross(_469, _493) * i.world_tangent.w) * m.y)) + (_469 * m.z));\n    float3 _523;\n    if (i.front_facing)\n    {\n        _523 = _520;\n    }\n    else\n    {\n        _523 = -_520;\n    }\n    return _523;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _586_fa_env_horizon.w);\n    float param = _586_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7021 = fa_tex_fix(param_2, param_3);\n    float4 _10003 = base_t;\n    _10003.x = _7021.x;\n    _10003.y = _7021.y;\n    _10003.z = _7021.z;\n    base_t = _10003;\n    float4 _7035 = (_10003 * _586_fa_base_color) * i.vertex_color;\n    float3 _9747 = i.world_normal;\n    float2 _9770 = 0.0f.xx;\n    if (_586_fa_maps.z > 0.5f)\n    {\n        float param_4 = _586_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _586_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7070 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7070 * 2.0f) - 1.0f.xxx;\n        bool _7077 = _586_fa_layers_f.w > 0.5f;\n        bool _7084;\n        if (_7077)\n        {\n            _7084 = _586_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7084 = _7077;\n        }\n        if (_7084)\n        {\n            _9770 = m.xy;\n        }\n        else\n        {\n            float3 _7093 = m;\n            float2 _7095 = _7093.xy * _586_fa_maps.x;\n            float3 _10011 = _7093;\n            _10011.x = _7095.x;\n            _10011.y = _7095.y;\n            m = _10011;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10011;\n            _9747 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _586_fa_env_horizon.w);\n    float param_10 = _586_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7125 = fa_tex_fix(param_12, param_13);\n    float4 _10014 = mrt;\n    _10014.x = _7125.x;\n    _10014.y = _7125.y;\n    _10014.z = _7125.z;\n    mrt = _10014;\n    float4 _7155 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _586_fa_env_horizon.w);\n    float param_14 = _586_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7155.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7166 = fa_tex_fix(param_16, param_17);\n    float param_18 = _586_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _586_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7198 = fa_tex_fix(param_20, param_21);\n    float _9752 = _586_fa_layers_a.x;\n    float _9753 = _586_fa_layers_a.y;\n    float _9756 = _586_fa_layers_a.z;\n    float _9755 = _586_fa_layers_b.w;\n    float _9758 = _586_fa_layers_c.x;\n    if (_586_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_586_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9752 *= _7166.y;\n            _9753 *= _7166.z;\n            _9755 *= _7155.w;\n        }\n        if (_586_fa_layers_c.z > 1.5f)\n        {\n            _9756 *= mrt.x;\n            _9758 *= mrt.w;\n        }\n    }\n    Surface _9797 = { _7035.xyz, _7035.w, _9747, clamp(_586_fa_pbr.x * _7125.z, 0.0f, 1.0f), clamp(_586_fa_pbr.y * _7125.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_586_fa_maps.y * (_7166.x - 1.0f)), _586_fa_emissive.xyz + (_586_fa_model_emissive.xyz * _7198), _9752, _9753, _586_fa_layers_b.xyz, _9755, _9756, _586_fa_layers_a.w, _9758, _586_fa_layers_c.y, _586_fa_layers_d.xyz, _586_fa_tr_a.x, _586_fa_tr_a.y, _586_fa_tr_b.xyz, _586_fa_tr_a.z, _586_fa_layers_e.x, _586_fa_layers_e.y, _586_fa_layers_e.z, _586_fa_layers_f.xyz, _586_fa_layers_e.w, _9770 };\n    return _9797;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1768 = rect.zw - rect.xy;\n    float2 _1772 = _1768 * atlas;\n    float2 _1776 = ddx * _1772;\n    float2 _1780 = ddy * _1772;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1768), clamp(0.5f * log2(max(max(dot(_1776, _1776), dot(_1780, _1780)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1813 = _586_fa_counts.y < 0.5f;\n    bool _1820;\n    if (!_1813)\n    {\n        _1820 = _586_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1820 = _1813;\n    }\n    if (_1820)\n    {\n        return;\n    }\n    float3 _1826 = ddx(world_pos);\n    float3 _1829 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1833 = fa_cluster_texel(param);\n    int _1837 = int(_1833.w);\n    if (_1837 < 1)\n    {\n        return;\n    }\n    int _1847 = int(_586_fa_counts.y + 0.5f);\n    int param_1 = _1847;\n    float4 _1851 = fa_light_texel(param_1);\n    float2 _1854 = _1851.yz;\n    int _1858 = int(_1851.w);\n    int param_2 = _1847 + 1;\n    float4 _1863 = fa_light_texel(param_2);\n    float _1864 = _1863.x;\n    int _1870 = int(_586_fa_counts.w + 0.5f) - 1;\n    int _1874 = int(_1833.z);\n    float3 _2139;\n    for (int k = 0; k < _1837; k++)\n    {\n        int _1887 = _1874 + k;\n        int param_3 = _1858 + (_1887 >> 2);\n        int _1904 = (_1847 + 2) + (int(fa_light_texel(param_3)[_1887 & 3]) * 7);\n        int param_4 = _1904 + 6;\n        float4 _1909 = fa_light_texel(param_4);\n        if (((int(_1909.w + 0.5f) >> _1870) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1904;\n        float4 _1924 = fa_light_texel(param_5);\n        int param_6 = _1904 + 1;\n        float4 _1929 = fa_light_texel(param_6);\n        int param_7 = _1904 + 2;\n        float4 _1934 = fa_light_texel(param_7);\n        float3 _1937 = _1924.xyz;\n        float _1942 = dot(_1937, world_pos) + _1924.w;\n        float3 _1944 = _1929.xyz;\n        float _1949 = dot(_1944, world_pos) + _1929.w;\n        float3 _1951 = _1934.xyz;\n        float _1956 = dot(_1951, world_pos) + _1934.w;\n        bool _1961 = abs(_1942) > 0.5f;\n        bool _1969;\n        if (!_1961)\n        {\n            _1969 = abs(_1949) > 0.5f;\n        }\n        else\n        {\n            _1969 = _1961;\n        }\n        bool _1977;\n        if (!_1969)\n        {\n            _1977 = abs(_1956) > 0.5f;\n        }\n        else\n        {\n            _1977 = _1969;\n        }\n        if (_1977)\n        {\n            continue;\n        }\n        float _1992 = clamp(dot(geo_normal, normalize(_1951)) * _1909.z, 0.0f, 1.0f);\n        if (_1992 <= 0.0f)\n        {\n            continue;\n        }\n        float _2012 = (clamp((0.5f - abs(_1956)) * 10.0f, 0.0f, 1.0f) * _1992) * _1909.x;\n        float2 _2020 = float2(_1942 + 0.5f, 0.5f - _1949);\n        float2 _2030 = float2(dot(_1937, _1826), dot(_1944, _1826));\n        float2 _2040 = float2(dot(_1937, _1829), dot(_1944, _1829));\n        int param_8 = _1904 + 5;\n        float4 _2045 = fa_light_texel(param_8);\n        int param_9 = _1904 + 3;\n        float4 _2050 = fa_light_texel(param_9);\n        int param_10 = _1904 + 4;\n        float4 _2055 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2045.xyz;\n        bool _2065 = _2050.z > _2050.x;\n        if (_2065)\n        {\n            float4 param_11 = _2050;\n            float2 param_12 = _2020;\n            float2 param_13 = _1854;\n            float2 param_14 = _2030;\n            float2 param_15 = _2040;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1864 > 0.5f) && (_1864 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2091 = fa_dc_to_linear(param_16);\n                float4 _9848 = tx;\n                _9848.x = _2091.x;\n                _9848.y = _2091.y;\n                _9848.z = _2091.z;\n                tx = _9848;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2012 * tex_a) * _2045.w, 0.0f, 1.0f).xxx);\n        if (_2055.z > _2055.x)\n        {\n            float4 param_17 = _2055;\n            float2 param_18 = _2020;\n            float2 param_19 = _1854;\n            float2 param_20 = _2030;\n            float2 param_21 = _2040;\n            float4 _2135 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1864 > 1.5f)\n            {\n                float3 param_22 = _2135.xyz;\n                float3 _2145 = fa_dc_to_srgb(param_22);\n                _2139 = _2145;\n            }\n            else\n            {\n                _2139 = _2135.xyz;\n            }\n            float3 _2154 = (_2139 * 2.0f) - 1.0f.xxx;\n            float2 _2159 = _2154.xy * _1909.y;\n            float3 _2181 = (normalize(_1937) * _2159.x) + (normalize(_1944) * _2159.y);\n            float3 _2184 = normalize(normal);\n            normal = normalize(lerp(_2184, normalize((_2184 * max(_2154.z, 0.0500000007450580596923828125f)) + (_2181 - (_2184 * dot(_2184, _2181)))), clamp(_2012 * (_2065 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7529 = ix < org.x;\n    bool _7538;\n    if (!_7529)\n    {\n        _7538 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7538 = _7529;\n    }\n    bool _7546;\n    if (!_7538)\n    {\n        _7546 = iz < org.y;\n    }\n    else\n    {\n        _7546 = _7538;\n    }\n    bool _7555;\n    if (!_7546)\n    {\n        _7555 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7555 = _7546;\n    }\n    if (_7555)\n    {\n        return 0.0f;\n    }\n    int _7565 = ((ix & 31) * 32) + (iz & 31);\n    int _7570 = base + (_7565 >> 2);\n    float4 _7581 = fa_light_tex.Load(int3(int2(_7570 & 1023, _7570 >> 10), 0));\n    int _7584 = _7565 & 3;\n    float _7588;\n    if (_7584 == 0)\n    {\n        _7588 = _7581.x;\n    }\n    else\n    {\n        float _7596;\n        if (_7584 == 1)\n        {\n            _7596 = _7581.y;\n        }\n        else\n        {\n            float _7604;\n            if (_7584 == 2)\n            {\n                _7604 = _7581.z;\n            }\n            else\n            {\n                _7604 = _7581.w;\n            }\n            _7596 = _7604;\n        }\n        _7588 = _7596;\n    }\n    return float(y < (_7588 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_586_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7634 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7639 = _7634.xz - 0.5f.xx;\n    float2 _7642 = floor(_7639);\n    float2 _7646 = _7639 - _7642;\n    int _7650 = int(_7642.x);\n    int _7654 = int(_7642.y);\n    int _7658 = int(_586_fa_weather3.x);\n    int2 _7666 = int2(int(_586_fa_weather3.y), int(_586_fa_weather3.z));\n    int param = _7650;\n    int param_1 = _7654;\n    float _7674 = _7634.y;\n    float param_2 = _7674;\n    int param_3 = _7658;\n    int2 param_4 = _7666;\n    int _7682 = _7650 + 1;\n    int param_5 = _7682;\n    int param_6 = _7654;\n    float param_7 = _7674;\n    int param_8 = _7658;\n    int2 param_9 = _7666;\n    int _7696 = _7654 + 1;\n    int param_10 = _7650;\n    int param_11 = _7696;\n    float param_12 = _7674;\n    int param_13 = _7658;\n    int2 param_14 = _7666;\n    int param_15 = _7682;\n    int param_16 = _7696;\n    float param_17 = _7674;\n    int param_18 = _7658;\n    int2 param_19 = _7666;\n    float _7726 = _7646.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7726), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7726), _7646.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _586_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7316 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7326 = _7316 + dot(_7316, _7316.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7326.x + _7326.y) * _7326.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7340 = floor(p);\n    float2 _7343 = frac(p);\n    float2 _7351 = (_7343 * _7343) * (3.0f.xx - (_7343 * 2.0f));\n    float2 _7356 = mod(_7340, period.xx);\n    float2 _7363 = mod(_7340 + 1.0f.xx, period.xx);\n    float2 param = _7356;\n    float2 param_1 = float2(_7363.x, _7356.y);\n    float _7375 = _7351.x;\n    float2 param_2 = float2(_7356.x, _7363.y);\n    float2 param_3 = _7363;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7375), lerp(fa_hash21(param_2), fa_hash21(param_3), _7375), _7351.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7418 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7418 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7426 = xz * 3.0f;\n    float2 _7432 = mod(floor(_7426), 3840.0f.xx);\n    float2 param = _7432 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7450 = frac(_7426) - 0.5f.xx;\n    float2 param_1 = _7432 + 3.0f.xx;\n    float2 param_2 = _7432 + 29.0f.xx;\n    float2 _7468 = _7450 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7432 + 17.0f.xx;\n    float _7480 = frac((_586_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7483 = length(_7468);\n    float _7488 = _7483 - (_7480 * 0.3499999940395355224609375f);\n    return (_7468 / max(_7483, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7488 * 70.0f) * (((1.0f - _7480) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7488)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7450.x), abs(_7450.y))))) * _7418);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7742 = clamp(_586_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7742;\n    float _7746 = clamp(_586_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7746;\n    float _7750 = clamp(_586_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7750;\n    if (((_7742 <= 0.0f) && (_7746 <= 0.0f)) && (_7750 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7768 = 1.0f - fa_shelter(param);\n    float _7770 = wet;\n    float _7771 = _7770 * _7768;\n    wet = _7771;\n    float _7773 = snow;\n    float _7774 = _7773 * _7768;\n    snow = _7774;\n    float _7776 = pud;\n    float _7777 = _7776 * _7768;\n    pud = _7777;\n    if (((_7771 <= 0.0f) && (_7774 <= 0.0f)) && (_7777 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7792 = s.normal;\n    float _7796 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7792).y);\n    float _7799 = s.metallic;\n    float _7801 = 1.0f - clamp(_7799, 0.0f, 1.0f);\n    float _7805 = 1.0f - _7796;\n    float _7806 = wet * _7805;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7806) * _7801));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7806);\n    float _7829 = (0.300000011920928955078125f * _7806) * _7801;\n    if (_7829 > s.clearcoat)\n    {\n        s.clearcoat = _7829;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7842;\n    if (pud > 0.0f)\n    {\n        _7842 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7842 = 0.0f;\n    }\n    if (_7842 > 0.0f)\n    {\n        float2 _7860 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7860 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7860 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7894 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7842) * _7805;\n        if (_7894 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7894.xxx);\n            float _7909 = clamp(_586_fa_weather2.x, 0.0f, 1.0f);\n            if (_7909 > 0.0f)\n            {\n                float2 param_5 = _7860;\n                float param_6 = _7909;\n                float param_7 = fa_footprint;\n                float2 _7921 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7921.x, 0.0f, _7921.y) * _7894);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7894));\n            s.metallic *= (1.0f - _7894);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7894);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7894);\n            s.clearcoat = max(s.clearcoat, _7894);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_586_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7796 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7805;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7796);\n    s.clearcoat *= _7805;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4782_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4782_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_586_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4723 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4723;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_586_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5375 = (1.0f - _586_fa_rpa_tile.w) - _586_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5380 = _586_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5375 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5380)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _586_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5375;\n            }\n        }\n        else\n        {\n            amb = _586_fa_ambient.xyz * _5375;\n        }\n    }\n    bool _5430 = _586_fa_rpa_tile.w > 0.0f;\n    if (_5430)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _586_fa_rpa_tile.xy;\n            float param_4 = _586_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _586_fa_rpa_tile.w);\n        }\n    }\n    bool _5461 = _586_fa_rpb_tile.w > 0.0f;\n    if (_5461)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _586_fa_rpb_tile.xy;\n            float param_7 = _586_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _586_fa_rpb_tile.w);\n        }\n    }\n    if ((_5380 || _5430) || _5461)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4743 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4746 = _4743.x;\n    float _4748 = _4743.z;\n    float2 e = float2(_4746, _4748);\n    if (_4743.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4748)) * ((_4746 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4746)) * ((_4748 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8010 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8015 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8020 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8025 = fa_light_texel(param_3);\n    bool _8028 = _8025.z < 0.5f;\n    bool _8036;\n    if (!_8028)\n    {\n        _8036 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8036 = _8028;\n    }\n    if (_8036)\n    {\n        return 0.0f.xxx;\n    }\n    float _8043 = max(_8010.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8046 = _8015.xyz;\n    float3 _8050 = _8010.xyz;\n    float3 _8054 = (fa_world_pos - _8050) / _8043.xxx;\n    float3 _8063 = min(_8054 + 0.5f.xxx, (_8046 - 0.5f.xxx) - _8054);\n    float _8072 = min(_8063.x, min(_8063.y, _8063.z));\n    if (!(_8072 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8087 = _8046 - 1.0f.xxx;\n    float3 _8088 = clamp(_8054, 0.0f.xxx, _8087);\n    float3 _8096 = min(floor(_8088), max(_8046 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8100 = _8088 - _8096;\n    float3 _8111 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8043));\n    int _8116 = int(_8020.y + 0.5f);\n    float _8121 = 0.3257350027561187744140625f * n.y;\n    float _8125 = 0.3257350027561187744140625f * n.z;\n    float _8129 = 0.3257350027561187744140625f * n.x;\n    float _8136 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8143 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8152 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8159 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8172 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8179 = 8 + int(_8025.w);\n    float _8206;\n    float _8219;\n    float _8233;\n    for (int k = 0; k < _8179; k++)\n    {\n        float _8192 = float(k & 1);\n        float _8196 = float((k >> 1) & 1);\n        float _8200 = float((k >> 2) & 1);\n        if (_8192 > 0.5f)\n        {\n            _8206 = _8100.x;\n        }\n        else\n        {\n            _8206 = 1.0f - _8100.x;\n        }\n        if (_8196 > 0.5f)\n        {\n            _8219 = _8100.y;\n        }\n        else\n        {\n            _8219 = 1.0f - _8100.y;\n        }\n        if (_8200 > 0.5f)\n        {\n            _8233 = _8100.z;\n        }\n        else\n        {\n            _8233 = 1.0f - _8100.z;\n        }\n        float _8243 = (_8206 * _8219) * _8233;\n        if (!(_8243 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8256 = min(_8096 + float3(_8192, _8196, _8200), _8087);\n        int _8276 = int(((_8020.x + _8256.x) + (_8015.x * (_8256.y + (_8015.y * _8256.z)))) + 0.5f);\n        float2 _8290 = float2(float(_8276 % _8116) * 10.0f, 1024.0f + (float(_8276 / _8116) * 11.0f));\n        float2 param_4 = _8290 + float2(9.5f, 10.5f);\n        float4 _8298 = fa_gi_fetch(param_4);\n        bool _8301 = _8298.y < 0.5f;\n        bool _8310;\n        if (!_8301)\n        {\n            _8310 = _8298.x > _8025.y;\n        }\n        else\n        {\n            _8310 = _8301;\n        }\n        if (_8310)\n        {\n            continue;\n        }\n        float3 _8322 = _8111 - (_8050 + (_8256 * _8043));\n        float _8325 = length(_8322);\n        float3 _8331 = _8322 / max(_8325, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8341 = max(9.9999997473787516355514526367188e-05f, (dot(-_8331, n) + 1.0f) * 0.5f);\n        float w = _8243 * (_8341 * _8341);\n        float3 param_5 = _8331;\n        float2 param_6 = (_8290 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8360 = fa_gi_fetch(param_6);\n        float _8367 = _8325 / max(_8020.z, 9.9999997473787516355514526367188e-05f);\n        float _8370 = _8360.x;\n        if (_8367 > _8370)\n        {\n            float _8383 = max(_8360.y - (_8370 * _8370), 0.0f);\n            float _8388 = _8367 - _8370;\n            float _8397 = _8383 / max(_8383 + (_8388 * _8388), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8397 * _8397) * _8397);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8290 + float2(0.5f, 10.5f);\n        float2 param_8 = _8290 + float2(1.5f, 10.5f);\n        float2 param_9 = _8290 + float2(2.5f, 10.5f);\n        float2 param_10 = _8290 + float2(3.5f, 10.5f);\n        float2 param_11 = _8290 + float2(4.5f, 10.5f);\n        float2 param_12 = _8290 + float2(5.5f, 10.5f);\n        float2 param_13 = _8290 + float2(6.5f, 10.5f);\n        float2 param_14 = _8290 + float2(7.5f, 10.5f);\n        float2 param_15 = _8290 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8121)) + (fa_gi_fetch(param_9).xyz * _8125)) + (fa_gi_fetch(param_10).xyz * _8129)) + (fa_gi_fetch(param_11).xyz * _8136)) + (fa_gi_fetch(param_12).xyz * _8143)) + (fa_gi_fetch(param_13).xyz * _8152)) + (fa_gi_fetch(param_14).xyz * _8159)) + (fa_gi_fetch(param_15).xyz * _8172)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8072 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8522;\n    if (_586_fa_gi.z > 0.5f)\n    {\n        _8522 = _8025.x;\n    }\n    else\n    {\n        _8522 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8020.w * _8522);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _8543 = _586_fa_stereo_px.x > 0.0f;\n    bool _8551;\n    if (_8543)\n    {\n        _8551 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n    }\n    else\n    {\n        _8551 = _8543;\n    }\n    float4 _8552;\n    if (_8551)\n    {\n        _8552 = _586_fa_camera_pos_r;\n    }\n    else\n    {\n        _8552 = _586_fa_camera_pos;\n    }\n    float3 _8564 = normalize(_8552.xyz - fa_world_pos);\n    int _8569 = int(_586_fa_gi.x + 0.5f);\n    int _8574 = int(_586_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8574) && (k < 8); k++)\n    {\n        int param = _8569 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8564;\n        float3 _8599 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8604 = param_3 * left;\n        acc += (_8599 * _8604);\n        left -= _8604;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_586_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8633 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8633;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_586_fa_gi_px.x > 0.5f)\n    {\n        float4 _8675 = float4(fa_world_pos, 1.0f);\n        float2 _8694 = float2(dot(_586_fa_ct_vpx, _8675), dot(_586_fa_ct_vpy, _8675)) / max(dot(_586_fa_ct_vpw, _8675), 9.9999997473787516355514526367188e-05f).xx;\n        float _8703;\n        if (_586_fa_ct_a.y > 0.5f)\n        {\n            _8703 = (_8694.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8703 = 0.5f - (_8694.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8694.x * 0.5f) + 0.5f, _8703) * _586_fa_ct_a.zw), int2(0, 0), int2(_586_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_586_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _586_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_586_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5563 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5571 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5574 = int(_5563);\n    int _5577 = int(_5571);\n    float _5587 = _5571 - float(_5577);\n    int _5642 = (_5574 * 9) + _5577;\n    int _5662 = ((_5574 + 1) * 9) + _5577;\n    return lerp(lerp(_5638[_5642], _5638[_5642 + 1], _5587), lerp(_5638[_5662], _5638[_5662 + 1], _5587), _5563 - float(_5574));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _9571 = false;\n    float _9572 = 1.0f;\n    float _9573 = 1.0f;\n    float _9574 = 1.0f;\n    float _9575 = 0.0f;\n    float _9576 = 0.0f;\n    float _9577 = 0.0f;\n    float _9578 = 0.0f;\n    float _9580 = 1.0f;\n    bool _9581 = false;\n    float3 _9582 = 0.0f.xxx;\n    float _9583 = 1.0f;\n    float _9584 = 1.0f;\n    float _9585 = 1.0f;\n    float _9586 = 0.0f;\n    float _9587 = 0.0f;\n    float3 _9588 = float3(1.0f, 0.0f, 0.0f);\n    float3 _9589 = float3(0.0f, 0.0f, 1.0f);\n    float _9590 = 1.0f;\n    float _9591 = 1.0f;\n    bool _9592 = false;\n    float _9593 = 0.0f;\n    float3 _9594 = float3(1.0f, 0.0f, 0.0f);\n    float _9595 = 0.0f;\n    float _9596 = 0.0f;\n    float3 _9597 = 1.0f.xxx;\n    float _9598 = 0.0f;\n    float _5721 = clamp(s.specular, 0.0f, 1.0f);\n    float _5725 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5730 = (_5721 != 1.0f) || (_5725 != 1.5f);\n    bool _5738;\n    if (!_5730)\n    {\n        _5738 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5738 = _5730;\n    }\n    if (_5738)\n    {\n        float _5746 = (_5725 - 1.0f) / (_5725 + 1.0f);\n        f0 = lerp(min((_5746 * _5746).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5721, s.albedo, metallic.xxx);\n        _9572 = lerp(_5721, 1.0f, metallic);\n        _9571 = true;\n    }\n    float _5773 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5773 > 0.0f)\n    {\n        float _5781 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _9575 = _5773;\n        _9576 = _5781;\n        float _5788 = _5781 * _5781;\n        _9577 = _5788;\n        _9578 = _5788 * _5788;\n        float _5800 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _9580 = _5800;\n        _9573 = 1.0f - (_5773 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5800, 0.0f, 1.0f), 5.0f))));\n        _9571 = true;\n    }\n    float3 _5819 = max(s.sheen_color, 0.0f.xxx);\n    float _5828 = max(_5819.x, max(_5819.y, _5819.z));\n    if (_5828 > 0.0f)\n    {\n        float _5836 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _9581 = true;\n        _9582 = _5819;\n        _9583 = _5836;\n        _9584 = _5836 * _5836;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5836;\n        float _5853 = fa_sheen_albedo(param, param_1);\n        _9586 = _5853;\n        _9585 = 1.0f - min(_5828 * _5853, 1.0f);\n        _9571 = true;\n    }\n    _9574 = _9573 * _9585;\n    float _5872 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5872 != 0.0f)\n    {\n        float3 _5887 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5887;\n        if (dot(_5887, _5887) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5899 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5899.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5899.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5899.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5903 = t;\n        float3 _5904 = normalize(_5903);\n        t = _5904;\n        float3 _5929 = normalize((_5904 * cos(s.anisotropy_rotation)) + ((cross(n, _5904) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _9588 = _5929;\n        _9589 = cross(n, _5929);\n        float _5939 = roughness * roughness;\n        float _5945 = lerp(_5939, 1.0f, _5872 * _5872);\n        bool _5947 = _5872 > 0.0f;\n        _9590 = _5947 ? _5945 : _5939;\n        _9591 = _5947 ? _5939 : _5945;\n        _9587 = _5872;\n        _9571 = true;\n    }\n    float _5964 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5964 > 0.0f)\n    {\n        float3 _5979 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5979;\n        if (dot(_5979, _5979) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5990 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5990.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5990.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5990.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5994 = t_1;\n        float3 _5995 = normalize(_5994);\n        t_1 = _5995;\n        float3 _6004 = cross(n, _5995) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _9594 = normalize((t_1 * s.hair_flow.x) + (_6004 * s.hair_flow.y));\n        }\n        else\n        {\n            _9594 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6004 * sin(s.anisotropy_rotation)));\n        }\n        _9592 = true;\n        _9593 = _5964;\n        _9595 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _9596 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _9597 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _9598 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5964;\n        _9571 = true;\n    }\n    FaLayers _9627 = { _9571, _9572, _9573, _9574, _9575, _9576, _9577, _9578, i.world_normal, _9580, _9581, _9582, _9583, _9584, _9585, _9586, _9587, _9588, _9589, _9590, _9591, _9592, _9593, _9594, _9595, _9596, _9597, _9598 };\n    return _9627;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5527 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5530 = _5527.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5530 * _5530, exp2((-9.27999973297119140625f) * ndv)) * _5530) + _5527.y)) + _5527.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4962 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4969 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4976 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4982 = dot(bx.xyz, d);\n    float _4986 = dot(by.xyz, d);\n    float _4990 = dot(bz.xyz, d);\n    float _4996;\n    if (_4982 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4996 = (1.0f - _4962) / _4982;\n    }\n    else\n    {\n        float _5010;\n        if (_4982 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5010 = ((-1.0f) - _4962) / _4982;\n        }\n        else\n        {\n            _5010 = 1000000015047466219876688855040.0f;\n        }\n        _4996 = _5010;\n    }\n    float tx = _4996;\n    float _5027;\n    if (_4986 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5027 = (1.0f - _4969) / _4986;\n    }\n    else\n    {\n        float _5040;\n        if (_4986 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5040 = ((-1.0f) - _4969) / _4986;\n        }\n        else\n        {\n            _5040 = 1000000015047466219876688855040.0f;\n        }\n        _5027 = _5040;\n    }\n    float ty = _5027;\n    float _5056;\n    if (_4990 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5056 = (1.0f - _4976) / _4990;\n    }\n    else\n    {\n        float _5069;\n        if (_4990 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5069 = ((-1.0f) - _4976) / _4990;\n        }\n        else\n        {\n            _5069 = 1000000015047466219876688855040.0f;\n        }\n        _5056 = _5069;\n    }\n    float _5081 = tx;\n    float _5084 = (_5081 > 0.0f) ? _5081 : 1000000015047466219876688855040.0f;\n    tx = _5084;\n    float _5085 = ty;\n    float _5088 = (_5085 > 0.0f) ? _5085 : 1000000015047466219876688855040.0f;\n    ty = _5088;\n    float _5098 = min(_5084, min(_5088, (_5056 > 0.0f) ? _5056 : 1000000015047466219876688855040.0f));\n    if (_5098 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5114 = (fa_world_pos + (d * _5098)) - posw.xyz;\n    float3 _5119;\n    if (dot(_5114, _5114) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5119 = normalize(_5114);\n    }\n    else\n    {\n        _5119 = d;\n    }\n    return _5119;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4795;\n    if (lv == 0)\n    {\n        _4795 = 0.0f;\n    }\n    else\n    {\n        _4795 = res + 2.0f;\n    }\n    float _4805;\n    if (lv == 0)\n    {\n        _4805 = 0.0f;\n    }\n    else\n    {\n        _4805 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4795, _4805)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4851;\n    if (res > 64.5f)\n    {\n        _4851 = 5.0f;\n    }\n    else\n    {\n        _4851 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4866 = clamp(rough, 0.0f, 1.0f) * (_4851 - 1.0f);\n    int _4873 = int(min(floor(_4866), _4851 - 2.0f));\n    float _4878 = _4866 - float(_4873);\n    float3 param = d;\n    float2 _4882 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4873;\n    float2 param_4 = _4882;\n    float3 _4892 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4878 < 0.00200000009499490261077880859375f)\n    {\n        return _4892;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4873 + 1;\n    float2 param_8 = _4882;\n    return lerp(_4892, fa_probe_level(param_5, param_6, param_7, param_8), _4878.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5145 = (1.0f - _586_fa_rpa_tile.w) - _586_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5149 = _5145 > 0.0005000000237487256526947021484375f;\n    bool _5155;\n    if (_5149)\n    {\n        _5155 = _586_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5155 = _5149;\n    }\n    if (_5155)\n    {\n        float _5161 = rough * rough;\n        float _5190 = 0.60000002384185791015625f * _5161;\n        outc = lerp(lerp(_586_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_586_fa_env_horizon.xyz, _586_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5161)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5190, 0.0500000007450580596923828125f + _5190, d.y).xxx), ((_586_fa_env_sky.xyz + _586_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5161 * 0.60000002384185791015625f).xxx) * _5145;\n    }\n    float4 _5254;\n    float4 _5275;\n    float4 _5289;\n    float4 _5303;\n    float4 _5317;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _586_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5145;\n        bool _5244;\n        if (_5149)\n        {\n            _5244 = _586_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5244 = _5149;\n        }\n        bool run = _5244;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5254 = _586_fa_rpa_tile;\n            }\n            else\n            {\n                _5254 = _586_fa_rpb_tile;\n            }\n            origin = _5254.xy;\n            res = _5254.z;\n            wgt = _5254.w;\n            run = _5254.w > 0.0f;\n            if (t == 1)\n            {\n                _5275 = _586_fa_rpa_pos;\n            }\n            else\n            {\n                _5275 = _586_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5289 = _586_fa_rpa_bx;\n            }\n            else\n            {\n                _5289 = _586_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5303 = _586_fa_rpa_by;\n            }\n            else\n            {\n                _5303 = _586_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5317 = _586_fa_rpa_bz;\n            }\n            else\n            {\n                _5317 = _586_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5275;\n                float4 param_2 = _5289;\n                float4 param_3 = _5303;\n                float4 param_4 = _5317;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6083 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6083, _6083) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6083), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6111;\n            if (L.aniso >= 0.0f)\n            {\n                _6111 = L.b;\n            }\n            else\n            {\n                _6111 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6111, v), _6111), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6142 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6142.x) + (L.f90.xxx * _6142.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6212 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6212.x) + _6212.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6263 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6267 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6278 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6278;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6263;\n    float param_5 = _6267;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6263.xxx);\n    FaLayers _6295 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6295;\n    float3 param_8 = _6278;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6267;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_586_fa_cl_info.x) + int(_586_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_586_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6589;\n    if (fa_lm.z > 0.5f)\n    {\n        _6589 = 0.0f;\n    }\n    else\n    {\n        _6589 = 1.0f - clamp(_586_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6600 = _6589 < 1.0f;\n    bool _6606;\n    if (_6600)\n    {\n        int param = li;\n        _6606 = fa_light_baked(param);\n    }\n    else\n    {\n        _6606 = _6600;\n    }\n    return _6606 ? _6589 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _764 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _777 = (c - (ru * hx)) - p;\n        float3 _783 = ru * (2.0f * hx);\n        float _789 = max(dot(_783, _783), 9.9999999392252902907785028219223e-09f);\n        float _793 = dot(_777, _783);\n        float t = clamp((-_793) / _789, 0.0f, 1.0f);\n        if (_764)\n        {\n            float _808 = dot(r, _783);\n            float _814 = _789 - (_808 * _808);\n            if (abs(_814) > (9.9999997473787516355514526367188e-06f * _789))\n            {\n                t = clamp(((dot(r, _777) * _808) - _793) / _814, 0.0f, 1.0f);\n            }\n        }\n        return (p + _777) + (_783 * t);\n    }\n    float3 q = p;\n    float _846 = dot(r, axis);\n    bool _854;\n    if (_764)\n    {\n        _854 = abs(_846) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _854 = _764;\n    }\n    if (_854)\n    {\n        float _864 = dot(c - p, axis) / _846;\n        if (_864 > 0.0f)\n        {\n            q = p + (r * _864);\n        }\n    }\n    float3 _877 = q - c;\n    float2 xy = float2(dot(_877, ru), dot(_877, uu));\n    if (shape > 0.5f)\n    {\n        float _892 = length(xy);\n        if (_892 > hx)\n        {\n            xy *= (hx / _892);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _645_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _645_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _684 = dot(d, right);\n    float _688 = dot(d, up);\n    float _699;\n    if (((_684 * _684) + (_688 * _688)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _699 = atan2(_688, _684) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _699 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_699 - floor(_699)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _535 = abs(d);\n    float _537 = _535.x;\n    float _539 = _535.y;\n    bool _540 = _537 >= _539;\n    bool _548;\n    if (_540)\n    {\n        _548 = _537 >= _535.z;\n    }\n    else\n    {\n        _548 = _540;\n    }\n    int _549;\n    if (_548)\n    {\n        _549 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _563;\n        if (_539 >= _535.z)\n        {\n            _563 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _563 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _549 = _563;\n    }\n    return _549;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _930 = fa_light_base(param);\n    bool _934 = _586_fa_ambient.w > 4.5f;\n    int param_1 = _930;\n    float4 _938 = fa_light_texel(param_1);\n    int param_2 = _930 + 1;\n    float4 _943 = fa_light_texel(param_2);\n    float _946 = _943.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _958 = _934 && (_946 > 2.5f);\n    fa_light_is_area = _958;\n    bool _960 = _946 < 0.5f;\n    float3 l;\n    if (_960)\n    {\n        l = normalize(_938.xyz);\n        if (_934)\n        {\n            int param_3 = _930 + 6;\n            float4 _974 = fa_light_texel(param_3);\n            if (_974.z > 0.5f)\n            {\n                int param_4 = _930 + 4;\n                float4 _984 = fa_light_texel(param_4);\n                int param_5 = _930 + 5;\n                float4 _989 = fa_light_texel(param_5);\n                float2 param_6 = _974.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _984.xyz) * _984.w, (-dot(world_pos, _989.xyz)) * _989.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1019 = _938.xyz;\n        float3 _1021 = _1019 - world_pos;\n        float3 to_light = _1021;\n        float _1024 = length(_1021);\n        float reach = _1024;\n        bool front = true;\n        if (_958)\n        {\n            int param_8 = _930 + 7;\n            reach = max(_1024 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _930 + 4;\n            float4 _1048 = fa_light_texel(param_9);\n            int param_10 = _930 + 5;\n            float4 _1053 = fa_light_texel(param_10);\n            int param_11 = _930 + 6;\n            float4 _1058 = fa_light_texel(param_11);\n            float _1059 = _1058.w;\n            int param_12 = _930 + 2;\n            float3 _1066 = normalize(fa_light_texel(param_12).xyz);\n            bool _1068 = _1059 > 1.5f;\n            bool _1076;\n            if (!_1068)\n            {\n                _1076 = dot(_1066, to_light) < 0.0f;\n            }\n            else\n            {\n                _1076 = _1068;\n            }\n            front = _1076;\n            float3 r = 0.0f.xxx;\n            bool _1083 = _586_fa_stereo_px.x > 0.0f;\n            bool _1094;\n            if (_1083)\n            {\n                _1094 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n            }\n            else\n            {\n                _1094 = _1083;\n            }\n            float4 _1095;\n            if (_1094)\n            {\n                _1095 = _586_fa_camera_pos_r;\n            }\n            else\n            {\n                _1095 = _586_fa_camera_pos;\n            }\n            float3 _1108 = _1095.xyz - world_pos;\n            bool _1112 = dot(n, n) > 0.5f;\n            bool _1120;\n            if (_1112)\n            {\n                _1120 = dot(_1108, _1108) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1120 = _1112;\n            }\n            if (_1120)\n            {\n                r = reflect(-normalize(_1108), normalize(n));\n            }\n            float3 param_13 = _1019;\n            float3 param_14 = _1066;\n            float3 param_15 = _1048.xyz;\n            float3 param_16 = _1053.xyz;\n            float param_17 = _1048.w;\n            float param_18 = _1053.w;\n            float param_19 = _1059;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1156 = length(to_light);\n        dist = _1156;\n        l = to_light / max(_1156, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1170 = reach / max(_938.w, 0.001000000047497451305389404296875f);\n        float _1176 = clamp(1.0f - (_1170 * _1170), 0.0f, 1.0f);\n        float _1178;\n        if (front)\n        {\n            _1178 = _1176 * _1176;\n        }\n        else\n        {\n            _1178 = 0.0f;\n        }\n        atten = _1178;\n        bool _1189 = _946 < 2.5f;\n        if ((_946 > 1.5f) && _1189)\n        {\n            int param_22 = _930 + 2;\n            float4 _1197 = fa_light_texel(param_22);\n            float _1207 = _1197.w;\n            int param_23 = _930 + 3;\n            float4 _1212 = fa_light_texel(param_23);\n            float _1213 = _1212.x;\n            float cos_inner = _1213;\n            if (_1213 > 1.5f)\n            {\n                cos_inner = lerp(_1207, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1207, cos_inner, dot(-l, normalize(_1197.xyz)));\n        }\n        if (_934 && (_946 < 1.5f))\n        {\n            int param_24 = _930 + 6;\n            float4 _1237 = fa_light_texel(param_24);\n            if (_1237.z > 0.5f)\n            {\n                float3 _1245 = -to_light;\n                int param_25 = _930 + 4;\n                int param_26 = _930 + 5;\n                float3 _1259 = fa_light_texel(param_25).xyz;\n                float3 _1263 = fa_light_texel(param_26).xyz;\n                float3 _1272 = float3(dot(_1245, _1259), dot(_1245, _1263), dot(_1245, cross(_1259, _1263)));\n                float3 param_27 = _1272;\n                int _1276 = fa_cube_face(param_27);\n                int param_28 = _1276;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1303 = float2(dot(_1272, cross(param_29, param_30)), dot(_1272, param_30)) / max(dot(_1272, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1307 = _1276 / 3;\n                float2 param_31 = _1237.xy + (float2(float(_1276 - (_1307 * 3)), float(_1307)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1303.x), 0.5f - (0.5f * _1303.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _930 + 7;\n            float4 _1337 = fa_light_texel(param_33);\n            if (_1337.z > 0.5f)\n            {\n                int param_34 = _930 + 2;\n                int param_35 = _930 + 4;\n                int param_36 = _930 + 5;\n                float2 param_37 = _1337.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_934 && _1189)\n            {\n                int param_42 = _930 + 6;\n                float4 _1384 = fa_light_texel(param_42);\n                int param_43 = _930 + 7;\n                float4 _1389 = fa_light_texel(param_43);\n                bool _1392 = _1384.z > 0.5f;\n                bool _1399;\n                if (!_1392)\n                {\n                    _1399 = _1389.z > 0.5f;\n                }\n                else\n                {\n                    _1399 = _1392;\n                }\n                if (_1399)\n                {\n                    int param_44 = _930 + 2;\n                    float4 _1406 = fa_light_texel(param_44);\n                    float3 _1410 = normalize(_1406.xyz);\n                    int param_45 = _930 + 4;\n                    float4 _1415 = fa_light_texel(param_45);\n                    int param_46 = _930 + 5;\n                    float4 _1420 = fa_light_texel(param_46);\n                    if (_1392)\n                    {\n                        float3 _1428 = -to_light;\n                        float _1435 = _1406.w;\n                        float _1451 = 0.5f / max(dot(_1428, _1410) * (sqrt(max(1.0f - (_1435 * _1435), 0.0f)) / max(_1435, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1384.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1428, _1415.xyz) * _1451), 0.5f - (dot(_1428, _1420.xyz) * _1451));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1389.z > 0.5f)\n                    {\n                        float2 param_49 = _1389.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1410;\n                        float3 param_52 = _1415.xyz;\n                        float3 param_53 = _1420.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9559 = _943.xyz * atten;\n    if (_934)\n    {\n        _9559 *= fa_light_tint;\n    }\n    int _1519;\n    if (_960)\n    {\n        _1519 = 0;\n    }\n    else\n    {\n        _1519 = ((_946 > 1.5f) && (_946 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9570 = { l, _9559, atten, 1.0f, dist, _1519 };\n    return _9570;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4266 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4269 = _4266.w > 0.5f;\n    bool _4279;\n    if (_4269)\n    {\n        _4279 = abs(d - _4266.x) <= tol;\n    }\n    else\n    {\n        _4279 = _4269;\n    }\n    if (_4279)\n    {\n        best = min(best, mod(floor(_4266.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2322 = fa_shadow_depth(param, param_1);\n    float _2326;\n    if (conv.x < 0.5f)\n    {\n        _2326 = _2322;\n    }\n    else\n    {\n        _2326 = (conv.y * conv.z) / (conv.z - (_2322 * (conv.z - conv.y)));\n    }\n    return _2326;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2224;\n    if (gl_FragCoord.x >= _586_fa_stereo_px.x)\n    {\n        _2224 = _586_fa_stereo_px.x;\n    }\n    else\n    {\n        _2224 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2224, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2372 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2378 = float2(cos(_2372), sin(_2372));\n    float2 dir = _2378;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2387;\n        if (k < 0.0f)\n        {\n            _2387 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2387 = k;\n        }\n        float _2410 = clamp((_2387 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2428 = sqrt((float(i) + 0.5f) * 0.0625f) * _2410;\n            float2 param_3 = uv + (dir * (_2275_fa_shadow_bias.zw * _2428));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2442 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2442 < (zr - (_2428 * plane)))\n            {\n                sum += _2442;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2470 = sum / cnt;\n        float _2480;\n        if (k < 0.0f)\n        {\n            _2480 = (-k) / max(_2470, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2480 = k;\n        }\n        fa_shadow_want = ((max(zr - _2470, 0.0f) * unit) * _2480) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2378;\n    }\n    float lit = 0.0f;\n    int _2508 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2508; i_1++)\n    {\n        float _2527 = sqrt((float(i_1) + 0.5f) / float(_2508)) * radius;\n        float2 param_7 = uv + (dir * (_2275_fa_shadow_bias.zw * _2527));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2527 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2508);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3104 = _586_fa_pbr.z < 0.5f;\n    bool _3111;\n    if (!_3104)\n    {\n        _3111 = _2275_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3111 = _3104;\n    }\n    if (_3111)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2275_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3124 = fa_light_texel(param);\n    float _3125 = _3124.x;\n    if (_3125 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3134 = int(_3125 + 0.5f);\n    int param_1 = _3134;\n    float4 _3138 = fa_light_texel(param_1);\n    int param_2 = _3134 + 1;\n    float4 _3143 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3146 = _3138.y;\n    if (_3146 > 0.0f)\n    {\n        float _3163 = 1.0f - smoothstep(0.75f * _3146, _3146, length(world - _2275_fa_shadow_eye.xyz));\n        fade = _3163;\n        if (_3163 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_3138.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3187 = (_3134 + 2) + (face * 6);\n    int param_4 = _3187;\n    int param_5 = _3187 + 1;\n    int param_6 = _3187 + 3;\n    float4 _3201 = fa_light_texel(param_6);\n    int param_7 = _3187 + 4;\n    float4 _3206 = fa_light_texel(param_7);\n    int param_8 = _3187 + 5;\n    float4 _3211 = fa_light_texel(param_8);\n    float _3223 = _3211.x * max(dot(_3201, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3228 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3251 = clamp(dot(n, _3201.xyz), -1.0f, 1.0f);\n    float _3270 = min(sqrt(1.0f - (_3251 * _3251)) / max(abs(dot(n, world - lpos)) / max(dot(_3201, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3273 = _3143.y;\n    float _3275;\n    if (_3273 > 0.0f)\n    {\n        _3275 = _3273;\n    }\n    else\n    {\n        _3275 = 1.5f * _3223;\n    }\n    float4 _3295 = float4(world + (n * (_3275 * sqrt(1.0f - (_3228 * _3228)))), 1.0f);\n    float _3299 = dot(_3201, _3295);\n    float _3302 = _3211.y;\n    if (_3299 < _3302)\n    {\n        return 1.0f;\n    }\n    float2 _3317 = float2(dot(fa_light_texel(param_4), _3295), dot(fa_light_texel(param_5), _3295)) / _3299.xx;\n    float _3319 = _3317.x;\n    bool _3322 = _3319 < _3206.x;\n    bool _3331;\n    if (!_3322)\n    {\n        _3331 = _3319 > _3206.z;\n    }\n    else\n    {\n        _3331 = _3322;\n    }\n    bool _3340;\n    if (!_3331)\n    {\n        _3340 = _3317.y < _3206.y;\n    }\n    else\n    {\n        _3340 = _3331;\n    }\n    bool _3349;\n    if (!_3340)\n    {\n        _3349 = _3317.y > _3206.w;\n    }\n    else\n    {\n        _3349 = _3340;\n    }\n    if (_3349)\n    {\n        return 1.0f;\n    }\n    float _3355 = _3143.x;\n    float _3357;\n    if (_3355 > 0.0f)\n    {\n        _3357 = _3355;\n    }\n    else\n    {\n        _3357 = 1.5f * _3223;\n    }\n    float2 param_9 = _3317;\n    float4 param_10 = _3206;\n    float param_11 = _3299 - (_3357 * (1.0f + (0.5f * _3270)));\n    float param_12 = _3223;\n    float param_13 = 1.0f;\n    float param_14 = _3211.z * 0.25f;\n    float param_15 = (_3223 * min(_3270, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3302, _3211.z);\n    int param_17 = int(_3138.z + 0.5f);\n    float param_18 = _3138.w;\n    float _3408 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _3408, fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4299 = _586_fa_ct_b.w > 0.5f;\n    bool _4305;\n    if (_4299)\n    {\n        _4305 = _586_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4305 = _4299;\n    }\n    bool _4311;\n    if (_4305)\n    {\n        _4311 = _2275_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4311 = _4305;\n    }\n    if (_4311)\n    {\n        int param = (int(_2275_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4323 = fa_light_texel(param);\n        float _4324 = _4323.z;\n        if (_4324 > 0.5f)\n        {\n            traced = true;\n            float _4337 = dot(_586_fa_ct_fwd.xyz, world) + _586_fa_ct_fwd.w;\n            float _4343 = ((0.00200000009499490261077880859375f * _4337) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4349 = float4(world, 1.0f);\n            float _4354 = dot(_586_fa_ct_vpw, _4349);\n            if (_4354 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4371 = float2(dot(_586_fa_ct_vpx, _4349), dot(_586_fa_ct_vpy, _4349)) / _4354.xx;\n                float _4376 = (_4371.x * 0.5f) + 0.5f;\n                float _4380;\n                if (_586_fa_ct_a.y > 0.5f)\n                {\n                    _4380 = (_4371.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4380 = 0.5f - (_4371.y * 0.5f);\n                }\n                bool _4396 = _4376 >= 0.0f;\n                bool _4402;\n                if (_4396)\n                {\n                    _4402 = _4376 < 1.0f;\n                }\n                else\n                {\n                    _4402 = _4396;\n                }\n                bool _4408;\n                if (_4402)\n                {\n                    _4408 = _4380 >= 0.0f;\n                }\n                else\n                {\n                    _4408 = _4402;\n                }\n                bool _4414;\n                if (_4408)\n                {\n                    _4414 = _4380 < 1.0f;\n                }\n                else\n                {\n                    _4414 = _4408;\n                }\n                if (_4414)\n                {\n                    int2 _4421 = int2(_586_fa_ct_a.zw);\n                    int2 _4432 = clamp(int2(float2(_4376, _4380) * _586_fa_ct_a.zw), int2(0, 0), _4421 - int2(1, 1));\n                    float _4436;\n                    if (_4324 < 1.5f)\n                    {\n                        _4436 = 1.0f;\n                    }\n                    else\n                    {\n                        _4436 = (_4324 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4451 = fa_screen_tex.Load(int3(_4432, 0));\n                    bool _4454 = _4451.w > 0.5f;\n                    bool _4464;\n                    if (_4454)\n                    {\n                        _4464 = abs(_4337 - _4451.x) <= _4343;\n                    }\n                    else\n                    {\n                        _4464 = _4454;\n                    }\n                    if (_4464)\n                    {\n                        best = mod(floor(_4451.z / _4436), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4432 + int2(-1, -1);\n                        int2 param_2 = _4421;\n                        float param_3 = _4337;\n                        float param_4 = _4343;\n                        float param_5 = _4436;\n                        float param_6 = best;\n                        float _4489 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4489;\n                        int2 param_7 = _4432 + int2(0, -1);\n                        int2 param_8 = _4421;\n                        float param_9 = _4337;\n                        float param_10 = _4343;\n                        float param_11 = _4436;\n                        float param_12 = _4489;\n                        float _4504 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4504;\n                        int2 param_13 = _4432 + int2(1, -1);\n                        int2 param_14 = _4421;\n                        float param_15 = _4337;\n                        float param_16 = _4343;\n                        float param_17 = _4436;\n                        float param_18 = _4504;\n                        float _4519 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4519;\n                        int2 param_19 = _4432 + int2(-1, 0);\n                        int2 param_20 = _4421;\n                        float param_21 = _4337;\n                        float param_22 = _4343;\n                        float param_23 = _4436;\n                        float param_24 = _4519;\n                        float _4534 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4534;\n                        int2 param_25 = _4432 + int2(1, 0);\n                        int2 param_26 = _4421;\n                        float param_27 = _4337;\n                        float param_28 = _4343;\n                        float param_29 = _4436;\n                        float param_30 = _4534;\n                        float _4549 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4549;\n                        int2 param_31 = _4432 + int2(-1, 1);\n                        int2 param_32 = _4421;\n                        float param_33 = _4337;\n                        float param_34 = _4343;\n                        float param_35 = _4436;\n                        float param_36 = _4549;\n                        float _4564 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4564;\n                        int2 param_37 = _4432 + int2(0, 1);\n                        int2 param_38 = _4421;\n                        float param_39 = _4337;\n                        float param_40 = _4343;\n                        float param_41 = _4436;\n                        float param_42 = _4564;\n                        float _4579 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4579;\n                        int2 param_43 = _4432 + int2(1, 1);\n                        int2 param_44 = _4421;\n                        float param_45 = _4337;\n                        float param_46 = _4343;\n                        float param_47 = _4436;\n                        float param_48 = _4579;\n                        float _4594 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4594;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4597 = !traced;\n    bool _4604;\n    if (!_4597)\n    {\n        _4604 = _586_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4604 = _4597;\n    }\n    if (_4604)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4617 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4617;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2263;\n    if (i == 0)\n    {\n        _2263 = _2275_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2281;\n        if (i == 1)\n        {\n            _2281 = _2275_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2289;\n            if (i == 2)\n            {\n                _2289 = _2275_fa_shadow_split.z;\n            }\n            else\n            {\n                _2289 = _2275_fa_shadow_split.w;\n            }\n            _2281 = _2289;\n        }\n        _2263 = _2281;\n    }\n    return _2263;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2573 = max(_2275_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2578 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2584 = sqrt(1.0f - (_2578 * _2578));\n    float _2592 = min(_2584 / max(_2578, 0.20000000298023223876953125f), 4.0f);\n    float _2597;\n    if (_2275_fa_shadow_bias.y > 0.0f)\n    {\n        _2597 = _2275_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2597 = 1.5f * _2275_fa_shadow_info[ci].x;\n    }\n    float4 _2622 = mul(float4(world + (n * (_2597 * _2584)), 1.0f), _2275_fa_shadow_mat[ci]);\n    rect = _2275_fa_shadow_rect[ci];\n    uv = _2622.xy;\n    z = 0.0f.xxxx;\n    float _2630 = _2622.x;\n    bool _2633 = _2630 < rect.x;\n    bool _2642;\n    if (!_2633)\n    {\n        _2642 = _2630 > rect.z;\n    }\n    else\n    {\n        _2642 = _2633;\n    }\n    bool _2651;\n    if (!_2642)\n    {\n        _2651 = _2622.y < rect.y;\n    }\n    else\n    {\n        _2651 = _2642;\n    }\n    bool _2660;\n    if (!_2651)\n    {\n        _2660 = _2622.y > rect.w;\n    }\n    else\n    {\n        _2660 = _2651;\n    }\n    bool _2667;\n    if (!_2660)\n    {\n        _2667 = _2622.z > 1.0f;\n    }\n    else\n    {\n        _2667 = _2660;\n    }\n    if (_2667)\n    {\n        return false;\n    }\n    float _2676;\n    if (_2275_fa_shadow_bias.x > 0.0f)\n    {\n        _2676 = _2275_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2676 = 1.5f * _2275_fa_shadow_info[ci].x;\n    }\n    z = float4(_2622.z - ((_2676 * (1.0f + (0.5f * _2592))) / _2573), _2275_fa_shadow_info[ci].x, _2573, ((_2275_fa_shadow_info[ci].x * min(_2592, 3.0f)) * 0.5f) / _2573);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2275_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2726 = fa_vsm_texel(param);\n    int _2729 = entry & 3;\n    float _2732;\n    if (_2729 == 0)\n    {\n        _2732 = _2726.x;\n    }\n    else\n    {\n        float _2740;\n        if (_2729 == 1)\n        {\n            _2740 = _2726.y;\n        }\n        else\n        {\n            float _2748;\n            if (_2729 == 2)\n            {\n                _2748 = _2726.z;\n            }\n            else\n            {\n                _2748 = _2726.w;\n            }\n            _2740 = _2748;\n        }\n        _2732 = _2740;\n    }\n    return _2732;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2775 = 0.125f * exp2(float(level));\n    float _2781 = exp2(float(got - level));\n    float _2804 = _2775 * _2781;\n    return float4(_2275_fa_vsm_win[got].xy + (floor((page + floor(((_2275_fa_vsm_win[level].xy - _2275_fa_vsm_win[got].xy) / _2775.xx) + 0.5f.xx)) / _2781.xx) * _2804), _2804, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2823 = 0.125f * exp2(float(level));\n    float2 _2832 = floor((at - _2275_fa_vsm_win[level].xy) / _2823.xx);\n    float _2834 = _2832.x;\n    bool _2835 = _2834 < 0.0f;\n    bool _2842;\n    if (!_2835)\n    {\n        _2842 = _2832.y < 0.0f;\n    }\n    else\n    {\n        _2842 = _2835;\n    }\n    bool _2849;\n    if (!_2842)\n    {\n        _2849 = _2834 >= 64.0f;\n    }\n    else\n    {\n        _2849 = _2842;\n    }\n    bool _2856;\n    if (!_2849)\n    {\n        _2856 = _2832.y >= 64.0f;\n    }\n    else\n    {\n        _2856 = _2849;\n    }\n    if (_2856)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2872 = (int2(_2275_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2832)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2872.y * 64) + _2872.x;\n    float _2884 = fa_vsm_entry(param, param_1);\n    if (_2884 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2896 = (int(_2884 + 0.5f) >> 14) & 15;\n    if (_2896 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2896;\n        float2 param_4 = _2832;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2884);\n    }\n    return float4(_2275_fa_vsm_win[level].xy + (_2832 * _2823), _2823, _2884);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2933 = int(found.w + 0.5f);\n    int _2941 = (_2933 & 16383) - 1;\n    int _2947 = int(_2275_fa_vsm_az.w + 0.5f);\n    float _2951 = found.z * 0.0078125f;\n    float _2956;\n    if (_2275_fa_shadow_bias.y > 0.0f)\n    {\n        _2956 = _2275_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2956 = found.z * 0.01171875f;\n    }\n    float _2969 = _2956 * b.z;\n    int _2995 = _2941 / _2947;\n    float2 _3011 = (float2(float(_2941 - (_2995 * _2947)), float(_2995)) * 136.0f) + float2(4.0f, 4.0f + _2275_fa_vsm_atlas.w);\n    uv = (_3011 + clamp((((a.xy + (a.zw * _2969)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2275_fa_vsm_atlas.xy;\n    rect = float4((_3011 - 3.5f.xx) / _2275_fa_vsm_atlas.xy, (_3011 + 131.5f.xx) / _2275_fa_vsm_atlas.xy);\n    float _3043 = max(_2275_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3048;\n    if (_2275_fa_shadow_bias.x > 0.0f)\n    {\n        _3048 = _2275_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3048 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _2969)) - _2275_fa_vsm_ax.w) * _2275_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3048 * (1.0f + (0.5f * b.w))) / _3043), _2951, _3043, ((_2951 * min(b.w, 3.0f)) * 0.5f) / _3043);\n    fa_vsm_fresh = float(_2933 >> 18);\n    return (_2933 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_586_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3424 = int(_2275_fa_shadow_cfg.x + 0.5f);\n    if (_3424 < 1)\n    {\n        return 1.0f;\n    }\n    bool _3433 = _2275_fa_shadow_lcfg.y > 0.5f;\n    float _3443 = dot(world - _2275_fa_shadow_eye.xyz, _2275_fa_shadow_fwd.xyz);\n    float _3446;\n    if (_3433)\n    {\n        _3446 = _2275_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _3424 - 1;\n        _3446 = fa_shadow_split_at(param);\n    }\n    if (_3443 > _3446)\n    {\n        return 1.0f;\n    }\n    int _3468 = int(_2275_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3433)\n    {\n        int _3486 = int(_2275_fa_vsm_sel.w + 0.5f);\n        float _3501 = log2(max(((_2275_fa_vsm_sel.x * _3443) + _2275_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2275_fa_vsm_sel.z;\n        int _3506 = clamp(int(floor(_3501)), 0, _3486);\n        own = _3506;\n        if (((_2275_fa_shadow_cfg.y > 0.0f) && (_3501 > 0.0f)) && (_3506 < _3486))\n        {\n            t = clamp((frac(_3501) - (1.0f - _2275_fa_shadow_cfg.y)) / _2275_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _3531 = (_3468 == 2) && (own < _3486);\n        wide = _3531;\n        int _3533;\n        if (_3531)\n        {\n            _3533 = min((own + 2), _3486);\n        }\n        else\n        {\n            _3533 = own;\n        }\n        m = _3533;\n        end = _3486 + 1;\n        tries = _3486 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _3549 = _3424 > 1;\n        bool _3556;\n        if (_3549)\n        {\n            _3556 = _3443 > _2275_fa_shadow_split.x;\n        }\n        else\n        {\n            _3556 = _3549;\n        }\n        if (_3556)\n        {\n            m = 1;\n        }\n        bool _3560 = _3424 > 2;\n        bool _3567;\n        if (_3560)\n        {\n            _3567 = _3443 > _2275_fa_shadow_split.y;\n        }\n        else\n        {\n            _3567 = _3560;\n        }\n        if (_3567)\n        {\n            m = 2;\n        }\n        bool _3571 = _3424 > 3;\n        bool _3578;\n        if (_3571)\n        {\n            _3578 = _3443 > _2275_fa_shadow_split.z;\n        }\n        else\n        {\n            _3578 = _3571;\n        }\n        if (_3578)\n        {\n            m = 3;\n        }\n        int _3582 = min(_3424, 4);\n        end = _3582;\n        tries = _3582;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_3433)\n    {\n        pa = float4(dot(world, _2275_fa_vsm_ax.xyz), dot(world, _2275_fa_vsm_ay.xyz), dot(n, _2275_fa_vsm_ax.xyz), dot(n, _2275_fa_vsm_ay.xyz));\n        float _3618 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _3624 = sqrt(1.0f - (_3618 * _3618));\n        pb = float4(dot(world, _2275_fa_vsm_az.xyz), dot(n, _2275_fa_vsm_az.xyz), _3624, min(_3624 / max(_3618, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _3787;\n    float _3815;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_3433)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _3672 = fa_vsm_page_at(param_1, param_2);\n            float _3674 = _3672.w;\n            bool _3675 = _3674 >= 0.0f;\n            has = _3675;\n            none = (_3674 > (-1.5f)) && (!_3675);\n            if (_3675)\n            {\n                float4 param_3 = _3672;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _3695 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3695;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _3711 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3711;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _3468;\n            float param_25 = _2275_fa_shadow_cfg.w;\n            float _3745 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3745;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3754 = (v >= 0.0f) && (v < 1.0f);\n            bool _3765;\n            if (_3754)\n            {\n                _3765 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _3765 = _3754;\n            }\n            if (!_3765)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _3787 = end;\n            }\n            else\n            {\n                _3787 = m + 1;\n            }\n            m = _3787;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3433)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2275_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3815 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3815 = _2275_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _3834 = _2275_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _3815, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_3443 - (fa_shadow_split_at(param_28) - _3834)) / _3834, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_3433)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_3433)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _3883 = max(_2275_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2275_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_3443 - (_2275_fa_shadow_split.x - _3883)) / _3883, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _3904;\n        if ((found + 1) < _3424)\n        {\n            _3904 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3904 = 1.0f;\n        }\n        s = lerp(s, _3904, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4073 = _586_fa_ct_b.y > 0.5f;\n    bool _4079;\n    if (_4073)\n    {\n        _4079 = _586_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4079 = _4073;\n    }\n    if (_4079)\n    {\n        float _4093 = dot(_586_fa_ct_fwd.xyz, fa_world_pos) + _586_fa_ct_fwd.w;\n        float4 _4101 = float4(fa_world_pos, 1.0f);\n        float _4107 = dot(_586_fa_ct_vpw, _4101);\n        if (_4107 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4126 = float2(dot(_586_fa_ct_vpx, _4101), dot(_586_fa_ct_vpy, _4101)) / _4107.xx;\n            float _4131 = (_4126.x * 0.5f) + 0.5f;\n            float _4135;\n            if (_586_fa_ct_a.y > 0.5f)\n            {\n                _4135 = (_4126.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4135 = 0.5f - (_4126.y * 0.5f);\n            }\n            bool _4151 = _4131 >= 0.0f;\n            bool _4157;\n            if (_4151)\n            {\n                _4157 = _4131 < 1.0f;\n            }\n            else\n            {\n                _4157 = _4151;\n            }\n            bool _4163;\n            if (_4157)\n            {\n                _4163 = _4135 >= 0.0f;\n            }\n            else\n            {\n                _4163 = _4157;\n            }\n            bool _4169;\n            if (_4163)\n            {\n                _4169 = _4135 < 1.0f;\n            }\n            else\n            {\n                _4169 = _4163;\n            }\n            if (_4169)\n            {\n                float4 _4194 = fa_screen_tex.Load(int3(clamp(int2(float2(_4131, _4135) * _586_fa_ct_a.zw), int2(0, 0), int2(_586_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4197 = _4194.w > 0.5f;\n                bool _4213;\n                if (_4197)\n                {\n                    _4213 = abs(_4093 - _4194.x) <= (((0.00200000009499490261077880859375f * _4093) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4213 = _4197;\n                }\n                if (_4213)\n                {\n                    rt_hit = true;\n                    rt_vis = _4194.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4220 = !rt_hit;\n    bool _4227;\n    if (!_4220)\n    {\n        _4227 = _586_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4227 = _4220;\n    }\n    if (_4227)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4236 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4236;\n    }\n    if (rt_hit)\n    {\n        float _4243;\n        if (_586_fa_ct_b.z > 0.5f)\n        {\n            _4243 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4243 = rt_vis;\n        }\n        return _4243;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6316 = _586_fa_ct_a.x < 0.5f;\n    bool _6323;\n    if (!_6316)\n    {\n        _6323 = _2275_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6323 = _6316;\n    }\n    if (_6323)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2275_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6336 = fa_light_texel(param);\n    float _6337 = _6336.y;\n    float len = _6337;\n    if (_6337 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6347 = _586_fa_stereo_px.x > 0.0f;\n    bool _6355;\n    if (_6347)\n    {\n        _6355 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n    }\n    else\n    {\n        _6355 = _6347;\n    }\n    float4 _6356;\n    if (_6355)\n    {\n        _6356 = _586_fa_camera_pos_r;\n    }\n    else\n    {\n        _6356 = _586_fa_camera_pos;\n    }\n    float _6367 = length(world - _6356.xyz);\n    float _6376 = 1.0f - smoothstep(0.5f * _586_fa_ct_b.x, _586_fa_ct_b.x, _6367);\n    if (_6376 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6382 = len;\n    float _6385 = min(_6382, 0.89999997615814208984375f * dist);\n    len = _6385;\n    float _6390 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6367);\n    float _6395 = _6390 + (0.5f * _6385);\n    float3 _6401 = world + (gn * _6390);\n    float _6403 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6464;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6418 = (float(k) + _6403) * 0.083333335816860198974609375f;\n        float3 _6426 = _6401 + (l * (_6418 * len));\n        float4 _6432 = float4(_6426, 1.0f);\n        float _6437 = dot(_586_fa_ct_vpw, _6432);\n        if (_6437 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6455 = float2(dot(_586_fa_ct_vpx, _6432), dot(_586_fa_ct_vpy, _6432)) / _6437.xx;\n        float _6459 = _6455.x * 0.5f;\n        float _6460 = _6459 + 0.5f;\n        if (_586_fa_ct_a.y > 0.5f)\n        {\n            _6464 = (_6455.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6464 = 0.5f - (_6455.y * 0.5f);\n        }\n        bool _6480 = _6460 < 0.0f;\n        bool _6487;\n        if (!_6480)\n        {\n            _6487 = _6460 >= 1.0f;\n        }\n        else\n        {\n            _6487 = _6480;\n        }\n        bool _6494;\n        if (!_6487)\n        {\n            _6494 = _6464 < 0.0f;\n        }\n        else\n        {\n            _6494 = _6487;\n        }\n        bool _6501;\n        if (!_6494)\n        {\n            _6501 = _6464 >= 1.0f;\n        }\n        else\n        {\n            _6501 = _6494;\n        }\n        if (_6501)\n        {\n            break;\n        }\n        float4 _6525 = fa_screen_tex.Load(int3(clamp(int2(float2(_6460, _6464) * _586_fa_ct_a.zw), int2(0, 0), int2(_586_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6525.w < 0.5f)\n        {\n            continue;\n        }\n        float _6543 = (dot(_586_fa_ct_fwd.xyz, _6426) + _586_fa_ct_fwd.w) - _6525.x;\n        if ((_6543 > _6390) && (_6543 < _6395))\n        {\n            occ = max(occ, (1.0f - (_6418 * _6418)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6460, 0.5f - _6459), min(_6464, 1.0f - _6464))));\n        }\n    }\n    return 1.0f - (occ * _6376);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6673 = fa_baked_keep(param);\n    if (_6673 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9725 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9725;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6699 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9727 = _6699.color;\n    float _9728 = _6699.attenuation;\n    float _9729 = _6699.shadow;\n    bool _6702 = _6699.type == 0;\n    if (_6702 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6699.direction;\n        float _6713 = fa_shadow_factor(param_5, param_6);\n        _9729 = _6713;\n        _9727 *= _6713;\n    }\n    else\n    {\n        bool _6724 = _6699.type != 0;\n        bool _6730;\n        if (_6724)\n        {\n            _6730 = _9728 > 0.0f;\n        }\n        else\n        {\n            _6730 = _6724;\n        }\n        if (_6730)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6699.direction;\n            float _6749 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9729 = _6749;\n            _9727 *= _6749;\n        }\n    }\n    bool _6759 = _586_fa_ct_a.x > 0.5f;\n    bool _6765;\n    if (_6759)\n    {\n        _6765 = _9728 > 0.0f;\n    }\n    else\n    {\n        _6765 = _6759;\n    }\n    if (_6765)\n    {\n        float _6772;\n        if (_6702)\n        {\n            _6772 = 1000000000.0f;\n        }\n        else\n        {\n            _6772 = _6699._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6699.direction;\n        float param_18 = _6772;\n        float _6790 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9729 *= _6790;\n        _9727 *= _6790;\n    }\n    float _6803 = _9728;\n    float _6804 = _6803 * _6673;\n    _9728 = _6804;\n    float3 _6808 = _9727;\n    float3 _6809 = _6808 * _6673;\n    _9727 = _6809;\n    LightSample _9744 = { _6699.direction, _6809, _6804, _9729, _6699._distance, _6699.type };\n    return _9744;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2275_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if (_2275_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _3945 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3948;\n            if (_3945 == 0)\n            {\n                _3948 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _3956;\n                if (_3945 == 1)\n                {\n                    _3956 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _3964;\n                    if (_3945 == 2)\n                    {\n                        _3964 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _3972;\n                        if (_3945 == 3)\n                        {\n                            _3972 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _3982 = (_3945 == 4).xxx;\n                            _3972 = float3(_3982.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _3982.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _3982.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _3964 = _3972;\n                    }\n                    _3956 = _3964;\n                }\n                _3948 = _3956;\n            }\n            paint = lerp(_3948, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4004 = int(_2275_fa_shadow_cfg.x + 0.5f);\n    float _4014 = dot(world - _2275_fa_shadow_eye.xyz, _2275_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4017 = _4004 > 0;\n    bool _4026;\n    if (_4017)\n    {\n        int param = _4004 - 1;\n        _4026 = _4014 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4026 = _4017;\n    }\n    if (_4026)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4030 = _4004 > 1;\n        bool _4037;\n        if (_4030)\n        {\n            _4037 = _4014 > _2275_fa_shadow_split.x;\n        }\n        else\n        {\n            _4037 = _4030;\n        }\n        if (_4037)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4041 = _4004 > 2;\n        bool _4048;\n        if (_4041)\n        {\n            _4048 = _4014 > _2275_fa_shadow_split.y;\n        }\n        else\n        {\n            _4048 = _4041;\n        }\n        if (_4048)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4052 = _4004 > 3;\n        bool _4059;\n        if (_4052)\n        {\n            _4059 = _4014 > _2275_fa_shadow_split.z;\n        }\n        else\n        {\n            _4059 = _4052;\n        }\n        if (_4059)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6891 = int2(frag) & int2(3, 3);\n    int _6894 = _6891.x;\n    int _6897 = _6891.y;\n    int _6898 = _6897 & 1;\n    int _6911 = _6897 >> 1;\n    return (float((4 * ((2 * ((_6894 & 1) ^ _6898)) + _6898)) + ((2 * ((_6894 >> 1) ^ _6911)) + _6911)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6934 = _586_fa_retro.z > 0.5f;\n    if (_6934)\n    {\n        float3 param = c;\n        float3 _6939 = fa_linear_to_srgb(param);\n        c = _6939;\n    }\n    float _6944 = exp2(_586_fa_retro.x) - 1.0f;\n    float _6949;\n    if (_586_fa_retro.y > 0.5f)\n    {\n        float _6959;\n        if (gl_FragCoord.x >= _586_fa_stereo_px.x)\n        {\n            _6959 = _586_fa_stereo_px.x;\n        }\n        else\n        {\n            _6959 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6959, 0.0f);\n        _6949 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6949 = 0.5f;\n    }\n    c = floor((c * _6944) + _6949.xxx) / _6944.xxx;\n    if (_6934)\n    {\n        float3 param_2 = c;\n        float3 _6989 = fa_srgb_to_linear(param_2);\n        c = _6989;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9288 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9288 = -_9288;\n    }\n    float2 param = fa_uv;\n    float2 _8809 = fa_retro_uv(param);\n    bool _8816 = _586_fa_stereo_px.x > 0.0f;\n    bool _8824;\n    if (_8816)\n    {\n        _8824 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n    }\n    else\n    {\n        _8824 = _8816;\n    }\n    float4 _8825;\n    if (_8824)\n    {\n        _8825 = _586_fa_camera_pos_r;\n    }\n    else\n    {\n        _8825 = _586_fa_camera_pos;\n    }\n    float3 _8837 = normalize(_8825.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9301 = { fa_world_pos, _9288, fa_world_tangent, _8809, fa_vertex_color, _8837, gl_FrontFacing };\n    SurfaceInput param_2 = _9301;\n    Surface _8845 = fa_standard_surface(param_2);\n    float3 _9327 = _8845.albedo;\n    float _9328 = _8845.alpha;\n    float3 _9329 = _8845.normal;\n    float _9330 = _8845.metallic;\n    float _9331 = _8845.roughness;\n    float _9332 = _8845.occlusion;\n    float3 _9333 = _8845.emission;\n    float _9334 = _8845.clearcoat;\n    float _9335 = _8845.clearcoat_roughness;\n    float3 _9336 = _8845.sheen_color;\n    float _9337 = _8845.sheen_roughness;\n    float _9338 = _8845.anisotropy;\n    float _9339 = _8845.anisotropy_rotation;\n    float _9340 = _8845.specular;\n    float _9341 = _8845.ior;\n    float3 _9342 = _8845.specular_color;\n    float _9343 = _8845.transmission;\n    float _9344 = _8845.thickness;\n    float3 _9345 = _8845.attenuation_color;\n    float _9346 = _8845.attenuation_distance;\n    float _9347 = _8845.hair;\n    float _9348 = _8845.hair_shift;\n    float _9349 = _8845.hair_secondary_shift;\n    float3 _9350 = _8845.hair_secondary_color;\n    float _9351 = _8845.hair_wrap;\n    float2 _9352 = _8845.hair_flow;\n    SurfaceInput _9309 = { fa_world_pos, _9288, fa_world_tangent, _8809, fa_vertex_color, _8837, gl_FrontFacing };\n    SurfaceInput param_3 = _9309;\n    Surface param_4 = _8845;\n    surface(param_3, param_4);\n    _9327 = param_4.albedo;\n    _9328 = param_4.alpha;\n    _9329 = param_4.normal;\n    _9330 = param_4.metallic;\n    _9331 = param_4.roughness;\n    _9332 = param_4.occlusion;\n    _9333 = param_4.emission;\n    _9334 = param_4.clearcoat;\n    _9335 = param_4.clearcoat_roughness;\n    _9336 = param_4.sheen_color;\n    _9337 = param_4.sheen_roughness;\n    _9338 = param_4.anisotropy;\n    _9339 = param_4.anisotropy_rotation;\n    _9340 = param_4.specular;\n    _9341 = param_4.ior;\n    _9342 = param_4.specular_color;\n    _9343 = param_4.transmission;\n    _9344 = param_4.thickness;\n    _9345 = param_4.attenuation_color;\n    _9346 = param_4.attenuation_distance;\n    _9347 = param_4.hair;\n    _9348 = param_4.hair_shift;\n    _9349 = param_4.hair_secondary_shift;\n    _9350 = param_4.hair_secondary_color;\n    _9351 = param_4.hair_wrap;\n    _9352 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9288;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9327 = param_7;\n    _9329 = param_8;\n    if (_586_fa_emissive.w < 0.5f)\n    {\n        Surface _9458 = { _9327, _9328, _9329, _9330, _9331, _9332, _9333, _9334, _9335, _9336, _9337, _9338, _9339, _9340, _9341, _9342, _9343, _9344, _9345, _9346, _9347, _9348, _9349, _9350, _9351, _9352 };\n        Surface param_9 = _9458;\n        float3 param_10 = _9288;\n        fa_apply_weather(param_9, param_10);\n        _9327 = param_9.albedo;\n        _9328 = param_9.alpha;\n        _9329 = param_9.normal;\n        _9330 = param_9.metallic;\n        _9331 = param_9.roughness;\n        _9332 = param_9.occlusion;\n        _9333 = param_9.emission;\n        _9334 = param_9.clearcoat;\n        _9335 = param_9.clearcoat_roughness;\n        _9336 = param_9.sheen_color;\n        _9337 = param_9.sheen_roughness;\n        _9338 = param_9.anisotropy;\n        _9339 = param_9.anisotropy_rotation;\n        _9340 = param_9.specular;\n        _9341 = param_9.ior;\n        _9342 = param_9.specular_color;\n        _9343 = param_9.transmission;\n        _9344 = param_9.thickness;\n        _9345 = param_9.attenuation_color;\n        _9346 = param_9.attenuation_distance;\n        _9347 = param_9.hair;\n        _9348 = param_9.hair_shift;\n        _9349 = param_9.hair_secondary_shift;\n        _9350 = param_9.hair_secondary_color;\n        _9351 = param_9.hair_wrap;\n        _9352 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_586_fa_emissive.w > 0.5f)\n    {\n        result = _9327;\n    }\n    else\n    {\n        float3 _8896 = _9329;\n        float3 _8897 = normalize(_8896);\n        _9329 = _8897;\n        float3 param_11 = _8897;\n        SurfaceInput _9317 = { fa_world_pos, _9288, fa_world_tangent, _8809, fa_vertex_color, _8837, gl_FrontFacing };\n        SurfaceInput param_12 = _9317;\n        Surface _9511 = { _9327, _9328, _9329, _9330, _9331, _9332, _9333, _9334, _9335, _9336, _9337, _9338, _9339, _9340, _9341, _9342, _9343, _9344, _9345, _9346, _9347, _9348, _9349, _9350, _9351, _9352 };\n        Surface param_13 = _9511;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _8916 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8916; ln++)\n        {\n            int param_15 = ln;\n            int _8929 = fa_cl_light(param_15);\n            int param_16 = _8929;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _8929;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _9288;\n            LightSample _8945 = fa_light_shadowed(param_17, param_18, param_19);\n            SurfaceInput _9325 = { fa_world_pos, _9288, fa_world_tangent, _8809, fa_vertex_color, _8837, gl_FrontFacing };\n            SurfaceInput param_20 = _9325;\n            Surface _9538 = { _9327, _9328, _9329, _9330, _9331, _9332, _9333, _9334, _9335, _9336, _9337, _9338, _9339, _9340, _9341, _9342, _9343, _9344, _9345, _9346, _9347, _9348, _9349, _9350, _9351, _9352 };\n            Surface param_21 = _9538;\n            LightSample param_22 = _8945;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8960 = result;\n    float3 _8961 = _8960 + _9333;\n    result = _8961;\n    float3 param_23 = _8961;\n    float3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _8970 = _586_fa_fog.w > 0.0f;\n    bool _8977;\n    if (!_8970)\n    {\n        _8977 = _586_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _8977 = _8970;\n    }\n    if (_8977)\n    {\n        bool _8993;\n        if (_8816)\n        {\n            _8993 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n        }\n        else\n        {\n            _8993 = _8816;\n        }\n        float4 _8994;\n        if (_8993)\n        {\n            _8994 = _586_fa_camera_pos_r;\n        }\n        else\n        {\n            _8994 = _586_fa_camera_pos;\n        }\n        float3 _9004 = fa_world_pos - _8994.xyz;\n        float _9010 = dot(_9004, _586_fa_fog_c.xyz);\n        bool _9014 = _586_fa_fog_c.w > 0.5f;\n        float _9015;\n        if (_9014)\n        {\n            _9015 = _9010;\n        }\n        else\n        {\n            _9015 = length(_9004);\n        }\n        float _9027 = _9015 - _586_fa_fog_b.x;\n        if (_9027 > 0.0f)\n        {\n            float _9036 = _586_fa_fog.w * _9027;\n            float tau = _9036 * _9036;\n            if (_586_fa_fog_b.y > 0.0f)\n            {\n                float _9052;\n                if (_9014)\n                {\n                    _9052 = fa_world_pos.y - (_586_fa_fog_c.y * _9010);\n                }\n                else\n                {\n                    bool _9072;\n                    if (_8816)\n                    {\n                        _9072 = gl_FragCoord.x >= _586_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9072 = _8816;\n                    }\n                    float4 _9073;\n                    if (_9072)\n                    {\n                        _9073 = _586_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9073 = _586_fa_camera_pos;\n                    }\n                    _9052 = _9073.y;\n                }\n                float _9092 = lerp(_9052, fa_world_pos.y, clamp(_586_fa_fog_b.x / _9015, 0.0f, 1.0f));\n                float _9096 = fa_world_pos.y - _9092;\n                float _9101 = _9092 - _586_fa_fog_b.z;\n                float _9106 = fa_world_pos.y - _586_fa_fog_b.z;\n                bool _9109 = _9101 <= 0.0f;\n                bool _9110 = !_9109;\n                bool _9116;\n                if (_9110)\n                {\n                    _9116 = _586_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9116 = _9109;\n                }\n                float _9117;\n                if (_9116)\n                {\n                    _9117 = _586_fa_fog_b.y;\n                }\n                else\n                {\n                    _9117 = _586_fa_fog_b.y * exp(-min(_586_fa_fog_b.w * _9101, 80.0f));\n                }\n                bool _9144;\n                if (_9110)\n                {\n                    _9144 = _586_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9144 = _9109;\n                }\n                float _9145;\n                if (_9144)\n                {\n                    _9145 = _586_fa_fog_b.y * _9101;\n                }\n                else\n                {\n                    _9145 = (_586_fa_fog_b.y * (1.0f - exp(-min(_586_fa_fog_b.w * _9101, 80.0f)))) / _586_fa_fog_b.w;\n                }\n                bool _9170 = _9106 <= 0.0f;\n                bool _9177;\n                if (!_9170)\n                {\n                    _9177 = _586_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9177 = _9170;\n                }\n                float _9178;\n                if (_9177)\n                {\n                    _9178 = _586_fa_fog_b.y * _9106;\n                }\n                else\n                {\n                    _9178 = (_586_fa_fog_b.y * (1.0f - exp(-min(_586_fa_fog_b.w * _9106, 80.0f)))) / _586_fa_fog_b.w;\n                }\n                float _9205;\n                if (abs(_9096) < 0.001000000047497451305389404296875f)\n                {\n                    _9205 = _9117;\n                }\n                else\n                {\n                    _9205 = (_9178 - _9145) / _9096;\n                }\n                tau += (_9027 * max(_9205, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_586_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9015 - _586_fa_retro_b.x) / max(_586_fa_retro_b.y - _586_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _586_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_586_fa_retro.x > 0.0f)\n    {\n        float3 param_25 = result;\n        float3 _9275 = fa_retro_depth(param_25);\n        result = _9275;\n    }\n    fa_frag_color = float4(result, _9328);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_586",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2275",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_586",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2275",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_586",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2275",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_586",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2275",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _632 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _632;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0f);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_639 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    float4 _274 = (_1020 * _199_fa_base_color) * i.vertex_color;\n    float3 _963 = i.world_normal;\n    float2 _986 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = _199_fa_layers_a.x;\n    float _969 = _199_fa_layers_a.y;\n    float _972 = _199_fa_layers_a.z;\n    float _971 = _199_fa_layers_b.w;\n    float _974 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    Surface _1013 = { _274.xyz, _274.w, _963, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _968, _969, _199_fa_layers_b.xyz, _971, _972, _199_fa_layers_a.w, _974, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _986 };\n    return _1013;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _834 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _847 = { fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _847;\n    SurfaceInput _855 = { fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _855;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
