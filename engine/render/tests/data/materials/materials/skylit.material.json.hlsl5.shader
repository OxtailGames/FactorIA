{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4846[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _549_fa_camera_pos : packoffset(c0);\n    float4 _549_fa_ambient : packoffset(c1);\n    float4 _549_fa_base_color : packoffset(c2);\n    float4 _549_fa_emissive : packoffset(c3);\n    float4 _549_fa_model_emissive : packoffset(c4);\n    float4 _549_fa_pbr : packoffset(c5);\n    float4 _549_fa_maps : packoffset(c6);\n    float4 _549_fa_fog : packoffset(c7);\n    float4 _549_fa_fog_b : packoffset(c8);\n    float4 _549_fa_fog_c : packoffset(c9);\n    float4 _549_fa_counts : packoffset(c10);\n    float4 _549_fa_env_sky : packoffset(c11);\n    float4 _549_fa_env_horizon : packoffset(c12);\n    float4 _549_fa_time : packoffset(c13);\n    float4 _549_fa_cl_vpx : packoffset(c14);\n    float4 _549_fa_cl_vpy : packoffset(c15);\n    float4 _549_fa_cl_vpw : packoffset(c16);\n    float4 _549_fa_cl_fwd : packoffset(c17);\n    float4 _549_fa_cl_grid : packoffset(c18);\n    float4 _549_fa_cl_info : packoffset(c19);\n    float4 _549_fa_layers_a : packoffset(c20);\n    float4 _549_fa_layers_b : packoffset(c21);\n    float4 _549_fa_layers_c : packoffset(c22);\n    float4 _549_fa_layers_d : packoffset(c23);\n    float4 _549_fa_ct_a : packoffset(c24);\n    float4 _549_fa_ct_b : packoffset(c25);\n    float4 _549_fa_ct_vpx : packoffset(c26);\n    float4 _549_fa_ct_vpy : packoffset(c27);\n    float4 _549_fa_ct_vpw : packoffset(c28);\n    float4 _549_fa_ct_fwd : packoffset(c29);\n    float4 _549_fa_tr_a : packoffset(c30);\n    float4 _549_fa_tr_b : packoffset(c31);\n    float4 _549_fa_probe_sh[9] : packoffset(c32);\n    float4 _549_fa_atlas : packoffset(c41);\n    float4 _549_fa_rpa_tile : packoffset(c42);\n    float4 _549_fa_rpa_pos : packoffset(c43);\n    float4 _549_fa_rpa_bx : packoffset(c44);\n    float4 _549_fa_rpa_by : packoffset(c45);\n    float4 _549_fa_rpa_bz : packoffset(c46);\n    float4 _549_fa_rpb_tile : packoffset(c47);\n    float4 _549_fa_rpb_pos : packoffset(c48);\n    float4 _549_fa_rpb_bx : packoffset(c49);\n    float4 _549_fa_rpb_by : packoffset(c50);\n    float4 _549_fa_rpb_bz : packoffset(c51);\n    float4 _549_fa_gi : packoffset(c52);\n    float4 _549_fa_gi_px : packoffset(c53);\n    float4 _549_fa_retro : packoffset(c54);\n    float4 _549_fa_retro_b : packoffset(c55);\n    float4 _549_fa_layers_e : packoffset(c56);\n    float4 _549_fa_layers_f : packoffset(c57);\n    float4 _549_fa_leaf_a : packoffset(c58);\n    float4 _549_fa_leaf_b : packoffset(c59);\n    float4 _549_fa_weather : packoffset(c60);\n    float4 _549_fa_weather2 : packoffset(c61);\n    float4 _549_fa_weather3 : packoffset(c62);\n    float4 _549_fa_weather4 : packoffset(c63);\n    float4 _549_fa_camera_pos_r : packoffset(c64);\n    float4 _549_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2236_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2236_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2236_fa_shadow_info[4] : packoffset(c20);\n    float4 _2236_fa_shadow_split : packoffset(c24);\n    float4 _2236_fa_shadow_cfg : packoffset(c25);\n    float4 _2236_fa_shadow_bias : packoffset(c26);\n    float4 _2236_fa_shadow_eye : packoffset(c27);\n    float4 _2236_fa_shadow_fwd : packoffset(c28);\n    float4 _2236_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6086;\n    if (_549_fa_retro_b.z > 0.5f)\n    {\n        _6086 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6086 = uv;\n    }\n    return _6086;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1500 = _549_fa_cl_info.x < 0.0f;\n    bool _1507;\n    if (!_1500)\n    {\n        _1507 = _549_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1507 = _1500;\n    }\n    bool _1515;\n    if (!_1507)\n    {\n        _1515 = _549_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1515 = _1507;\n    }\n    bool _1522;\n    if (!_1515)\n    {\n        _1522 = _549_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1522 = _1515;\n    }\n    bool _1529;\n    if (!_1522)\n    {\n        _1529 = _549_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1529 = _1522;\n    }\n    if (_1529)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1539 = float4(world_pos, 1.0f);\n    float _1545 = dot(_549_fa_cl_vpw, _1539);\n    if (!(_1545 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1567 = float2(dot(_549_fa_cl_vpx, _1539), dot(_549_fa_cl_vpy, _1539)) / _1545.xx;\n    int _1571 = int(_549_fa_cl_grid.x);\n    int _1575 = int(_549_fa_cl_grid.y);\n    int param = (int(_549_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_549_fa_cl_fwd.xyz, world_pos) + _549_fa_cl_fwd.w, _549_fa_cl_grid.w) / _549_fa_cl_grid.w) * _549_fa_cl_grid.z)), 0, int(_549_fa_cl_info.y) - 1) * _1575) + clamp(int(floor(((_1567.y * 0.5f) + 0.5f) * _549_fa_cl_grid.y)), 0, _1575 - 1)) * _1571)) + clamp(int(floor(((_1567.x * 0.5f) + 0.5f) * _549_fa_cl_grid.x)), 0, _1571 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1651 = fa_cluster_texel(param);\n    return int2(int(_1651.x), int(_1651.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5829 = dot(_549_fa_ct_fwd.xyz, world_pos) + _549_fa_ct_fwd.w;\n    float _5832 = fwidth(_5829);\n    bool _5835 = _549_fa_ct_b.y > 0.5f;\n    bool _5842;\n    if (!_5835)\n    {\n        _5842 = _549_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5842 = _5835;\n    }\n    if (_5842)\n    {\n        fa_rt_slope = min(1.5f * _5832, 0.100000001490116119384765625f * _5829);\n    }\n    fa_cl_ndir = int(_549_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5858 = fa_cluster_lookup(param);\n    fa_cl_slot = _5858.x;\n    fa_cl_local = _5858.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6070 = fa_linear_to_srgb(param);\n        c = _6070;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6078 = fa_srgb_to_linear(param_1);\n            c = _6078;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _432;\n    if (i.front_facing)\n    {\n        _432 = i.world_normal;\n    }\n    else\n    {\n        _432 = -i.world_normal;\n    }\n    float3 _456 = normalize(i.world_tangent.xyz - (_432 * dot(_432, i.world_tangent.xyz)));\n    float3 _483 = normalize(((_456 * m.x) + ((cross(_432, _456) * i.world_tangent.w) * m.y)) + (_432 * m.z));\n    float3 _486;\n    if (i.front_facing)\n    {\n        _486 = _483;\n    }\n    else\n    {\n        _486 = -_483;\n    }\n    return _486;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _549_fa_env_horizon.w);\n    float param = _549_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6232 = fa_tex_fix(param_2, param_3);\n    float4 _9205 = base_t;\n    _9205.x = _6232.x;\n    _9205.y = _6232.y;\n    _9205.z = _6232.z;\n    base_t = _9205;\n    float4 _6246 = (_9205 * _549_fa_base_color) * i.vertex_color;\n    float3 _8966 = i.world_normal;\n    float2 _8989 = 0.0f.xx;\n    if (_549_fa_maps.z > 0.5f)\n    {\n        float param_4 = _549_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _549_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6282 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6282 * 2.0f) - 1.0f.xxx;\n        bool _6289 = _549_fa_layers_f.w > 0.5f;\n        bool _6296;\n        if (_6289)\n        {\n            _6296 = _549_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6296 = _6289;\n        }\n        if (_6296)\n        {\n            _8989 = m.xy;\n        }\n        else\n        {\n            float3 _6305 = m;\n            float2 _6307 = _6305.xy * _549_fa_maps.x;\n            float3 _9213 = _6305;\n            _9213.x = _6307.x;\n            _9213.y = _6307.y;\n            m = _9213;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9213;\n            _8966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _549_fa_env_horizon.w);\n    float param_10 = _549_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6337 = fa_tex_fix(param_12, param_13);\n    float4 _9216 = mrt;\n    _9216.x = _6337.x;\n    _9216.y = _6337.y;\n    _9216.z = _6337.z;\n    mrt = _9216;\n    float4 _6367 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _549_fa_env_horizon.w);\n    float param_14 = _549_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6367.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6378 = fa_tex_fix(param_16, param_17);\n    float param_18 = _549_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _549_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6410 = fa_tex_fix(param_20, param_21);\n    float _8971 = _549_fa_layers_a.x;\n    float _8972 = _549_fa_layers_a.y;\n    float _8975 = _549_fa_layers_a.z;\n    float _8974 = _549_fa_layers_b.w;\n    float _8977 = _549_fa_layers_c.x;\n    if (_549_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_549_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _8971 *= _6378.y;\n            _8972 *= _6378.z;\n            _8974 *= _6367.w;\n        }\n        if (_549_fa_layers_c.z > 1.5f)\n        {\n            _8975 *= mrt.x;\n            _8977 *= mrt.w;\n        }\n    }\n    Surface _9016 = { _6246.xyz, _6246.w, _8966, clamp(_549_fa_pbr.x * _6337.z, 0.0f, 1.0f), clamp(_549_fa_pbr.y * _6337.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_549_fa_maps.y * (_6378.x - 1.0f)), _549_fa_emissive.xyz + (_549_fa_model_emissive.xyz * _6410), _8971, _8972, _549_fa_layers_b.xyz, _8974, _8975, _549_fa_layers_a.w, _8977, _549_fa_layers_c.y, _549_fa_layers_d.xyz, _549_fa_tr_a.x, _549_fa_tr_a.y, _549_fa_tr_b.xyz, _549_fa_tr_a.z, _549_fa_layers_e.x, _549_fa_layers_e.y, _549_fa_layers_e.z, _549_fa_layers_f.xyz, _549_fa_layers_e.w, _8989 };\n    return _9016;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1731 = rect.zw - rect.xy;\n    float2 _1735 = _1731 * atlas;\n    float2 _1739 = ddx * _1735;\n    float2 _1743 = ddy * _1735;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1731), clamp(0.5f * log2(max(max(dot(_1739, _1739), dot(_1743, _1743)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1776 = _549_fa_counts.y < 0.5f;\n    bool _1783;\n    if (!_1776)\n    {\n        _1783 = _549_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1783 = _1776;\n    }\n    if (_1783)\n    {\n        return;\n    }\n    float3 _1789 = ddx(world_pos);\n    float3 _1792 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1796 = fa_cluster_texel(param);\n    int _1800 = int(_1796.w);\n    if (_1800 < 1)\n    {\n        return;\n    }\n    int _1810 = int(_549_fa_counts.y + 0.5f);\n    int param_1 = _1810;\n    float4 _1814 = fa_light_texel(param_1);\n    float2 _1817 = _1814.yz;\n    int _1821 = int(_1814.w);\n    int param_2 = _1810 + 1;\n    float4 _1826 = fa_light_texel(param_2);\n    float _1827 = _1826.x;\n    int _1833 = int(_549_fa_counts.w + 0.5f) - 1;\n    int _1837 = int(_1796.z);\n    float3 _2102;\n    for (int k = 0; k < _1800; k++)\n    {\n        int _1850 = _1837 + k;\n        int param_3 = _1821 + (_1850 >> 2);\n        int _1867 = (_1810 + 2) + (int(fa_light_texel(param_3)[_1850 & 3]) * 7);\n        int param_4 = _1867 + 6;\n        float4 _1872 = fa_light_texel(param_4);\n        if (((int(_1872.w + 0.5f) >> _1833) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1867;\n        float4 _1887 = fa_light_texel(param_5);\n        int param_6 = _1867 + 1;\n        float4 _1892 = fa_light_texel(param_6);\n        int param_7 = _1867 + 2;\n        float4 _1897 = fa_light_texel(param_7);\n        float3 _1900 = _1887.xyz;\n        float _1905 = dot(_1900, world_pos) + _1887.w;\n        float3 _1907 = _1892.xyz;\n        float _1912 = dot(_1907, world_pos) + _1892.w;\n        float3 _1914 = _1897.xyz;\n        float _1919 = dot(_1914, world_pos) + _1897.w;\n        bool _1924 = abs(_1905) > 0.5f;\n        bool _1932;\n        if (!_1924)\n        {\n            _1932 = abs(_1912) > 0.5f;\n        }\n        else\n        {\n            _1932 = _1924;\n        }\n        bool _1940;\n        if (!_1932)\n        {\n            _1940 = abs(_1919) > 0.5f;\n        }\n        else\n        {\n            _1940 = _1932;\n        }\n        if (_1940)\n        {\n            continue;\n        }\n        float _1955 = clamp(dot(geo_normal, normalize(_1914)) * _1872.z, 0.0f, 1.0f);\n        if (_1955 <= 0.0f)\n        {\n            continue;\n        }\n        float _1975 = (clamp((0.5f - abs(_1919)) * 10.0f, 0.0f, 1.0f) * _1955) * _1872.x;\n        float2 _1983 = float2(_1905 + 0.5f, 0.5f - _1912);\n        float2 _1993 = float2(dot(_1900, _1789), dot(_1907, _1789));\n        float2 _2003 = float2(dot(_1900, _1792), dot(_1907, _1792));\n        int param_8 = _1867 + 5;\n        float4 _2008 = fa_light_texel(param_8);\n        int param_9 = _1867 + 3;\n        float4 _2013 = fa_light_texel(param_9);\n        int param_10 = _1867 + 4;\n        float4 _2018 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2008.xyz;\n        bool _2028 = _2013.z > _2013.x;\n        if (_2028)\n        {\n            float4 param_11 = _2013;\n            float2 param_12 = _1983;\n            float2 param_13 = _1817;\n            float2 param_14 = _1993;\n            float2 param_15 = _2003;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1827 > 0.5f) && (_1827 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2054 = fa_dc_to_linear(param_16);\n                float4 _9067 = tx;\n                _9067.x = _2054.x;\n                _9067.y = _2054.y;\n                _9067.z = _2054.z;\n                tx = _9067;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1975 * tex_a) * _2008.w, 0.0f, 1.0f).xxx);\n        if (_2018.z > _2018.x)\n        {\n            float4 param_17 = _2018;\n            float2 param_18 = _1983;\n            float2 param_19 = _1817;\n            float2 param_20 = _1993;\n            float2 param_21 = _2003;\n            float4 _2098 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1827 > 1.5f)\n            {\n                float3 param_22 = _2098.xyz;\n                float3 _2108 = fa_dc_to_srgb(param_22);\n                _2102 = _2108;\n            }\n            else\n            {\n                _2102 = _2098.xyz;\n            }\n            float3 _2117 = (_2102 * 2.0f) - 1.0f.xxx;\n            float2 _2122 = _2117.xy * _1872.y;\n            float3 _2144 = (normalize(_1900) * _2122.x) + (normalize(_1907) * _2122.y);\n            float3 _2147 = normalize(normal);\n            normal = normalize(lerp(_2147, normalize((_2147 * max(_2117.z, 0.0500000007450580596923828125f)) + (_2144 - (_2147 * dot(_2147, _2144)))), clamp(_1975 * (_2028 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _6741 = ix < org.x;\n    bool _6750;\n    if (!_6741)\n    {\n        _6750 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6750 = _6741;\n    }\n    bool _6758;\n    if (!_6750)\n    {\n        _6758 = iz < org.y;\n    }\n    else\n    {\n        _6758 = _6750;\n    }\n    bool _6767;\n    if (!_6758)\n    {\n        _6767 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6767 = _6758;\n    }\n    if (_6767)\n    {\n        return 0.0f;\n    }\n    int _6777 = ((ix & 31) * 32) + (iz & 31);\n    int _6782 = base + (_6777 >> 2);\n    float4 _6793 = fa_light_tex.Load(int3(int2(_6782 & 1023, _6782 >> 10), 0));\n    int _6796 = _6777 & 3;\n    float _6800;\n    if (_6796 == 0)\n    {\n        _6800 = _6793.x;\n    }\n    else\n    {\n        float _6808;\n        if (_6796 == 1)\n        {\n            _6808 = _6793.y;\n        }\n        else\n        {\n            float _6816;\n            if (_6796 == 2)\n            {\n                _6816 = _6793.z;\n            }\n            else\n            {\n                _6816 = _6793.w;\n            }\n            _6808 = _6816;\n        }\n        _6800 = _6808;\n    }\n    return float(y < (_6800 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_549_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _6846 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _6851 = _6846.xz - 0.5f.xx;\n    float2 _6854 = floor(_6851);\n    float2 _6858 = _6851 - _6854;\n    int _6862 = int(_6854.x);\n    int _6866 = int(_6854.y);\n    int _6870 = int(_549_fa_weather3.x);\n    int2 _6878 = int2(int(_549_fa_weather3.y), int(_549_fa_weather3.z));\n    int param = _6862;\n    int param_1 = _6866;\n    float _6886 = _6846.y;\n    float param_2 = _6886;\n    int param_3 = _6870;\n    int2 param_4 = _6878;\n    int _6894 = _6862 + 1;\n    int param_5 = _6894;\n    int param_6 = _6866;\n    float param_7 = _6886;\n    int param_8 = _6870;\n    int2 param_9 = _6878;\n    int _6908 = _6866 + 1;\n    int param_10 = _6862;\n    int param_11 = _6908;\n    float param_12 = _6886;\n    int param_13 = _6870;\n    int2 param_14 = _6878;\n    int param_15 = _6894;\n    int param_16 = _6908;\n    float param_17 = _6886;\n    int param_18 = _6870;\n    int2 param_19 = _6878;\n    float _6938 = _6858.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _6938), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _6938), _6858.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _549_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6528 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6538 = _6528 + dot(_6528, _6528.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6538.x + _6538.y) * _6538.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6552 = floor(p);\n    float2 _6555 = frac(p);\n    float2 _6563 = (_6555 * _6555) * (3.0f.xx - (_6555 * 2.0f));\n    float2 _6568 = mod(_6552, period.xx);\n    float2 _6575 = mod(_6552 + 1.0f.xx, period.xx);\n    float2 param = _6568;\n    float2 param_1 = float2(_6575.x, _6568.y);\n    float _6587 = _6563.x;\n    float2 param_2 = float2(_6568.x, _6575.y);\n    float2 param_3 = _6575;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6587), lerp(fa_hash21(param_2), fa_hash21(param_3), _6587), _6563.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6630 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6630 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6638 = xz * 3.0f;\n    float2 _6644 = mod(floor(_6638), 3840.0f.xx);\n    float2 param = _6644 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6662 = frac(_6638) - 0.5f.xx;\n    float2 param_1 = _6644 + 3.0f.xx;\n    float2 param_2 = _6644 + 29.0f.xx;\n    float2 _6680 = _6662 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6644 + 17.0f.xx;\n    float _6692 = frac((_549_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6695 = length(_6680);\n    float _6700 = _6695 - (_6692 * 0.3499999940395355224609375f);\n    return (_6680 / max(_6695, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6700 * 70.0f) * (((1.0f - _6692) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6700)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6662.x), abs(_6662.y))))) * _6630);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _6954 = clamp(_549_fa_weather.x, 0.0f, 1.0f);\n    float wet = _6954;\n    float _6958 = clamp(_549_fa_weather.y, 0.0f, 1.0f);\n    float snow = _6958;\n    float _6962 = clamp(_549_fa_weather.w, 0.0f, 1.0f);\n    float pud = _6962;\n    if (((_6954 <= 0.0f) && (_6958 <= 0.0f)) && (_6962 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6980 = 1.0f - fa_shelter(param);\n    float _6982 = wet;\n    float _6983 = _6982 * _6980;\n    wet = _6983;\n    float _6985 = snow;\n    float _6986 = _6985 * _6980;\n    snow = _6986;\n    float _6988 = pud;\n    float _6989 = _6988 * _6980;\n    pud = _6989;\n    if (((_6983 <= 0.0f) && (_6986 <= 0.0f)) && (_6989 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7004 = s.normal;\n    float _7008 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7004).y);\n    float _7011 = s.metallic;\n    float _7013 = 1.0f - clamp(_7011, 0.0f, 1.0f);\n    float _7017 = 1.0f - _7008;\n    float _7018 = wet * _7017;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7018) * _7013));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7018);\n    float _7041 = (0.300000011920928955078125f * _7018) * _7013;\n    if (_7041 > s.clearcoat)\n    {\n        s.clearcoat = _7041;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7054;\n    if (pud > 0.0f)\n    {\n        _7054 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7054 = 0.0f;\n    }\n    if (_7054 > 0.0f)\n    {\n        float2 _7072 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7072 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7072 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7106 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7054) * _7017;\n        if (_7106 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7106.xxx);\n            float _7121 = clamp(_549_fa_weather2.x, 0.0f, 1.0f);\n            if (_7121 > 0.0f)\n            {\n                float2 param_5 = _7072;\n                float param_6 = _7121;\n                float param_7 = fa_footprint;\n                float2 _7133 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7133.x, 0.0f, _7133.y) * _7106);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7106));\n            s.metallic *= (1.0f - _7106);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7106);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7106);\n            s.clearcoat = max(s.clearcoat, _7106);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_549_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7008 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7017;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7008);\n    s.clearcoat *= _7017;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3985_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3985_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_549_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3926 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3926;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_549_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4582 = (1.0f - _549_fa_rpa_tile.w) - _549_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4587 = _549_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4582 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4587)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _549_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4582;\n            }\n        }\n        else\n        {\n            amb = _549_fa_ambient.xyz * _4582;\n        }\n    }\n    bool _4638 = _549_fa_rpa_tile.w > 0.0f;\n    if (_4638)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _549_fa_rpa_tile.xy;\n            float param_4 = _549_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _549_fa_rpa_tile.w);\n        }\n    }\n    bool _4669 = _549_fa_rpb_tile.w > 0.0f;\n    if (_4669)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _549_fa_rpb_tile.xy;\n            float param_7 = _549_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _549_fa_rpb_tile.w);\n        }\n    }\n    if ((_4587 || _4638) || _4669)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3946 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3949 = _3946.x;\n    float _3951 = _3946.z;\n    float2 e = float2(_3949, _3951);\n    if (_3946.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3951)) * ((_3949 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3949)) * ((_3951 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _7223 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _7228 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _7233 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _7238 = fa_light_texel(param_3);\n    bool _7241 = _7238.z < 0.5f;\n    bool _7249;\n    if (!_7241)\n    {\n        _7249 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _7249 = _7241;\n    }\n    if (_7249)\n    {\n        return 0.0f.xxx;\n    }\n    float _7256 = max(_7223.w, 9.9999997473787516355514526367188e-05f);\n    float3 _7259 = _7228.xyz;\n    float3 _7263 = _7223.xyz;\n    float3 _7267 = (fa_world_pos - _7263) / _7256.xxx;\n    float3 _7276 = min(_7267 + 0.5f.xxx, (_7259 - 0.5f.xxx) - _7267);\n    float _7285 = min(_7276.x, min(_7276.y, _7276.z));\n    if (!(_7285 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7300 = _7259 - 1.0f.xxx;\n    float3 _7301 = clamp(_7267, 0.0f.xxx, _7300);\n    float3 _7309 = min(floor(_7301), max(_7259 - 2.0f.xxx, 0.0f.xxx));\n    float3 _7313 = _7301 - _7309;\n    float3 _7324 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _7256));\n    int _7329 = int(_7233.y + 0.5f);\n    float _7334 = 0.3257350027561187744140625f * n.y;\n    float _7338 = 0.3257350027561187744140625f * n.z;\n    float _7342 = 0.3257350027561187744140625f * n.x;\n    float _7349 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _7356 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _7365 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _7372 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _7385 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _7392 = 8 + int(_7238.w);\n    float _7419;\n    float _7432;\n    float _7446;\n    for (int k = 0; k < _7392; k++)\n    {\n        float _7405 = float(k & 1);\n        float _7409 = float((k >> 1) & 1);\n        float _7413 = float((k >> 2) & 1);\n        if (_7405 > 0.5f)\n        {\n            _7419 = _7313.x;\n        }\n        else\n        {\n            _7419 = 1.0f - _7313.x;\n        }\n        if (_7409 > 0.5f)\n        {\n            _7432 = _7313.y;\n        }\n        else\n        {\n            _7432 = 1.0f - _7313.y;\n        }\n        if (_7413 > 0.5f)\n        {\n            _7446 = _7313.z;\n        }\n        else\n        {\n            _7446 = 1.0f - _7313.z;\n        }\n        float _7456 = (_7419 * _7432) * _7446;\n        if (!(_7456 > 0.0f))\n        {\n            continue;\n        }\n        float3 _7469 = min(_7309 + float3(_7405, _7409, _7413), _7300);\n        int _7489 = int(((_7233.x + _7469.x) + (_7228.x * (_7469.y + (_7228.y * _7469.z)))) + 0.5f);\n        float2 _7504 = float2(float(_7489 % _7329) * 10.0f, 1024.0f + (float(_7489 / _7329) * 11.0f));\n        float2 param_4 = _7504 + float2(9.5f, 10.5f);\n        float4 _7512 = fa_gi_fetch(param_4);\n        bool _7515 = _7512.y < 0.5f;\n        bool _7524;\n        if (!_7515)\n        {\n            _7524 = _7512.x > _7238.y;\n        }\n        else\n        {\n            _7524 = _7515;\n        }\n        if (_7524)\n        {\n            continue;\n        }\n        float3 _7536 = _7324 - (_7263 + (_7469 * _7256));\n        float _7539 = length(_7536);\n        float3 _7545 = _7536 / max(_7539, 9.9999997473787516355514526367188e-05f).xxx;\n        float _7555 = max(9.9999997473787516355514526367188e-05f, (dot(-_7545, n) + 1.0f) * 0.5f);\n        float w = _7456 * (_7555 * _7555);\n        float3 param_5 = _7545;\n        float2 param_6 = (_7504 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _7574 = fa_gi_fetch(param_6);\n        float _7581 = _7539 / max(_7233.z, 9.9999997473787516355514526367188e-05f);\n        float _7584 = _7574.x;\n        if (_7581 > _7584)\n        {\n            float _7597 = max(_7574.y - (_7584 * _7584), 0.0f);\n            float _7602 = _7581 - _7584;\n            float _7611 = _7597 / max(_7597 + (_7602 * _7602), 9.9999999600419720025001879548654e-13f);\n            w *= ((_7611 * _7611) * _7611);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _7504 + float2(0.5f, 10.5f);\n        float2 param_8 = _7504 + float2(1.5f, 10.5f);\n        float2 param_9 = _7504 + float2(2.5f, 10.5f);\n        float2 param_10 = _7504 + float2(3.5f, 10.5f);\n        float2 param_11 = _7504 + float2(4.5f, 10.5f);\n        float2 param_12 = _7504 + float2(5.5f, 10.5f);\n        float2 param_13 = _7504 + float2(6.5f, 10.5f);\n        float2 param_14 = _7504 + float2(7.5f, 10.5f);\n        float2 param_15 = _7504 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _7334)) + (fa_gi_fetch(param_9).xyz * _7338)) + (fa_gi_fetch(param_10).xyz * _7342)) + (fa_gi_fetch(param_11).xyz * _7349)) + (fa_gi_fetch(param_12).xyz * _7356)) + (fa_gi_fetch(param_13).xyz * _7365)) + (fa_gi_fetch(param_14).xyz * _7372)) + (fa_gi_fetch(param_15).xyz * _7385)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_7285 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _7736;\n    if (_549_fa_gi.z > 0.5f)\n    {\n        _7736 = _7238.x;\n    }\n    else\n    {\n        _7736 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_7233.w * _7736);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _7757 = _549_fa_stereo_px.x > 0.0f;\n    bool _7765;\n    if (_7757)\n    {\n        _7765 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n    }\n    else\n    {\n        _7765 = _7757;\n    }\n    float4 _7766;\n    if (_7765)\n    {\n        _7766 = _549_fa_camera_pos_r;\n    }\n    else\n    {\n        _7766 = _549_fa_camera_pos;\n    }\n    float3 _7778 = normalize(_7766.xyz - fa_world_pos);\n    int _7783 = int(_549_fa_gi.x + 0.5f);\n    int _7788 = int(_549_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _7788) && (k < 8); k++)\n    {\n        int param = _7783 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7778;\n        float3 _7813 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7818 = param_3 * left;\n        acc += (_7813 * _7818);\n        left -= _7818;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_549_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7847 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7847;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_549_fa_gi_px.x > 0.5f)\n    {\n        float4 _7889 = float4(fa_world_pos, 1.0f);\n        float2 _7908 = float2(dot(_549_fa_ct_vpx, _7889), dot(_549_fa_ct_vpy, _7889)) / max(dot(_549_fa_ct_vpw, _7889), 9.9999997473787516355514526367188e-05f).xx;\n        float _7917;\n        if (_549_fa_ct_a.y > 0.5f)\n        {\n            _7917 = (_7908.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7917 = 0.5f - (_7908.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_7908.x * 0.5f) + 0.5f, _7917) * _549_fa_ct_a.zw), int2(0, 0), int2(_549_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_549_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _549_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_549_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4771 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4779 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4782 = int(_4771);\n    int _4785 = int(_4779);\n    float _4795 = _4779 - float(_4785);\n    int _4850 = (_4782 * 9) + _4785;\n    int _4870 = ((_4782 + 1) * 9) + _4785;\n    return lerp(lerp(_4846[_4850], _4846[_4850 + 1], _4795), lerp(_4846[_4870], _4846[_4870 + 1], _4795), _4771 - float(_4782));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _8790 = false;\n    float _8791 = 1.0f;\n    float _8792 = 1.0f;\n    float _8793 = 1.0f;\n    float _8794 = 0.0f;\n    float _8795 = 0.0f;\n    float _8796 = 0.0f;\n    float _8797 = 0.0f;\n    float _8799 = 1.0f;\n    bool _8800 = false;\n    float3 _8801 = 0.0f.xxx;\n    float _8802 = 1.0f;\n    float _8803 = 1.0f;\n    float _8804 = 1.0f;\n    float _8805 = 0.0f;\n    float _8806 = 0.0f;\n    float3 _8807 = float3(1.0f, 0.0f, 0.0f);\n    float3 _8808 = float3(0.0f, 0.0f, 1.0f);\n    float _8809 = 1.0f;\n    float _8810 = 1.0f;\n    bool _8811 = false;\n    float _8812 = 0.0f;\n    float3 _8813 = float3(1.0f, 0.0f, 0.0f);\n    float _8814 = 0.0f;\n    float _8815 = 0.0f;\n    float3 _8816 = 1.0f.xxx;\n    float _8817 = 0.0f;\n    float _4930 = clamp(s.specular, 0.0f, 1.0f);\n    float _4934 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4939 = (_4930 != 1.0f) || (_4934 != 1.5f);\n    bool _4948;\n    if (!_4939)\n    {\n        _4948 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _4948 = _4939;\n    }\n    if (_4948)\n    {\n        float _4956 = (_4934 - 1.0f) / (_4934 + 1.0f);\n        f0 = lerp(min((_4956 * _4956).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4930, s.albedo, metallic.xxx);\n        _8791 = lerp(_4930, 1.0f, metallic);\n        _8790 = true;\n    }\n    float _4983 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_4983 > 0.0f)\n    {\n        float _4991 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _8794 = _4983;\n        _8795 = _4991;\n        float _4998 = _4991 * _4991;\n        _8796 = _4998;\n        _8797 = _4998 * _4998;\n        float _5010 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _8799 = _5010;\n        _8792 = 1.0f - (_4983 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5010, 0.0f, 1.0f), 5.0f))));\n        _8790 = true;\n    }\n    float3 _5029 = max(s.sheen_color, 0.0f.xxx);\n    float _5038 = max(_5029.x, max(_5029.y, _5029.z));\n    if (_5038 > 0.0f)\n    {\n        float _5046 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _8800 = true;\n        _8801 = _5029;\n        _8802 = _5046;\n        _8803 = _5046 * _5046;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5046;\n        float _5063 = fa_sheen_albedo(param, param_1);\n        _8805 = _5063;\n        _8804 = 1.0f - min(_5038 * _5063, 1.0f);\n        _8790 = true;\n    }\n    _8793 = _8792 * _8804;\n    float _5082 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5082 != 0.0f)\n    {\n        float3 _5097 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5097;\n        if (dot(_5097, _5097) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5109 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5109.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5109.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5109.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5113 = t;\n        float3 _5114 = normalize(_5113);\n        t = _5114;\n        float3 _5139 = normalize((_5114 * cos(s.anisotropy_rotation)) + ((cross(n, _5114) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _8807 = _5139;\n        _8808 = cross(n, _5139);\n        float _5149 = roughness * roughness;\n        float _5155 = lerp(_5149, 1.0f, _5082 * _5082);\n        bool _5157 = _5082 > 0.0f;\n        _8809 = _5157 ? _5155 : _5149;\n        _8810 = _5157 ? _5149 : _5155;\n        _8806 = _5082;\n        _8790 = true;\n    }\n    float _5174 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5174 > 0.0f)\n    {\n        float3 _5189 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5189;\n        if (dot(_5189, _5189) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5200 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5200.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5200.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5200.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5204 = t_1;\n        float3 _5205 = normalize(_5204);\n        t_1 = _5205;\n        float3 _5214 = cross(n, _5205) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _8813 = normalize((t_1 * s.hair_flow.x) + (_5214 * s.hair_flow.y));\n        }\n        else\n        {\n            _8813 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5214 * sin(s.anisotropy_rotation)));\n        }\n        _8811 = true;\n        _8812 = _5174;\n        _8814 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _8815 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _8816 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _8817 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5174;\n        _8790 = true;\n    }\n    FaLayers _8846 = { _8790, _8791, _8792, _8793, _8794, _8795, _8796, _8797, i.world_normal, _8799, _8800, _8801, _8802, _8803, _8804, _8805, _8806, _8807, _8808, _8809, _8810, _8811, _8812, _8813, _8814, _8815, _8816, _8817 };\n    return _8846;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4735 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4738 = _4735.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4738 * _4738, exp2((-9.27999973297119140625f) * ndv)) * _4738) + _4735.y)) + _4735.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4166 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4173 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4180 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4186 = dot(bx.xyz, d);\n    float _4190 = dot(by.xyz, d);\n    float _4194 = dot(bz.xyz, d);\n    float _4200;\n    if (_4186 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4200 = (1.0f - _4166) / _4186;\n    }\n    else\n    {\n        float _4214;\n        if (_4186 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4214 = ((-1.0f) - _4166) / _4186;\n        }\n        else\n        {\n            _4214 = 1000000015047466219876688855040.0f;\n        }\n        _4200 = _4214;\n    }\n    float tx = _4200;\n    float _4231;\n    if (_4190 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4231 = (1.0f - _4173) / _4190;\n    }\n    else\n    {\n        float _4244;\n        if (_4190 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4244 = ((-1.0f) - _4173) / _4190;\n        }\n        else\n        {\n            _4244 = 1000000015047466219876688855040.0f;\n        }\n        _4231 = _4244;\n    }\n    float ty = _4231;\n    float _4260;\n    if (_4194 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4260 = (1.0f - _4180) / _4194;\n    }\n    else\n    {\n        float _4273;\n        if (_4194 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4273 = ((-1.0f) - _4180) / _4194;\n        }\n        else\n        {\n            _4273 = 1000000015047466219876688855040.0f;\n        }\n        _4260 = _4273;\n    }\n    float _4285 = tx;\n    float _4288 = (_4285 > 0.0f) ? _4285 : 1000000015047466219876688855040.0f;\n    tx = _4288;\n    float _4289 = ty;\n    float _4292 = (_4289 > 0.0f) ? _4289 : 1000000015047466219876688855040.0f;\n    ty = _4292;\n    float _4302 = min(_4288, min(_4292, (_4260 > 0.0f) ? _4260 : 1000000015047466219876688855040.0f));\n    if (_4302 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4318 = (fa_world_pos + (d * _4302)) - posw.xyz;\n    float3 _4323;\n    if (dot(_4318, _4318) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4323 = normalize(_4318);\n    }\n    else\n    {\n        _4323 = d;\n    }\n    return _4323;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _3998;\n    if (lv == 0)\n    {\n        _3998 = 0.0f;\n    }\n    else\n    {\n        _3998 = res + 2.0f;\n    }\n    float _4008;\n    if (lv == 0)\n    {\n        _4008 = 0.0f;\n    }\n    else\n    {\n        _4008 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_3998, _4008)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4054;\n    if (res > 64.5f)\n    {\n        _4054 = 5.0f;\n    }\n    else\n    {\n        _4054 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4069 = clamp(rough, 0.0f, 1.0f) * (_4054 - 1.0f);\n    int _4076 = int(min(floor(_4069), _4054 - 2.0f));\n    float _4081 = _4069 - float(_4076);\n    float3 param = d;\n    float2 _4085 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4076;\n    float2 param_4 = _4085;\n    float3 _4095 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4081 < 0.00200000009499490261077880859375f)\n    {\n        return _4095;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4076 + 1;\n    float2 param_8 = _4085;\n    return lerp(_4095, fa_probe_level(param_5, param_6, param_7, param_8), _4081.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4349 = (1.0f - _549_fa_rpa_tile.w) - _549_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4353 = _4349 > 0.0005000000237487256526947021484375f;\n    bool _4360;\n    if (_4353)\n    {\n        _4360 = _549_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4360 = _4353;\n    }\n    if (_4360)\n    {\n        float _4366 = rough * rough;\n        float _4397 = 0.60000002384185791015625f * _4366;\n        outc = lerp(lerp(_549_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_549_fa_env_horizon.xyz, _549_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4366)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4397, 0.0500000007450580596923828125f + _4397, d.y).xxx), ((_549_fa_env_sky.xyz + _549_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4366 * 0.60000002384185791015625f).xxx) * _4349;\n    }\n    float4 _4461;\n    float4 _4482;\n    float4 _4496;\n    float4 _4510;\n    float4 _4524;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _549_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4349;\n        bool _4451;\n        if (_4353)\n        {\n            _4451 = _549_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4451 = _4353;\n        }\n        bool run = _4451;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4461 = _549_fa_rpa_tile;\n            }\n            else\n            {\n                _4461 = _549_fa_rpb_tile;\n            }\n            origin = _4461.xy;\n            res = _4461.z;\n            wgt = _4461.w;\n            run = _4461.w > 0.0f;\n            if (t == 1)\n            {\n                _4482 = _549_fa_rpa_pos;\n            }\n            else\n            {\n                _4482 = _549_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4496 = _549_fa_rpa_bx;\n            }\n            else\n            {\n                _4496 = _549_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4510 = _549_fa_rpa_by;\n            }\n            else\n            {\n                _4510 = _549_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4524 = _549_fa_rpa_bz;\n            }\n            else\n            {\n                _4524 = _549_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4482;\n                float4 param_2 = _4496;\n                float4 param_3 = _4510;\n                float4 param_4 = _4524;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5293 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5293, _5293) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5293), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5321;\n            if (L.aniso >= 0.0f)\n            {\n                _5321 = L.b;\n            }\n            else\n            {\n                _5321 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5321, v), _5321), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5352 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5352.x) + (L.f90.xxx * _5352.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5422 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5422.x) + _5422.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5473 = clamp(s.metallic, 0.0f, 1.0f);\n    float _5477 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _5488 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5488;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5473;\n    float param_5 = _5477;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _5473.xxx);\n    FaLayers _5505 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5505;\n    float3 param_8 = _5488;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5477;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_549_fa_cl_info.x) + int(_549_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_549_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5799;\n    if (fa_lm.z > 0.5f)\n    {\n        _5799 = 0.0f;\n    }\n    else\n    {\n        _5799 = 1.0f - clamp(_549_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5810 = _5799 < 1.0f;\n    bool _5816;\n    if (_5810)\n    {\n        int param = li;\n        _5816 = fa_light_baked(param);\n    }\n    else\n    {\n        _5816 = _5810;\n    }\n    return _5816 ? _5799 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _608_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _608_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _727 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _740 = (c - (ru * hx)) - p;\n        float3 _746 = ru * (2.0f * hx);\n        float _752 = max(dot(_746, _746), 9.9999999392252902907785028219223e-09f);\n        float _756 = dot(_740, _746);\n        float t = clamp((-_756) / _752, 0.0f, 1.0f);\n        if (_727)\n        {\n            float _771 = dot(r, _746);\n            float _777 = _752 - (_771 * _771);\n            if (abs(_777) > (9.9999997473787516355514526367188e-06f * _752))\n            {\n                t = clamp(((dot(r, _740) * _771) - _756) / _777, 0.0f, 1.0f);\n            }\n        }\n        return (p + _740) + (_746 * t);\n    }\n    float3 q = p;\n    float _809 = dot(r, axis);\n    bool _817;\n    if (_727)\n    {\n        _817 = abs(_809) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _817 = _727;\n    }\n    if (_817)\n    {\n        float _827 = dot(c - p, axis) / _809;\n        if (_827 > 0.0f)\n        {\n            q = p + (r * _827);\n        }\n    }\n    float3 _840 = q - c;\n    float2 xy = float2(dot(_840, ru), dot(_840, uu));\n    if (shape > 0.5f)\n    {\n        float _855 = length(xy);\n        if (_855 > hx)\n        {\n            xy *= (hx / _855);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _498 = abs(d);\n    float _500 = _498.x;\n    float _502 = _498.y;\n    bool _503 = _500 >= _502;\n    bool _511;\n    if (_503)\n    {\n        _511 = _500 >= _498.z;\n    }\n    else\n    {\n        _511 = _503;\n    }\n    int _512;\n    if (_511)\n    {\n        _512 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _526;\n        if (_502 >= _498.z)\n        {\n            _526 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _526 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _512 = _526;\n    }\n    return _512;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _647 = dot(d, right);\n    float _651 = dot(d, up);\n    float _662;\n    if (((_647 * _647) + (_651 * _651)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _662 = atan2(_651, _647) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _662 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_662 - floor(_662)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _893 = fa_light_base(param);\n    bool _897 = _549_fa_ambient.w > 4.5f;\n    int param_1 = _893;\n    float4 _901 = fa_light_texel(param_1);\n    int param_2 = _893 + 1;\n    float4 _906 = fa_light_texel(param_2);\n    float _909 = _906.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _921 = _897 && (_909 > 2.5f);\n    fa_light_is_area = _921;\n    bool _923 = _909 < 0.5f;\n    float3 l;\n    if (_923)\n    {\n        l = normalize(_901.xyz);\n        if (_897)\n        {\n            int param_3 = _893 + 6;\n            float4 _937 = fa_light_texel(param_3);\n            if (_937.z > 0.5f)\n            {\n                int param_4 = _893 + 4;\n                float4 _947 = fa_light_texel(param_4);\n                int param_5 = _893 + 5;\n                float4 _952 = fa_light_texel(param_5);\n                float2 param_6 = _937.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _947.xyz) * _947.w, (-dot(world_pos, _952.xyz)) * _952.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _982 = _901.xyz;\n        float3 _984 = _982 - world_pos;\n        float3 to_light = _984;\n        float _987 = length(_984);\n        float reach = _987;\n        bool front = true;\n        if (_921)\n        {\n            int param_8 = _893 + 7;\n            reach = max(_987 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _893 + 4;\n            float4 _1011 = fa_light_texel(param_9);\n            int param_10 = _893 + 5;\n            float4 _1016 = fa_light_texel(param_10);\n            int param_11 = _893 + 6;\n            float4 _1021 = fa_light_texel(param_11);\n            float _1022 = _1021.w;\n            int param_12 = _893 + 2;\n            float3 _1029 = normalize(fa_light_texel(param_12).xyz);\n            bool _1031 = _1022 > 1.5f;\n            bool _1039;\n            if (!_1031)\n            {\n                _1039 = dot(_1029, to_light) < 0.0f;\n            }\n            else\n            {\n                _1039 = _1031;\n            }\n            front = _1039;\n            float3 r = 0.0f.xxx;\n            bool _1046 = _549_fa_stereo_px.x > 0.0f;\n            bool _1057;\n            if (_1046)\n            {\n                _1057 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n            }\n            else\n            {\n                _1057 = _1046;\n            }\n            float4 _1058;\n            if (_1057)\n            {\n                _1058 = _549_fa_camera_pos_r;\n            }\n            else\n            {\n                _1058 = _549_fa_camera_pos;\n            }\n            float3 _1071 = _1058.xyz - world_pos;\n            bool _1075 = dot(n, n) > 0.5f;\n            bool _1083;\n            if (_1075)\n            {\n                _1083 = dot(_1071, _1071) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1083 = _1075;\n            }\n            if (_1083)\n            {\n                r = reflect(-normalize(_1071), normalize(n));\n            }\n            float3 param_13 = _982;\n            float3 param_14 = _1029;\n            float3 param_15 = _1011.xyz;\n            float3 param_16 = _1016.xyz;\n            float param_17 = _1011.w;\n            float param_18 = _1016.w;\n            float param_19 = _1022;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1119 = length(to_light);\n        dist = _1119;\n        l = to_light / max(_1119, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1133 = reach / max(_901.w, 0.001000000047497451305389404296875f);\n        float _1139 = clamp(1.0f - (_1133 * _1133), 0.0f, 1.0f);\n        float _1141;\n        if (front)\n        {\n            _1141 = _1139 * _1139;\n        }\n        else\n        {\n            _1141 = 0.0f;\n        }\n        atten = _1141;\n        bool _1152 = _909 < 2.5f;\n        if ((_909 > 1.5f) && _1152)\n        {\n            int param_22 = _893 + 2;\n            float4 _1160 = fa_light_texel(param_22);\n            float _1170 = _1160.w;\n            int param_23 = _893 + 3;\n            float4 _1175 = fa_light_texel(param_23);\n            float _1176 = _1175.x;\n            float cos_inner = _1176;\n            if (_1176 > 1.5f)\n            {\n                cos_inner = lerp(_1170, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1170, cos_inner, dot(-l, normalize(_1160.xyz)));\n        }\n        if (_897 && (_909 < 1.5f))\n        {\n            int param_24 = _893 + 6;\n            float4 _1200 = fa_light_texel(param_24);\n            if (_1200.z > 0.5f)\n            {\n                float3 _1208 = -to_light;\n                int param_25 = _893 + 4;\n                int param_26 = _893 + 5;\n                float3 _1222 = fa_light_texel(param_25).xyz;\n                float3 _1226 = fa_light_texel(param_26).xyz;\n                float3 _1235 = float3(dot(_1208, _1222), dot(_1208, _1226), dot(_1208, cross(_1222, _1226)));\n                float3 param_27 = _1235;\n                int _1239 = fa_cube_face(param_27);\n                int param_28 = _1239;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1266 = float2(dot(_1235, cross(param_29, param_30)), dot(_1235, param_30)) / max(dot(_1235, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1270 = _1239 / 3;\n                float2 param_31 = _1200.xy + (float2(float(_1239 - (_1270 * 3)), float(_1270)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1266.x), 0.5f - (0.5f * _1266.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _893 + 7;\n            float4 _1300 = fa_light_texel(param_33);\n            if (_1300.z > 0.5f)\n            {\n                int param_34 = _893 + 2;\n                int param_35 = _893 + 4;\n                int param_36 = _893 + 5;\n                float2 param_37 = _1300.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_897 && _1152)\n            {\n                int param_42 = _893 + 6;\n                float4 _1347 = fa_light_texel(param_42);\n                int param_43 = _893 + 7;\n                float4 _1352 = fa_light_texel(param_43);\n                bool _1355 = _1347.z > 0.5f;\n                bool _1362;\n                if (!_1355)\n                {\n                    _1362 = _1352.z > 0.5f;\n                }\n                else\n                {\n                    _1362 = _1355;\n                }\n                if (_1362)\n                {\n                    int param_44 = _893 + 2;\n                    float4 _1369 = fa_light_texel(param_44);\n                    float3 _1373 = normalize(_1369.xyz);\n                    int param_45 = _893 + 4;\n                    float4 _1378 = fa_light_texel(param_45);\n                    int param_46 = _893 + 5;\n                    float4 _1383 = fa_light_texel(param_46);\n                    if (_1355)\n                    {\n                        float3 _1391 = -to_light;\n                        float _1398 = _1369.w;\n                        float _1414 = 0.5f / max(dot(_1391, _1373) * (sqrt(max(1.0f - (_1398 * _1398), 0.0f)) / max(_1398, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1347.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1391, _1378.xyz) * _1414), 0.5f - (dot(_1391, _1383.xyz) * _1414));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1352.z > 0.5f)\n                    {\n                        float2 param_49 = _1352.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1373;\n                        float3 param_52 = _1378.xyz;\n                        float3 param_53 = _1383.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8778 = _906.xyz * atten;\n    if (_897)\n    {\n        _8778 *= fa_light_tint;\n    }\n    int _1482;\n    if (_923)\n    {\n        _1482 = 0;\n    }\n    else\n    {\n        _1482 = ((_909 > 1.5f) && (_909 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _8789 = { l, _8778, atten, 1.0f, dist, _1482 };\n    return _8789;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2226;\n    if (i == 0)\n    {\n        _2226 = _2236_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2242;\n        if (i == 1)\n        {\n            _2242 = _2236_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2250;\n            if (i == 2)\n            {\n                _2250 = _2236_fa_shadow_split.z;\n            }\n            else\n            {\n                _2250 = _2236_fa_shadow_split.w;\n            }\n            _2242 = _2250;\n        }\n        _2226 = _2242;\n    }\n    return _2226;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2283 = fa_shadow_depth(param, param_1);\n    float _2287;\n    if (conv.x < 0.5f)\n    {\n        _2287 = _2283;\n    }\n    else\n    {\n        _2287 = (conv.y * conv.z) / (conv.z - (_2283 * (conv.z - conv.y)));\n    }\n    return _2287;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2187;\n    if (gl_FragCoord.x >= _549_fa_stereo_px.x)\n    {\n        _2187 = _549_fa_stereo_px.x;\n    }\n    else\n    {\n        _2187 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2187, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2333 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2339 = float2(cos(_2333), sin(_2333));\n    float2 dir = _2339;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2348;\n        if (k < 0.0f)\n        {\n            _2348 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2348 = k;\n        }\n        float _2367 = clamp((_2348 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2386 = sqrt((float(i) + 0.5f) * 0.0625f) * _2367;\n            float2 param_3 = uv + (dir * (_2236_fa_shadow_bias.zw * _2386));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2400 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2400 < (zr - (_2386 * plane)))\n            {\n                sum += _2400;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2428 = sum / cnt;\n        float _2438;\n        if (k < 0.0f)\n        {\n            _2438 = (-k) / max(_2428, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2438 = k;\n        }\n        radius = clamp(((max(zr - _2428, 0.0f) * unit) * _2438) / texel_m, 1.5f, 16.0f);\n        dir = _2339;\n    }\n    float lit = 0.0f;\n    int _2464 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2464; i_1++)\n    {\n        float _2483 = sqrt((float(i_1) + 0.5f) / float(_2464)) * radius;\n        float2 param_7 = uv + (dir * (_2236_fa_shadow_bias.zw * _2483));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2483 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2464);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2529 = max(_2236_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2534 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2540 = sqrt(1.0f - (_2534 * _2534));\n    float _2548 = min(_2540 / max(_2534, 0.20000000298023223876953125f), 4.0f);\n    float _2553;\n    if (_2236_fa_shadow_bias.y > 0.0f)\n    {\n        _2553 = _2236_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2553 = 1.5f * _2236_fa_shadow_info[ci].x;\n    }\n    float4 _2578 = mul(float4(world + (n * (_2553 * _2540)), 1.0f), _2236_fa_shadow_mat[ci]);\n    float _2585 = _2578.x;\n    bool _2588 = _2585 < _2236_fa_shadow_rect[ci].x;\n    bool _2597;\n    if (!_2588)\n    {\n        _2597 = _2585 > _2236_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2597 = _2588;\n    }\n    bool _2606;\n    if (!_2597)\n    {\n        _2606 = _2578.y < _2236_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2606 = _2597;\n    }\n    bool _2615;\n    if (!_2606)\n    {\n        _2615 = _2578.y > _2236_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2615 = _2606;\n    }\n    bool _2622;\n    if (!_2615)\n    {\n        _2622 = _2578.z > 1.0f;\n    }\n    else\n    {\n        _2622 = _2615;\n    }\n    if (_2622)\n    {\n        return -1.0f;\n    }\n    float _2630;\n    if (_2236_fa_shadow_bias.x > 0.0f)\n    {\n        _2630 = _2236_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2630 = 1.5f * _2236_fa_shadow_info[ci].x;\n    }\n    float2 param = _2578.xy;\n    float4 param_1 = _2236_fa_shadow_rect[ci];\n    float param_2 = _2578.z - ((_2630 * (1.0f + (0.5f * _2548))) / _2529);\n    float param_3 = _2236_fa_shadow_info[ci].x;\n    float param_4 = _2529;\n    float param_5 = _2529 * 0.25f;\n    float param_6 = ((_2236_fa_shadow_info[ci].x * min(_2548, 3.0f)) * 0.5f) / _2529;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2236_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2236_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_549_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3008 = int(_2236_fa_shadow_cfg.x + 0.5f);\n    if (_3008 < 1)\n    {\n        return 1.0f;\n    }\n    float _3023 = dot(world - _2236_fa_shadow_eye.xyz, _2236_fa_shadow_fwd.xyz);\n    int param = _3008 - 1;\n    if (_3023 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3035 = _3008 > 1;\n    bool _3042;\n    if (_3035)\n    {\n        _3042 = _3023 > _2236_fa_shadow_split.x;\n    }\n    else\n    {\n        _3042 = _3035;\n    }\n    if (_3042)\n    {\n        ci = 1;\n    }\n    bool _3046 = _3008 > 2;\n    bool _3053;\n    if (_3046)\n    {\n        _3053 = _3023 > _2236_fa_shadow_split.y;\n    }\n    else\n    {\n        _3053 = _3046;\n    }\n    if (_3053)\n    {\n        ci = 2;\n    }\n    bool _3057 = _3008 > 3;\n    bool _3064;\n    if (_3057)\n    {\n        _3064 = _3023 > _2236_fa_shadow_split.z;\n    }\n    else\n    {\n        _3064 = _3057;\n    }\n    if (_3064)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3075 = min(_3008, 4);\n    float _3116;\n    for (int c = ci; c < _3075; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3095 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3095;\n            break;\n        }\n        if (_3095 < 0.0f)\n        {\n            continue;\n        }\n        s = _3095;\n        ci = c;\n        if (_2236_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3116 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3116 = _2236_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3135 = _2236_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3116, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3023 - (fa_shadow_split_at(param_7) - _3135)) / _3135, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3167;\n        if ((ci + 1) < _3008)\n        {\n            _3167 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3167 = 1.0f;\n        }\n        s = lerp(s, _3167, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3275 = _549_fa_ct_b.y > 0.5f;\n    bool _3281;\n    if (_3275)\n    {\n        _3281 = _549_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3281 = _3275;\n    }\n    if (_3281)\n    {\n        float _3295 = dot(_549_fa_ct_fwd.xyz, fa_world_pos) + _549_fa_ct_fwd.w;\n        float4 _3303 = float4(fa_world_pos, 1.0f);\n        float _3309 = dot(_549_fa_ct_vpw, _3303);\n        if (_3309 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3328 = float2(dot(_549_fa_ct_vpx, _3303), dot(_549_fa_ct_vpy, _3303)) / _3309.xx;\n            float _3333 = (_3328.x * 0.5f) + 0.5f;\n            float _3337;\n            if (_549_fa_ct_a.y > 0.5f)\n            {\n                _3337 = (_3328.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3337 = 0.5f - (_3328.y * 0.5f);\n            }\n            bool _3353 = _3333 >= 0.0f;\n            bool _3359;\n            if (_3353)\n            {\n                _3359 = _3333 < 1.0f;\n            }\n            else\n            {\n                _3359 = _3353;\n            }\n            bool _3365;\n            if (_3359)\n            {\n                _3365 = _3337 >= 0.0f;\n            }\n            else\n            {\n                _3365 = _3359;\n            }\n            bool _3371;\n            if (_3365)\n            {\n                _3371 = _3337 < 1.0f;\n            }\n            else\n            {\n                _3371 = _3365;\n            }\n            if (_3371)\n            {\n                float4 _3396 = fa_screen_tex.Load(int3(clamp(int2(float2(_3333, _3337) * _549_fa_ct_a.zw), int2(0, 0), int2(_549_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3399 = _3396.w > 0.5f;\n                bool _3415;\n                if (_3399)\n                {\n                    _3415 = abs(_3295 - _3396.x) <= (((0.00200000009499490261077880859375f * _3295) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3415 = _3399;\n                }\n                if (_3415)\n                {\n                    rt_hit = true;\n                    rt_vis = _3396.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3422 = !rt_hit;\n    bool _3429;\n    if (!_3422)\n    {\n        _3429 = _549_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3429 = _3422;\n    }\n    if (_3429)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3445;\n        if (_549_fa_ct_b.z > 0.5f)\n        {\n            _3445 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3445 = rt_vis;\n        }\n        return _3445;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3468 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3471 = _3468.w > 0.5f;\n    bool _3481;\n    if (_3471)\n    {\n        _3481 = abs(d - _3468.x) <= tol;\n    }\n    else\n    {\n        _3481 = _3471;\n    }\n    if (_3481)\n    {\n        best = min(best, mod(floor(_3468.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2688 = _549_fa_pbr.z < 0.5f;\n    bool _2695;\n    if (!_2688)\n    {\n        _2695 = _2236_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2695 = _2688;\n    }\n    if (_2695)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2236_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2708 = fa_light_texel(param);\n    float _2709 = _2708.x;\n    if (_2709 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2718 = int(_2709 + 0.5f);\n    int param_1 = _2718;\n    float4 _2722 = fa_light_texel(param_1);\n    int param_2 = _2718 + 1;\n    float4 _2727 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2730 = _2722.y;\n    if (_2730 > 0.0f)\n    {\n        float _2747 = 1.0f - smoothstep(0.75f * _2730, _2730, length(world - _2236_fa_shadow_eye.xyz));\n        fade = _2747;\n        if (_2747 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2722.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2771 = (_2718 + 2) + (face * 6);\n    int param_4 = _2771;\n    int param_5 = _2771 + 1;\n    int param_6 = _2771 + 3;\n    float4 _2785 = fa_light_texel(param_6);\n    int param_7 = _2771 + 4;\n    float4 _2790 = fa_light_texel(param_7);\n    int param_8 = _2771 + 5;\n    float4 _2795 = fa_light_texel(param_8);\n    float _2807 = _2795.x * max(dot(_2785, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2812 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2835 = clamp(dot(n, _2785.xyz), -1.0f, 1.0f);\n    float _2854 = min(sqrt(1.0f - (_2835 * _2835)) / max(abs(dot(n, world - lpos)) / max(dot(_2785, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2857 = _2727.y;\n    float _2859;\n    if (_2857 > 0.0f)\n    {\n        _2859 = _2857;\n    }\n    else\n    {\n        _2859 = 1.5f * _2807;\n    }\n    float4 _2879 = float4(world + (n * (_2859 * sqrt(1.0f - (_2812 * _2812)))), 1.0f);\n    float _2883 = dot(_2785, _2879);\n    float _2886 = _2795.y;\n    if (_2883 < _2886)\n    {\n        return 1.0f;\n    }\n    float2 _2901 = float2(dot(fa_light_texel(param_4), _2879), dot(fa_light_texel(param_5), _2879)) / _2883.xx;\n    float _2903 = _2901.x;\n    bool _2906 = _2903 < _2790.x;\n    bool _2915;\n    if (!_2906)\n    {\n        _2915 = _2903 > _2790.z;\n    }\n    else\n    {\n        _2915 = _2906;\n    }\n    bool _2924;\n    if (!_2915)\n    {\n        _2924 = _2901.y < _2790.y;\n    }\n    else\n    {\n        _2924 = _2915;\n    }\n    bool _2933;\n    if (!_2924)\n    {\n        _2933 = _2901.y > _2790.w;\n    }\n    else\n    {\n        _2933 = _2924;\n    }\n    if (_2933)\n    {\n        return 1.0f;\n    }\n    float _2939 = _2727.x;\n    float _2941;\n    if (_2939 > 0.0f)\n    {\n        _2941 = _2939;\n    }\n    else\n    {\n        _2941 = 1.5f * _2807;\n    }\n    float2 param_9 = _2901;\n    float4 param_10 = _2790;\n    float param_11 = _2883 - (_2941 * (1.0f + (0.5f * _2854)));\n    float param_12 = _2807;\n    float param_13 = 1.0f;\n    float param_14 = _2795.z * 0.25f;\n    float param_15 = (_2807 * min(_2854, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2886, _2795.z);\n    int param_17 = int(_2722.z + 0.5f);\n    float param_18 = _2722.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3501 = _549_fa_ct_b.w > 0.5f;\n    bool _3507;\n    if (_3501)\n    {\n        _3507 = _549_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3507 = _3501;\n    }\n    bool _3513;\n    if (_3507)\n    {\n        _3513 = _2236_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3513 = _3507;\n    }\n    if (_3513)\n    {\n        int param = (int(_2236_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3525 = fa_light_texel(param);\n        float _3526 = _3525.z;\n        if (_3526 > 0.5f)\n        {\n            traced = true;\n            float _3539 = dot(_549_fa_ct_fwd.xyz, world) + _549_fa_ct_fwd.w;\n            float _3545 = ((0.00200000009499490261077880859375f * _3539) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3551 = float4(world, 1.0f);\n            float _3556 = dot(_549_fa_ct_vpw, _3551);\n            if (_3556 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3573 = float2(dot(_549_fa_ct_vpx, _3551), dot(_549_fa_ct_vpy, _3551)) / _3556.xx;\n                float _3578 = (_3573.x * 0.5f) + 0.5f;\n                float _3582;\n                if (_549_fa_ct_a.y > 0.5f)\n                {\n                    _3582 = (_3573.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3582 = 0.5f - (_3573.y * 0.5f);\n                }\n                bool _3598 = _3578 >= 0.0f;\n                bool _3604;\n                if (_3598)\n                {\n                    _3604 = _3578 < 1.0f;\n                }\n                else\n                {\n                    _3604 = _3598;\n                }\n                bool _3610;\n                if (_3604)\n                {\n                    _3610 = _3582 >= 0.0f;\n                }\n                else\n                {\n                    _3610 = _3604;\n                }\n                bool _3616;\n                if (_3610)\n                {\n                    _3616 = _3582 < 1.0f;\n                }\n                else\n                {\n                    _3616 = _3610;\n                }\n                if (_3616)\n                {\n                    int2 _3623 = int2(_549_fa_ct_a.zw);\n                    int2 _3634 = clamp(int2(float2(_3578, _3582) * _549_fa_ct_a.zw), int2(0, 0), _3623 - int2(1, 1));\n                    float _3638;\n                    if (_3526 < 1.5f)\n                    {\n                        _3638 = 1.0f;\n                    }\n                    else\n                    {\n                        _3638 = (_3526 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3653 = fa_screen_tex.Load(int3(_3634, 0));\n                    bool _3656 = _3653.w > 0.5f;\n                    bool _3666;\n                    if (_3656)\n                    {\n                        _3666 = abs(_3539 - _3653.x) <= _3545;\n                    }\n                    else\n                    {\n                        _3666 = _3656;\n                    }\n                    if (_3666)\n                    {\n                        best = mod(floor(_3653.z / _3638), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3634 + int2(-1, -1);\n                        int2 param_2 = _3623;\n                        float param_3 = _3539;\n                        float param_4 = _3545;\n                        float param_5 = _3638;\n                        float param_6 = best;\n                        float _3692 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3692;\n                        int2 param_7 = _3634 + int2(0, -1);\n                        int2 param_8 = _3623;\n                        float param_9 = _3539;\n                        float param_10 = _3545;\n                        float param_11 = _3638;\n                        float param_12 = _3692;\n                        float _3707 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3707;\n                        int2 param_13 = _3634 + int2(1, -1);\n                        int2 param_14 = _3623;\n                        float param_15 = _3539;\n                        float param_16 = _3545;\n                        float param_17 = _3638;\n                        float param_18 = _3707;\n                        float _3722 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3722;\n                        int2 param_19 = _3634 + int2(-1, 0);\n                        int2 param_20 = _3623;\n                        float param_21 = _3539;\n                        float param_22 = _3545;\n                        float param_23 = _3638;\n                        float param_24 = _3722;\n                        float _3737 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3737;\n                        int2 param_25 = _3634 + int2(1, 0);\n                        int2 param_26 = _3623;\n                        float param_27 = _3539;\n                        float param_28 = _3545;\n                        float param_29 = _3638;\n                        float param_30 = _3737;\n                        float _3752 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3752;\n                        int2 param_31 = _3634 + int2(-1, 1);\n                        int2 param_32 = _3623;\n                        float param_33 = _3539;\n                        float param_34 = _3545;\n                        float param_35 = _3638;\n                        float param_36 = _3752;\n                        float _3767 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3767;\n                        int2 param_37 = _3634 + int2(0, 1);\n                        int2 param_38 = _3623;\n                        float param_39 = _3539;\n                        float param_40 = _3545;\n                        float param_41 = _3638;\n                        float param_42 = _3767;\n                        float _3782 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3782;\n                        int2 param_43 = _3634 + int2(1, 1);\n                        int2 param_44 = _3623;\n                        float param_45 = _3539;\n                        float param_46 = _3545;\n                        float param_47 = _3638;\n                        float param_48 = _3782;\n                        float _3797 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3797;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3800 = !traced;\n    bool _3807;\n    if (!_3800)\n    {\n        _3807 = _549_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3807 = _3800;\n    }\n    if (_3807)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5526 = _549_fa_ct_a.x < 0.5f;\n    bool _5533;\n    if (!_5526)\n    {\n        _5533 = _2236_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5533 = _5526;\n    }\n    if (_5533)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2236_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5546 = fa_light_texel(param);\n    float _5547 = _5546.y;\n    float len = _5547;\n    if (_5547 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5557 = _549_fa_stereo_px.x > 0.0f;\n    bool _5565;\n    if (_5557)\n    {\n        _5565 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n    }\n    else\n    {\n        _5565 = _5557;\n    }\n    float4 _5566;\n    if (_5565)\n    {\n        _5566 = _549_fa_camera_pos_r;\n    }\n    else\n    {\n        _5566 = _549_fa_camera_pos;\n    }\n    float _5577 = length(world - _5566.xyz);\n    float _5586 = 1.0f - smoothstep(0.5f * _549_fa_ct_b.x, _549_fa_ct_b.x, _5577);\n    if (_5586 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5592 = len;\n    float _5595 = min(_5592, 0.89999997615814208984375f * dist);\n    len = _5595;\n    float _5600 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5577);\n    float _5605 = _5600 + (0.5f * _5595);\n    float3 _5611 = world + (gn * _5600);\n    float _5613 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5674;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5628 = (float(k) + _5613) * 0.083333335816860198974609375f;\n        float3 _5636 = _5611 + (l * (_5628 * len));\n        float4 _5642 = float4(_5636, 1.0f);\n        float _5647 = dot(_549_fa_ct_vpw, _5642);\n        if (_5647 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5665 = float2(dot(_549_fa_ct_vpx, _5642), dot(_549_fa_ct_vpy, _5642)) / _5647.xx;\n        float _5669 = _5665.x * 0.5f;\n        float _5670 = _5669 + 0.5f;\n        if (_549_fa_ct_a.y > 0.5f)\n        {\n            _5674 = (_5665.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5674 = 0.5f - (_5665.y * 0.5f);\n        }\n        bool _5690 = _5670 < 0.0f;\n        bool _5697;\n        if (!_5690)\n        {\n            _5697 = _5670 >= 1.0f;\n        }\n        else\n        {\n            _5697 = _5690;\n        }\n        bool _5704;\n        if (!_5697)\n        {\n            _5704 = _5674 < 0.0f;\n        }\n        else\n        {\n            _5704 = _5697;\n        }\n        bool _5711;\n        if (!_5704)\n        {\n            _5711 = _5674 >= 1.0f;\n        }\n        else\n        {\n            _5711 = _5704;\n        }\n        if (_5711)\n        {\n            break;\n        }\n        float4 _5735 = fa_screen_tex.Load(int3(clamp(int2(float2(_5670, _5674) * _549_fa_ct_a.zw), int2(0, 0), int2(_549_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5735.w < 0.5f)\n        {\n            continue;\n        }\n        float _5753 = (dot(_549_fa_ct_fwd.xyz, _5636) + _549_fa_ct_fwd.w) - _5735.x;\n        if ((_5753 > _5600) && (_5753 < _5605))\n        {\n            occ = max(occ, (1.0f - (_5628 * _5628)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5670, 0.5f - _5669), min(_5674, 1.0f - _5674))));\n        }\n    }\n    return 1.0f - (occ * _5586);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _5884 = fa_baked_keep(param);\n    if (_5884 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _8944 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _8944;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5910 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _8946 = _5910.color;\n    float _8947 = _5910.attenuation;\n    float _8948 = _5910.shadow;\n    bool _5913 = _5910.type == 0;\n    if (_5913 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5910.direction;\n        float _5924 = fa_shadow_factor(param_5, param_6);\n        _8948 = _5924;\n        _8946 *= _5924;\n    }\n    else\n    {\n        bool _5935 = _5910.type != 0;\n        bool _5941;\n        if (_5935)\n        {\n            _5941 = _8947 > 0.0f;\n        }\n        else\n        {\n            _5941 = _5935;\n        }\n        if (_5941)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5910.direction;\n            float _5960 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8948 = _5960;\n            _8946 *= _5960;\n        }\n    }\n    bool _5970 = _549_fa_ct_a.x > 0.5f;\n    bool _5976;\n    if (_5970)\n    {\n        _5976 = _8947 > 0.0f;\n    }\n    else\n    {\n        _5976 = _5970;\n    }\n    if (_5976)\n    {\n        float _5983;\n        if (_5913)\n        {\n            _5983 = 1000000000.0f;\n        }\n        else\n        {\n            _5983 = _5910._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5910.direction;\n        float param_18 = _5983;\n        float _6001 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8948 *= _6001;\n        _8946 *= _6001;\n    }\n    float _6014 = _8947;\n    float _6015 = _6014 * _5884;\n    _8947 = _6015;\n    float3 _6019 = _8946;\n    float3 _6020 = _6019 * _5884;\n    _8946 = _6020;\n    LightSample _8963 = { _5910.direction, _6020, _6015, _8948, _5910._distance, _5910.type };\n    return _8963;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2236_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3195 = int(_2236_fa_shadow_cfg.x + 0.5f);\n    float _3205 = dot(world - _2236_fa_shadow_eye.xyz, _2236_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3210 = _3195 > 0;\n    bool _3219;\n    if (_3210)\n    {\n        int param = _3195 - 1;\n        _3219 = _3205 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3219 = _3210;\n    }\n    if (_3219)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3225 = _3195 > 1;\n        bool _3232;\n        if (_3225)\n        {\n            _3232 = _3205 > _2236_fa_shadow_split.x;\n        }\n        else\n        {\n            _3232 = _3225;\n        }\n        if (_3232)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3238 = _3195 > 2;\n        bool _3245;\n        if (_3238)\n        {\n            _3245 = _3205 > _2236_fa_shadow_split.y;\n        }\n        else\n        {\n            _3245 = _3238;\n        }\n        if (_3245)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3251 = _3195 > 3;\n        bool _3258;\n        if (_3251)\n        {\n            _3258 = _3205 > _2236_fa_shadow_split.z;\n        }\n        else\n        {\n            _3258 = _3251;\n        }\n        if (_3258)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6102 = int2(frag) & int2(3, 3);\n    int _6105 = _6102.x;\n    int _6108 = _6102.y;\n    int _6109 = _6108 & 1;\n    int _6122 = _6108 >> 1;\n    return (float((4 * ((2 * ((_6105 & 1) ^ _6109)) + _6109)) + ((2 * ((_6105 >> 1) ^ _6122)) + _6122)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6145 = _549_fa_retro.z > 0.5f;\n    if (_6145)\n    {\n        float3 param = c;\n        float3 _6150 = fa_linear_to_srgb(param);\n        c = _6150;\n    }\n    float _6155 = exp2(_549_fa_retro.x) - 1.0f;\n    float _6160;\n    if (_549_fa_retro.y > 0.5f)\n    {\n        float _6170;\n        if (gl_FragCoord.x >= _549_fa_stereo_px.x)\n        {\n            _6170 = _549_fa_stereo_px.x;\n        }\n        else\n        {\n            _6170 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6170, 0.0f);\n        _6160 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6160 = 0.5f;\n    }\n    c = floor((c * _6155) + _6160.xxx) / _6155.xxx;\n    if (_6145)\n    {\n        float3 param_2 = c;\n        float3 _6200 = fa_srgb_to_linear(param_2);\n        c = _6200;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _8507 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8507 = -_8507;\n    }\n    float2 param = fa_uv;\n    float2 _8023 = fa_retro_uv(param);\n    bool _8030 = _549_fa_stereo_px.x > 0.0f;\n    bool _8038;\n    if (_8030)\n    {\n        _8038 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n    }\n    else\n    {\n        _8038 = _8030;\n    }\n    float4 _8039;\n    if (_8038)\n    {\n        _8039 = _549_fa_camera_pos_r;\n    }\n    else\n    {\n        _8039 = _549_fa_camera_pos;\n    }\n    float3 _8051 = normalize(_8039.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _8520 = { fa_world_pos, _8507, fa_world_tangent, _8023, fa_vertex_color, _8051, gl_FrontFacing };\n    SurfaceInput param_2 = _8520;\n    Surface _8059 = fa_standard_surface(param_2);\n    float3 _8546 = _8059.albedo;\n    float _8547 = _8059.alpha;\n    float3 _8548 = _8059.normal;\n    float _8549 = _8059.metallic;\n    float _8550 = _8059.roughness;\n    float _8551 = _8059.occlusion;\n    float3 _8552 = _8059.emission;\n    float _8553 = _8059.clearcoat;\n    float _8554 = _8059.clearcoat_roughness;\n    float3 _8555 = _8059.sheen_color;\n    float _8556 = _8059.sheen_roughness;\n    float _8557 = _8059.anisotropy;\n    float _8558 = _8059.anisotropy_rotation;\n    float _8559 = _8059.specular;\n    float _8560 = _8059.ior;\n    float3 _8561 = _8059.specular_color;\n    float _8562 = _8059.transmission;\n    float _8563 = _8059.thickness;\n    float3 _8564 = _8059.attenuation_color;\n    float _8565 = _8059.attenuation_distance;\n    float _8566 = _8059.hair;\n    float _8567 = _8059.hair_shift;\n    float _8568 = _8059.hair_secondary_shift;\n    float3 _8569 = _8059.hair_secondary_color;\n    float _8570 = _8059.hair_wrap;\n    float2 _8571 = _8059.hair_flow;\n    SurfaceInput _8528 = { fa_world_pos, _8507, fa_world_tangent, _8023, fa_vertex_color, _8051, gl_FrontFacing };\n    SurfaceInput param_3 = _8528;\n    Surface param_4 = _8059;\n    surface(param_3, param_4);\n    _8546 = param_4.albedo;\n    _8547 = param_4.alpha;\n    _8548 = param_4.normal;\n    _8549 = param_4.metallic;\n    _8550 = param_4.roughness;\n    _8551 = param_4.occlusion;\n    _8552 = param_4.emission;\n    _8553 = param_4.clearcoat;\n    _8554 = param_4.clearcoat_roughness;\n    _8555 = param_4.sheen_color;\n    _8556 = param_4.sheen_roughness;\n    _8557 = param_4.anisotropy;\n    _8558 = param_4.anisotropy_rotation;\n    _8559 = param_4.specular;\n    _8560 = param_4.ior;\n    _8561 = param_4.specular_color;\n    _8562 = param_4.transmission;\n    _8563 = param_4.thickness;\n    _8564 = param_4.attenuation_color;\n    _8565 = param_4.attenuation_distance;\n    _8566 = param_4.hair;\n    _8567 = param_4.hair_shift;\n    _8568 = param_4.hair_secondary_shift;\n    _8569 = param_4.hair_secondary_color;\n    _8570 = param_4.hair_wrap;\n    _8571 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _8507;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8546 = param_7;\n    _8548 = param_8;\n    if (_549_fa_emissive.w < 0.5f)\n    {\n        Surface _8677 = { _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565, _8566, _8567, _8568, _8569, _8570, _8571 };\n        Surface param_9 = _8677;\n        float3 param_10 = _8507;\n        fa_apply_weather(param_9, param_10);\n        _8546 = param_9.albedo;\n        _8547 = param_9.alpha;\n        _8548 = param_9.normal;\n        _8549 = param_9.metallic;\n        _8550 = param_9.roughness;\n        _8551 = param_9.occlusion;\n        _8552 = param_9.emission;\n        _8553 = param_9.clearcoat;\n        _8554 = param_9.clearcoat_roughness;\n        _8555 = param_9.sheen_color;\n        _8556 = param_9.sheen_roughness;\n        _8557 = param_9.anisotropy;\n        _8558 = param_9.anisotropy_rotation;\n        _8559 = param_9.specular;\n        _8560 = param_9.ior;\n        _8561 = param_9.specular_color;\n        _8562 = param_9.transmission;\n        _8563 = param_9.thickness;\n        _8564 = param_9.attenuation_color;\n        _8565 = param_9.attenuation_distance;\n        _8566 = param_9.hair;\n        _8567 = param_9.hair_shift;\n        _8568 = param_9.hair_secondary_shift;\n        _8569 = param_9.hair_secondary_color;\n        _8570 = param_9.hair_wrap;\n        _8571 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_549_fa_emissive.w > 0.5f)\n    {\n        result = _8546;\n    }\n    else\n    {\n        float3 _8110 = _8548;\n        float3 _8111 = normalize(_8110);\n        _8548 = _8111;\n        float3 param_11 = _8111;\n        SurfaceInput _8536 = { fa_world_pos, _8507, fa_world_tangent, _8023, fa_vertex_color, _8051, gl_FrontFacing };\n        SurfaceInput param_12 = _8536;\n        Surface _8730 = { _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565, _8566, _8567, _8568, _8569, _8570, _8571 };\n        Surface param_13 = _8730;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _8130 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8130; ln++)\n        {\n            int param_15 = ln;\n            int _8143 = fa_cl_light(param_15);\n            int param_16 = _8143;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _8143;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _8507;\n            LightSample _8159 = fa_light_shadowed(param_17, param_18, param_19);\n            SurfaceInput _8544 = { fa_world_pos, _8507, fa_world_tangent, _8023, fa_vertex_color, _8051, gl_FrontFacing };\n            SurfaceInput param_20 = _8544;\n            Surface _8757 = { _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565, _8566, _8567, _8568, _8569, _8570, _8571 };\n            Surface param_21 = _8757;\n            LightSample param_22 = _8159;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8174 = result;\n    float3 _8175 = _8174 + _8552;\n    result = _8175;\n    float3 param_23 = _8175;\n    float3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _8184 = _549_fa_fog.w > 0.0f;\n    bool _8191;\n    if (!_8184)\n    {\n        _8191 = _549_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _8191 = _8184;\n    }\n    if (_8191)\n    {\n        bool _8207;\n        if (_8030)\n        {\n            _8207 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n        }\n        else\n        {\n            _8207 = _8030;\n        }\n        float4 _8208;\n        if (_8207)\n        {\n            _8208 = _549_fa_camera_pos_r;\n        }\n        else\n        {\n            _8208 = _549_fa_camera_pos;\n        }\n        float3 _8218 = fa_world_pos - _8208.xyz;\n        float _8224 = dot(_8218, _549_fa_fog_c.xyz);\n        bool _8228 = _549_fa_fog_c.w > 0.5f;\n        float _8229;\n        if (_8228)\n        {\n            _8229 = _8224;\n        }\n        else\n        {\n            _8229 = length(_8218);\n        }\n        float _8241 = _8229 - _549_fa_fog_b.x;\n        if (_8241 > 0.0f)\n        {\n            float _8250 = _549_fa_fog.w * _8241;\n            float tau = _8250 * _8250;\n            if (_549_fa_fog_b.y > 0.0f)\n            {\n                float _8266;\n                if (_8228)\n                {\n                    _8266 = fa_world_pos.y - (_549_fa_fog_c.y * _8224);\n                }\n                else\n                {\n                    bool _8286;\n                    if (_8030)\n                    {\n                        _8286 = gl_FragCoord.x >= _549_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8286 = _8030;\n                    }\n                    float4 _8287;\n                    if (_8286)\n                    {\n                        _8287 = _549_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8287 = _549_fa_camera_pos;\n                    }\n                    _8266 = _8287.y;\n                }\n                float _8306 = lerp(_8266, fa_world_pos.y, clamp(_549_fa_fog_b.x / _8229, 0.0f, 1.0f));\n                float _8310 = fa_world_pos.y - _8306;\n                float _8315 = _8306 - _549_fa_fog_b.z;\n                float _8320 = fa_world_pos.y - _549_fa_fog_b.z;\n                bool _8323 = _8315 <= 0.0f;\n                bool _8324 = !_8323;\n                bool _8330;\n                if (_8324)\n                {\n                    _8330 = _549_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8330 = _8323;\n                }\n                float _8331;\n                if (_8330)\n                {\n                    _8331 = _549_fa_fog_b.y;\n                }\n                else\n                {\n                    _8331 = _549_fa_fog_b.y * exp(-min(_549_fa_fog_b.w * _8315, 80.0f));\n                }\n                bool _8358;\n                if (_8324)\n                {\n                    _8358 = _549_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8358 = _8323;\n                }\n                float _8359;\n                if (_8358)\n                {\n                    _8359 = _549_fa_fog_b.y * _8315;\n                }\n                else\n                {\n                    _8359 = (_549_fa_fog_b.y * (1.0f - exp(-min(_549_fa_fog_b.w * _8315, 80.0f)))) / _549_fa_fog_b.w;\n                }\n                bool _8384 = _8320 <= 0.0f;\n                bool _8391;\n                if (!_8384)\n                {\n                    _8391 = _549_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8391 = _8384;\n                }\n                float _8392;\n                if (_8391)\n                {\n                    _8392 = _549_fa_fog_b.y * _8320;\n                }\n                else\n                {\n                    _8392 = (_549_fa_fog_b.y * (1.0f - exp(-min(_549_fa_fog_b.w * _8320, 80.0f)))) / _549_fa_fog_b.w;\n                }\n                float _8419;\n                if (abs(_8310) < 0.001000000047497451305389404296875f)\n                {\n                    _8419 = _8331;\n                }\n                else\n                {\n                    _8419 = (_8392 - _8359) / _8310;\n                }\n                tau += (_8241 * max(_8419, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_549_fa_retro.w > 0.5f)\n            {\n                f = clamp((_8229 - _549_fa_retro_b.x) / max(_549_fa_retro_b.y - _549_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _549_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _8467 = fa_tr_blend;\n    float _8471 = max(_8467, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _8471;\n    if (_8471 > 0.0f)\n    {\n        float _8477 = 1.0f - fa_tr_blend;\n        result /= _8477.xxx;\n        _8547 *= _8477;\n    }\n    if (_549_fa_retro.x > 0.0f)\n    {\n        float3 param_25 = result;\n        float3 _8494 = fa_retro_depth(param_25);\n        result = _8494;\n    }\n    fa_frag_color = float4(result, _8547);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_549",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2236",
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
            "inst_name": "_549",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2236",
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
            "inst_name": "_549",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2236",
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
            "inst_name": "_549",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2236",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _200_fa_camera_pos : packoffset(c0);\n    float4 _200_fa_ambient : packoffset(c1);\n    float4 _200_fa_base_color : packoffset(c2);\n    float4 _200_fa_emissive : packoffset(c3);\n    float4 _200_fa_model_emissive : packoffset(c4);\n    float4 _200_fa_pbr : packoffset(c5);\n    float4 _200_fa_maps : packoffset(c6);\n    float4 _200_fa_fog : packoffset(c7);\n    float4 _200_fa_fog_b : packoffset(c8);\n    float4 _200_fa_fog_c : packoffset(c9);\n    float4 _200_fa_counts : packoffset(c10);\n    float4 _200_fa_env_sky : packoffset(c11);\n    float4 _200_fa_env_horizon : packoffset(c12);\n    float4 _200_fa_time : packoffset(c13);\n    float4 _200_fa_cl_vpx : packoffset(c14);\n    float4 _200_fa_cl_vpy : packoffset(c15);\n    float4 _200_fa_cl_vpw : packoffset(c16);\n    float4 _200_fa_cl_fwd : packoffset(c17);\n    float4 _200_fa_cl_grid : packoffset(c18);\n    float4 _200_fa_cl_info : packoffset(c19);\n    float4 _200_fa_layers_a : packoffset(c20);\n    float4 _200_fa_layers_b : packoffset(c21);\n    float4 _200_fa_layers_c : packoffset(c22);\n    float4 _200_fa_layers_d : packoffset(c23);\n    float4 _200_fa_ct_a : packoffset(c24);\n    float4 _200_fa_ct_b : packoffset(c25);\n    float4 _200_fa_ct_vpx : packoffset(c26);\n    float4 _200_fa_ct_vpy : packoffset(c27);\n    float4 _200_fa_ct_vpw : packoffset(c28);\n    float4 _200_fa_ct_fwd : packoffset(c29);\n    float4 _200_fa_tr_a : packoffset(c30);\n    float4 _200_fa_tr_b : packoffset(c31);\n    float4 _200_fa_probe_sh[9] : packoffset(c32);\n    float4 _200_fa_atlas : packoffset(c41);\n    float4 _200_fa_rpa_tile : packoffset(c42);\n    float4 _200_fa_rpa_pos : packoffset(c43);\n    float4 _200_fa_rpa_bx : packoffset(c44);\n    float4 _200_fa_rpa_by : packoffset(c45);\n    float4 _200_fa_rpa_bz : packoffset(c46);\n    float4 _200_fa_rpb_tile : packoffset(c47);\n    float4 _200_fa_rpb_pos : packoffset(c48);\n    float4 _200_fa_rpb_bx : packoffset(c49);\n    float4 _200_fa_rpb_by : packoffset(c50);\n    float4 _200_fa_rpb_bz : packoffset(c51);\n    float4 _200_fa_gi : packoffset(c52);\n    float4 _200_fa_gi_px : packoffset(c53);\n    float4 _200_fa_retro : packoffset(c54);\n    float4 _200_fa_retro_b : packoffset(c55);\n    float4 _200_fa_layers_e : packoffset(c56);\n    float4 _200_fa_layers_f : packoffset(c57);\n    float4 _200_fa_leaf_a : packoffset(c58);\n    float4 _200_fa_leaf_b : packoffset(c59);\n    float4 _200_fa_weather : packoffset(c60);\n    float4 _200_fa_weather2 : packoffset(c61);\n    float4 _200_fa_weather3 : packoffset(c62);\n    float4 _200_fa_weather4 : packoffset(c63);\n    float4 _200_fa_camera_pos_r : packoffset(c64);\n    float4 _200_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _206;\n    if (_200_fa_retro_b.z > 0.5f)\n    {\n        _206 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _183 = fa_linear_to_srgb(param);\n        c = _183;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _192 = fa_srgb_to_linear(param_1);\n            c = _192;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _93 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _121 = normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _124;\n    if (i.front_facing)\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param = _200_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _259 = fa_tex_fix(param_2, param_3);\n    float4 _1021 = base_t;\n    _1021.x = _259.x;\n    _1021.y = _259.y;\n    _1021.z = _259.z;\n    base_t = _1021;\n    float4 _275 = (_1021 * _200_fa_base_color) * i.vertex_color;\n    float3 _964 = i.world_normal;\n    float2 _987 = 0.0f.xx;\n    if (_200_fa_maps.z > 0.5f)\n    {\n        float param_4 = _200_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _314 = fa_tex_fix(param_6, param_7);\n        float3 m = (_314 * 2.0f) - 1.0f.xxx;\n        bool _322 = _200_fa_layers_f.w > 0.5f;\n        bool _329;\n        if (_322)\n        {\n            _329 = _200_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _329 = _322;\n        }\n        if (_329)\n        {\n            _987 = m.xy;\n        }\n        else\n        {\n            float3 _338 = m;\n            float2 _340 = _338.xy * _200_fa_maps.x;\n            float3 _1029 = _338;\n            _1029.x = _340.x;\n            _1029.y = _340.y;\n            m = _1029;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1029;\n            _964 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param_10 = _200_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _371 = fa_tex_fix(param_12, param_13);\n    float4 _1032 = mrt;\n    _1032.x = _371.x;\n    _1032.y = _371.y;\n    _1032.z = _371.z;\n    mrt = _1032;\n    float4 _403 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w);\n    float param_14 = _200_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _403.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _415 = fa_tex_fix(param_16, param_17);\n    float param_18 = _200_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _200_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _447 = fa_tex_fix(param_20, param_21);\n    float _969 = _200_fa_layers_a.x;\n    float _970 = _200_fa_layers_a.y;\n    float _973 = _200_fa_layers_a.z;\n    float _972 = _200_fa_layers_b.w;\n    float _975 = _200_fa_layers_c.x;\n    if (_200_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_200_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _969 *= _415.y;\n            _970 *= _415.z;\n            _972 *= _403.w;\n        }\n        if (_200_fa_layers_c.z > 1.5f)\n        {\n            _973 *= mrt.x;\n            _975 *= mrt.w;\n        }\n    }\n    Surface _1014 = { _275.xyz, _275.w, _964, clamp(_200_fa_pbr.x * _371.z, 0.0f, 1.0f), clamp(_200_fa_pbr.y * _371.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_200_fa_maps.y * (_415.x - 1.0f)), _200_fa_emissive.xyz + (_200_fa_model_emissive.xyz * _447), _969, _970, _200_fa_layers_b.xyz, _972, _973, _200_fa_layers_a.w, _975, _200_fa_layers_c.y, _200_fa_layers_d.xyz, _200_fa_tr_a.x, _200_fa_tr_a.y, _200_fa_tr_b.xyz, _200_fa_tr_a.z, _200_fa_layers_e.x, _200_fa_layers_e.y, _200_fa_layers_e.z, _200_fa_layers_f.xyz, _200_fa_layers_e.w, _987 };\n    return _1014;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _835 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _835 = -_835;\n    }\n    float2 param = fa_uv;\n    float2 _617 = fa_retro_uv(param);\n    bool _625 = _200_fa_stereo_px.x > 0.0f;\n    bool _633;\n    if (_625)\n    {\n        _633 = gl_FragCoord.x >= _200_fa_stereo_px.x;\n    }\n    else\n    {\n        _633 = _625;\n    }\n    float4 _634;\n    if (_633)\n    {\n        _634 = _200_fa_camera_pos_r;\n    }\n    else\n    {\n        _634 = _200_fa_camera_pos;\n    }\n    float3 _647 = normalize(_634.xyz - fa_world_pos);\n    SurfaceInput _848 = { fa_world_pos, _835, fa_world_tangent, _617, fa_vertex_color, _647, gl_FrontFacing };\n    SurfaceInput param_1 = _848;\n    SurfaceInput _856 = { fa_world_pos, _835, fa_world_tangent, _617, fa_vertex_color, _647, gl_FrontFacing };\n    SurfaceInput param_2 = _856;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _662 = normalize(param_3.normal);\n    float3 _677 = normalize(float3(dot(fa_pre_r0, _662), dot(fa_pre_r1, _662), dot(fa_pre_r2, _662)));\n    float _689 = _677.z;\n    float2 e = _677.xy / ((abs(_677.x) + abs(_677.y)) + abs(_689)).xx;\n    if (_689 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _732 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _739;\n    if (_732)\n    {\n        _739 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _739 = _732;\n    }\n    if (_739)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
            "inst_name": "_200",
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
