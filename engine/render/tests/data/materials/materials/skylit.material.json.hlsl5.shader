{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _411 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _411;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _418 = _278.world_pos;\n    fa_world_pos = _418;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = mul(float4(_418, 1.0f), _57_fa_view_proj);\n    float4 _307 = fa_retro_snap(param_6);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4778[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _516_fa_camera_pos : packoffset(c0);\n    float4 _516_fa_ambient : packoffset(c1);\n    float4 _516_fa_base_color : packoffset(c2);\n    float4 _516_fa_emissive : packoffset(c3);\n    float4 _516_fa_model_emissive : packoffset(c4);\n    float4 _516_fa_pbr : packoffset(c5);\n    float4 _516_fa_maps : packoffset(c6);\n    float4 _516_fa_fog : packoffset(c7);\n    float4 _516_fa_fog_b : packoffset(c8);\n    float4 _516_fa_fog_c : packoffset(c9);\n    float4 _516_fa_counts : packoffset(c10);\n    float4 _516_fa_env_sky : packoffset(c11);\n    float4 _516_fa_env_horizon : packoffset(c12);\n    float4 _516_fa_time : packoffset(c13);\n    float4 _516_fa_cl_vpx : packoffset(c14);\n    float4 _516_fa_cl_vpy : packoffset(c15);\n    float4 _516_fa_cl_vpw : packoffset(c16);\n    float4 _516_fa_cl_fwd : packoffset(c17);\n    float4 _516_fa_cl_grid : packoffset(c18);\n    float4 _516_fa_cl_info : packoffset(c19);\n    float4 _516_fa_layers_a : packoffset(c20);\n    float4 _516_fa_layers_b : packoffset(c21);\n    float4 _516_fa_layers_c : packoffset(c22);\n    float4 _516_fa_layers_d : packoffset(c23);\n    float4 _516_fa_ct_a : packoffset(c24);\n    float4 _516_fa_ct_b : packoffset(c25);\n    float4 _516_fa_ct_vpx : packoffset(c26);\n    float4 _516_fa_ct_vpy : packoffset(c27);\n    float4 _516_fa_ct_vpw : packoffset(c28);\n    float4 _516_fa_ct_fwd : packoffset(c29);\n    float4 _516_fa_tr_a : packoffset(c30);\n    float4 _516_fa_tr_b : packoffset(c31);\n    float4 _516_fa_probe_sh[9] : packoffset(c32);\n    float4 _516_fa_atlas : packoffset(c41);\n    float4 _516_fa_rpa_tile : packoffset(c42);\n    float4 _516_fa_rpa_pos : packoffset(c43);\n    float4 _516_fa_rpa_bx : packoffset(c44);\n    float4 _516_fa_rpa_by : packoffset(c45);\n    float4 _516_fa_rpa_bz : packoffset(c46);\n    float4 _516_fa_rpb_tile : packoffset(c47);\n    float4 _516_fa_rpb_pos : packoffset(c48);\n    float4 _516_fa_rpb_bx : packoffset(c49);\n    float4 _516_fa_rpb_by : packoffset(c50);\n    float4 _516_fa_rpb_bz : packoffset(c51);\n    float4 _516_fa_gi : packoffset(c52);\n    float4 _516_fa_gi_px : packoffset(c53);\n    float4 _516_fa_retro : packoffset(c54);\n    float4 _516_fa_retro_b : packoffset(c55);\n    float4 _516_fa_layers_e : packoffset(c56);\n    float4 _516_fa_layers_f : packoffset(c57);\n    float4 _516_fa_weather : packoffset(c58);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2168_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2168_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2168_fa_shadow_info[4] : packoffset(c20);\n    float4 _2168_fa_shadow_split : packoffset(c24);\n    float4 _2168_fa_shadow_cfg : packoffset(c25);\n    float4 _2168_fa_shadow_bias : packoffset(c26);\n    float4 _2168_fa_shadow_eye : packoffset(c27);\n    float4 _2168_fa_shadow_fwd : packoffset(c28);\n    float4 _2168_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6001;\n    if (_516_fa_retro_b.z > 0.5f)\n    {\n        _6001 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6001 = uv;\n    }\n    return _6001;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1444 = _516_fa_cl_info.x < 0.0f;\n    bool _1451;\n    if (!_1444)\n    {\n        _1451 = _516_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1451 = _1444;\n    }\n    bool _1459;\n    if (!_1451)\n    {\n        _1459 = _516_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1459 = _1451;\n    }\n    bool _1466;\n    if (!_1459)\n    {\n        _1466 = _516_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1466 = _1459;\n    }\n    bool _1473;\n    if (!_1466)\n    {\n        _1473 = _516_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1473 = _1466;\n    }\n    if (_1473)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1483 = float4(world_pos, 1.0f);\n    float _1489 = dot(_516_fa_cl_vpw, _1483);\n    if (!(_1489 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1511 = float2(dot(_516_fa_cl_vpx, _1483), dot(_516_fa_cl_vpy, _1483)) / _1489.xx;\n    int _1515 = int(_516_fa_cl_grid.x);\n    int _1519 = int(_516_fa_cl_grid.y);\n    int param = (int(_516_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_516_fa_cl_fwd.xyz, world_pos) + _516_fa_cl_fwd.w, _516_fa_cl_grid.w) / _516_fa_cl_grid.w) * _516_fa_cl_grid.z)), 0, int(_516_fa_cl_info.y) - 1) * _1519) + clamp(int(floor(((_1511.y * 0.5f) + 0.5f) * _516_fa_cl_grid.y)), 0, _1519 - 1)) * _1515)) + clamp(int(floor(((_1511.x * 0.5f) + 0.5f) * _516_fa_cl_grid.x)), 0, _1515 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1595 = fa_cluster_texel(param);\n    return int2(int(_1595.x), int(_1595.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5744 = dot(_516_fa_ct_fwd.xyz, world_pos) + _516_fa_ct_fwd.w;\n    float _5747 = fwidth(_5744);\n    bool _5750 = _516_fa_ct_b.y > 0.5f;\n    bool _5757;\n    if (!_5750)\n    {\n        _5757 = _516_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5757 = _5750;\n    }\n    if (_5757)\n    {\n        fa_rt_slope = min(1.5f * _5747, 0.100000001490116119384765625f * _5744);\n    }\n    fa_cl_ndir = int(_516_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5773 = fa_cluster_lookup(param);\n    fa_cl_slot = _5773.x;\n    fa_cl_local = _5773.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _5985 = fa_linear_to_srgb(param);\n        c = _5985;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _5993 = fa_srgb_to_linear(param_1);\n            c = _5993;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _399;\n    if (i.front_facing)\n    {\n        _399 = i.world_normal;\n    }\n    else\n    {\n        _399 = -i.world_normal;\n    }\n    float3 _423 = normalize(i.world_tangent.xyz - (_399 * dot(_399, i.world_tangent.xyz)));\n    float3 _450 = normalize(((_423 * m.x) + ((cross(_399, _423) * i.world_tangent.w) * m.y)) + (_399 * m.z));\n    float3 _453;\n    if (i.front_facing)\n    {\n        _453 = _450;\n    }\n    else\n    {\n        _453 = -_450;\n    }\n    return _453;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _516_fa_env_horizon.w);\n    float param = _516_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6133 = fa_tex_fix(param_2, param_3);\n    float4 _8436 = base_t;\n    _8436.x = _6133.x;\n    _8436.y = _6133.y;\n    _8436.z = _6133.z;\n    base_t = _8436;\n    float4 _6147 = (_8436 * _516_fa_base_color) * i.vertex_color;\n    float3 _8198 = i.world_normal;\n    float2 _8221 = 0.0f.xx;\n    if (_516_fa_maps.z > 0.5f)\n    {\n        float param_4 = _516_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _516_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6183 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6183 * 2.0f) - 1.0f.xxx;\n        bool _6190 = _516_fa_layers_f.w > 0.5f;\n        bool _6197;\n        if (_6190)\n        {\n            _6197 = _516_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6197 = _6190;\n        }\n        if (_6197)\n        {\n            _8221 = m.xy;\n        }\n        else\n        {\n            float3 _6206 = m;\n            float2 _6208 = _6206.xy * _516_fa_maps.x;\n            float3 _8444 = _6206;\n            _8444.x = _6208.x;\n            _8444.y = _6208.y;\n            m = _8444;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8444;\n            _8198 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _516_fa_env_horizon.w);\n    float param_10 = _516_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6238 = fa_tex_fix(param_12, param_13);\n    float4 _8447 = mrt;\n    _8447.x = _6238.x;\n    _8447.y = _6238.y;\n    _8447.z = _6238.z;\n    mrt = _8447;\n    float4 _6268 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _516_fa_env_horizon.w);\n    float param_14 = _516_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6268.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6279 = fa_tex_fix(param_16, param_17);\n    float param_18 = _516_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _516_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6311 = fa_tex_fix(param_20, param_21);\n    float _8203 = _516_fa_layers_a.x;\n    float _8204 = _516_fa_layers_a.y;\n    float _8207 = _516_fa_layers_a.z;\n    float _8206 = _516_fa_layers_b.w;\n    float _8209 = _516_fa_layers_c.x;\n    if (_516_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_516_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _8203 *= _6279.y;\n            _8204 *= _6279.z;\n            _8206 *= _6268.w;\n        }\n        if (_516_fa_layers_c.z > 1.5f)\n        {\n            _8207 *= mrt.x;\n            _8209 *= mrt.w;\n        }\n    }\n    Surface _8248 = { _6147.xyz, _6147.w, _8198, clamp(_516_fa_pbr.x * _6238.z, 0.0f, 1.0f), clamp(_516_fa_pbr.y * _6238.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_516_fa_maps.y * (_6279.x - 1.0f)), _516_fa_emissive.xyz + (_516_fa_model_emissive.xyz * _6311), _8203, _8204, _516_fa_layers_b.xyz, _8206, _8207, _516_fa_layers_a.w, _8209, _516_fa_layers_c.y, _516_fa_layers_d.xyz, _516_fa_tr_a.x, _516_fa_tr_a.y, _516_fa_tr_b.xyz, _516_fa_tr_a.z, _516_fa_layers_e.x, _516_fa_layers_e.y, _516_fa_layers_e.z, _516_fa_layers_f.xyz, _516_fa_layers_e.w, _8221 };\n    return _8248;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1675 = rect.zw - rect.xy;\n    float2 _1679 = _1675 * atlas;\n    float2 _1683 = ddx * _1679;\n    float2 _1687 = ddy * _1679;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1675), clamp(0.5f * log2(max(max(dot(_1683, _1683), dot(_1687, _1687)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1720 = _516_fa_counts.y < 0.5f;\n    bool _1727;\n    if (!_1720)\n    {\n        _1727 = _516_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1727 = _1720;\n    }\n    if (_1727)\n    {\n        return;\n    }\n    float3 _1733 = ddx(world_pos);\n    float3 _1736 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1740 = fa_cluster_texel(param);\n    int _1744 = int(_1740.w);\n    if (_1744 < 1)\n    {\n        return;\n    }\n    int _1754 = int(_516_fa_counts.y + 0.5f);\n    int param_1 = _1754;\n    float4 _1758 = fa_light_texel(param_1);\n    float2 _1761 = _1758.yz;\n    int _1765 = int(_1758.w);\n    int param_2 = _1754 + 1;\n    float4 _1770 = fa_light_texel(param_2);\n    float _1771 = _1770.x;\n    int _1777 = int(_516_fa_counts.w + 0.5f) - 1;\n    int _1781 = int(_1740.z);\n    float3 _2046;\n    for (int k = 0; k < _1744; k++)\n    {\n        int _1794 = _1781 + k;\n        int param_3 = _1765 + (_1794 >> 2);\n        int _1811 = (_1754 + 2) + (int(fa_light_texel(param_3)[_1794 & 3]) * 7);\n        int param_4 = _1811 + 6;\n        float4 _1816 = fa_light_texel(param_4);\n        if (((int(_1816.w + 0.5f) >> _1777) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1811;\n        float4 _1831 = fa_light_texel(param_5);\n        int param_6 = _1811 + 1;\n        float4 _1836 = fa_light_texel(param_6);\n        int param_7 = _1811 + 2;\n        float4 _1841 = fa_light_texel(param_7);\n        float3 _1844 = _1831.xyz;\n        float _1849 = dot(_1844, world_pos) + _1831.w;\n        float3 _1851 = _1836.xyz;\n        float _1856 = dot(_1851, world_pos) + _1836.w;\n        float3 _1858 = _1841.xyz;\n        float _1863 = dot(_1858, world_pos) + _1841.w;\n        bool _1868 = abs(_1849) > 0.5f;\n        bool _1876;\n        if (!_1868)\n        {\n            _1876 = abs(_1856) > 0.5f;\n        }\n        else\n        {\n            _1876 = _1868;\n        }\n        bool _1884;\n        if (!_1876)\n        {\n            _1884 = abs(_1863) > 0.5f;\n        }\n        else\n        {\n            _1884 = _1876;\n        }\n        if (_1884)\n        {\n            continue;\n        }\n        float _1899 = clamp(dot(geo_normal, normalize(_1858)) * _1816.z, 0.0f, 1.0f);\n        if (_1899 <= 0.0f)\n        {\n            continue;\n        }\n        float _1919 = (clamp((0.5f - abs(_1863)) * 10.0f, 0.0f, 1.0f) * _1899) * _1816.x;\n        float2 _1927 = float2(_1849 + 0.5f, 0.5f - _1856);\n        float2 _1937 = float2(dot(_1844, _1733), dot(_1851, _1733));\n        float2 _1947 = float2(dot(_1844, _1736), dot(_1851, _1736));\n        int param_8 = _1811 + 5;\n        float4 _1952 = fa_light_texel(param_8);\n        int param_9 = _1811 + 3;\n        float4 _1957 = fa_light_texel(param_9);\n        int param_10 = _1811 + 4;\n        float4 _1962 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1952.xyz;\n        bool _1972 = _1957.z > _1957.x;\n        if (_1972)\n        {\n            float4 param_11 = _1957;\n            float2 param_12 = _1927;\n            float2 param_13 = _1761;\n            float2 param_14 = _1937;\n            float2 param_15 = _1947;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1771 > 0.5f) && (_1771 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1998 = fa_dc_to_linear(param_16);\n                float4 _8298 = tx;\n                _8298.x = _1998.x;\n                _8298.y = _1998.y;\n                _8298.z = _1998.z;\n                tx = _8298;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1919 * tex_a) * _1952.w, 0.0f, 1.0f).xxx);\n        if (_1962.z > _1962.x)\n        {\n            float4 param_17 = _1962;\n            float2 param_18 = _1927;\n            float2 param_19 = _1761;\n            float2 param_20 = _1937;\n            float2 param_21 = _1947;\n            float4 _2042 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1771 > 1.5f)\n            {\n                float3 param_22 = _2042.xyz;\n                float3 _2052 = fa_dc_to_srgb(param_22);\n                _2046 = _2052;\n            }\n            else\n            {\n                _2046 = _2042.xyz;\n            }\n            float3 _2061 = (_2046 * 2.0f) - 1.0f.xxx;\n            float2 _2066 = _2061.xy * _1816.y;\n            float3 _2088 = (normalize(_1844) * _2066.x) + (normalize(_1851) * _2066.y);\n            float3 _2091 = normalize(normal);\n            normal = normalize(lerp(_2091, normalize((_2091 * max(_2061.z, 0.0500000007450580596923828125f)) + (_2088 - (_2091 * dot(_2091, _2088)))), clamp(_1919 * (_1972 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nvoid fa_apply_weather(inout Surface s)\n{\n    float _6427 = clamp(_516_fa_weather.x, 0.0f, 1.0f);\n    float _6431 = clamp(_516_fa_weather.y, 0.0f, 1.0f);\n    if ((_6427 <= 0.0f) && (_6431 <= 0.0f))\n    {\n        return;\n    }\n    float3 _6443 = s.normal;\n    float _6447 = _6431 * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_6443).y);\n    float _6450 = s.metallic;\n    float _6452 = 1.0f - clamp(_6450, 0.0f, 1.0f);\n    float _6456 = 1.0f - _6447;\n    float _6457 = _6427 * _6456;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _6457) * _6452));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _6457);\n    float _6480 = (0.300000011920928955078125f * _6457) * _6452;\n    if (_6480 > s.clearcoat)\n    {\n        s.clearcoat = _6480;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    s.albedo = lerp(s.albedo, ((_516_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_6447 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _6456;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _6447);\n    s.clearcoat *= _6456;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3917_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3917_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_516_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3858 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3858;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_516_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4514 = (1.0f - _516_fa_rpa_tile.w) - _516_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4519 = _516_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4514 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4519)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _516_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4514;\n            }\n        }\n        else\n        {\n            amb = _516_fa_ambient.xyz * _4514;\n        }\n    }\n    bool _4570 = _516_fa_rpa_tile.w > 0.0f;\n    if (_4570)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _516_fa_rpa_tile.xy;\n            float param_4 = _516_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _516_fa_rpa_tile.w);\n        }\n    }\n    bool _4601 = _516_fa_rpb_tile.w > 0.0f;\n    if (_4601)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _516_fa_rpb_tile.xy;\n            float param_7 = _516_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _516_fa_rpb_tile.w);\n        }\n    }\n    if ((_4519 || _4570) || _4601)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3878 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3881 = _3878.x;\n    float _3883 = _3878.z;\n    float2 e = float2(_3881, _3883);\n    if (_3878.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3883)) * ((_3881 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3881)) * ((_3883 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _6536 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _6541 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _6546 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _6551 = fa_light_texel(param_3);\n    bool _6554 = _6551.z < 0.5f;\n    bool _6562;\n    if (!_6554)\n    {\n        _6562 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _6562 = _6554;\n    }\n    if (_6562)\n    {\n        return 0.0f.xxx;\n    }\n    float _6569 = max(_6536.w, 9.9999997473787516355514526367188e-05f);\n    float3 _6572 = _6541.xyz;\n    float3 _6576 = _6536.xyz;\n    float3 _6580 = (fa_world_pos - _6576) / _6569.xxx;\n    float3 _6589 = min(_6580 + 0.5f.xxx, (_6572 - 0.5f.xxx) - _6580);\n    float _6598 = min(_6589.x, min(_6589.y, _6589.z));\n    if (!(_6598 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _6613 = _6572 - 1.0f.xxx;\n    float3 _6614 = clamp(_6580, 0.0f.xxx, _6613);\n    float3 _6622 = min(floor(_6614), max(_6572 - 2.0f.xxx, 0.0f.xxx));\n    float3 _6626 = _6614 - _6622;\n    float3 _6637 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _6569));\n    int _6642 = int(_6546.y + 0.5f);\n    float _6647 = 0.3257350027561187744140625f * n.y;\n    float _6651 = 0.3257350027561187744140625f * n.z;\n    float _6655 = 0.3257350027561187744140625f * n.x;\n    float _6662 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _6669 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _6678 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _6685 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _6698 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _6705 = 8 + int(_6551.w);\n    float _6732;\n    float _6745;\n    float _6759;\n    for (int k = 0; k < _6705; k++)\n    {\n        float _6718 = float(k & 1);\n        float _6722 = float((k >> 1) & 1);\n        float _6726 = float((k >> 2) & 1);\n        if (_6718 > 0.5f)\n        {\n            _6732 = _6626.x;\n        }\n        else\n        {\n            _6732 = 1.0f - _6626.x;\n        }\n        if (_6722 > 0.5f)\n        {\n            _6745 = _6626.y;\n        }\n        else\n        {\n            _6745 = 1.0f - _6626.y;\n        }\n        if (_6726 > 0.5f)\n        {\n            _6759 = _6626.z;\n        }\n        else\n        {\n            _6759 = 1.0f - _6626.z;\n        }\n        float _6769 = (_6732 * _6745) * _6759;\n        if (!(_6769 > 0.0f))\n        {\n            continue;\n        }\n        float3 _6782 = min(_6622 + float3(_6718, _6722, _6726), _6613);\n        int _6802 = int(((_6546.x + _6782.x) + (_6541.x * (_6782.y + (_6541.y * _6782.z)))) + 0.5f);\n        float2 _6817 = float2(float(_6802 % _6642) * 10.0f, 1024.0f + (float(_6802 / _6642) * 11.0f));\n        float2 param_4 = _6817 + float2(9.5f, 10.5f);\n        float4 _6825 = fa_gi_fetch(param_4);\n        bool _6828 = _6825.y < 0.5f;\n        bool _6837;\n        if (!_6828)\n        {\n            _6837 = _6825.x > _6551.y;\n        }\n        else\n        {\n            _6837 = _6828;\n        }\n        if (_6837)\n        {\n            continue;\n        }\n        float3 _6849 = _6637 - (_6576 + (_6782 * _6569));\n        float _6852 = length(_6849);\n        float3 _6858 = _6849 / max(_6852, 9.9999997473787516355514526367188e-05f).xxx;\n        float _6868 = max(9.9999997473787516355514526367188e-05f, (dot(-_6858, n) + 1.0f) * 0.5f);\n        float w = _6769 * (_6868 * _6868);\n        float3 param_5 = _6858;\n        float2 param_6 = (_6817 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _6887 = fa_gi_fetch(param_6);\n        float _6894 = _6852 / max(_6546.z, 9.9999997473787516355514526367188e-05f);\n        float _6897 = _6887.x;\n        if (_6894 > _6897)\n        {\n            float _6910 = max(_6887.y - (_6897 * _6897), 0.0f);\n            float _6915 = _6894 - _6897;\n            float _6924 = _6910 / max(_6910 + (_6915 * _6915), 9.9999999600419720025001879548654e-13f);\n            w *= ((_6924 * _6924) * _6924);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _6817 + float2(0.5f, 10.5f);\n        float2 param_8 = _6817 + float2(1.5f, 10.5f);\n        float2 param_9 = _6817 + float2(2.5f, 10.5f);\n        float2 param_10 = _6817 + float2(3.5f, 10.5f);\n        float2 param_11 = _6817 + float2(4.5f, 10.5f);\n        float2 param_12 = _6817 + float2(5.5f, 10.5f);\n        float2 param_13 = _6817 + float2(6.5f, 10.5f);\n        float2 param_14 = _6817 + float2(7.5f, 10.5f);\n        float2 param_15 = _6817 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _6647)) + (fa_gi_fetch(param_9).xyz * _6651)) + (fa_gi_fetch(param_10).xyz * _6655)) + (fa_gi_fetch(param_11).xyz * _6662)) + (fa_gi_fetch(param_12).xyz * _6669)) + (fa_gi_fetch(param_13).xyz * _6678)) + (fa_gi_fetch(param_14).xyz * _6685)) + (fa_gi_fetch(param_15).xyz * _6698)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_6598 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _7050;\n    if (_516_fa_gi.z > 0.5f)\n    {\n        _7050 = _6551.x;\n    }\n    else\n    {\n        _7050 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_6546.w * _7050);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _7074 = normalize(_516_fa_camera_pos.xyz - fa_world_pos);\n    int _7079 = int(_516_fa_gi.x + 0.5f);\n    int _7084 = int(_516_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _7084) && (k < 8); k++)\n    {\n        int param = _7079 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7074;\n        float3 _7109 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7114 = param_3 * left;\n        acc += (_7109 * _7114);\n        left -= _7114;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_516_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7143 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7143;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_516_fa_gi_px.x > 0.5f)\n    {\n        float4 _7185 = float4(fa_world_pos, 1.0f);\n        float2 _7204 = float2(dot(_516_fa_ct_vpx, _7185), dot(_516_fa_ct_vpy, _7185)) / max(dot(_516_fa_ct_vpw, _7185), 9.9999997473787516355514526367188e-05f).xx;\n        float _7213;\n        if (_516_fa_ct_a.y > 0.5f)\n        {\n            _7213 = (_7204.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7213 = 0.5f - (_7204.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_7204.x * 0.5f) + 0.5f, _7213) * _516_fa_ct_a.zw), int2(0, 0), int2(_516_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_516_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _516_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_516_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4703 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4711 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4714 = int(_4703);\n    int _4717 = int(_4711);\n    float _4727 = _4711 - float(_4717);\n    int _4782 = (_4714 * 9) + _4717;\n    int _4802 = ((_4714 + 1) * 9) + _4717;\n    return lerp(lerp(_4778[_4782], _4778[_4782 + 1], _4727), lerp(_4778[_4802], _4778[_4802 + 1], _4727), _4703 - float(_4714));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _8022 = false;\n    float _8023 = 1.0f;\n    float _8024 = 1.0f;\n    float _8025 = 1.0f;\n    float _8026 = 0.0f;\n    float _8027 = 0.0f;\n    float _8028 = 0.0f;\n    float _8029 = 0.0f;\n    float _8031 = 1.0f;\n    bool _8032 = false;\n    float3 _8033 = 0.0f.xxx;\n    float _8034 = 1.0f;\n    float _8035 = 1.0f;\n    float _8036 = 1.0f;\n    float _8037 = 0.0f;\n    float _8038 = 0.0f;\n    float3 _8039 = float3(1.0f, 0.0f, 0.0f);\n    float3 _8040 = float3(0.0f, 0.0f, 1.0f);\n    float _8041 = 1.0f;\n    float _8042 = 1.0f;\n    bool _8043 = false;\n    float _8044 = 0.0f;\n    float3 _8045 = float3(1.0f, 0.0f, 0.0f);\n    float _8046 = 0.0f;\n    float _8047 = 0.0f;\n    float3 _8048 = 1.0f.xxx;\n    float _8049 = 0.0f;\n    float _4862 = clamp(s.specular, 0.0f, 1.0f);\n    float _4866 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4871 = (_4862 != 1.0f) || (_4866 != 1.5f);\n    bool _4880;\n    if (!_4871)\n    {\n        _4880 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _4880 = _4871;\n    }\n    if (_4880)\n    {\n        float _4888 = (_4866 - 1.0f) / (_4866 + 1.0f);\n        f0 = lerp(min((_4888 * _4888).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4862, s.albedo, metallic.xxx);\n        _8023 = lerp(_4862, 1.0f, metallic);\n        _8022 = true;\n    }\n    float _4915 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_4915 > 0.0f)\n    {\n        float _4923 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _8026 = _4915;\n        _8027 = _4923;\n        float _4930 = _4923 * _4923;\n        _8028 = _4930;\n        _8029 = _4930 * _4930;\n        float _4942 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _8031 = _4942;\n        _8024 = 1.0f - (_4915 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _4942, 0.0f, 1.0f), 5.0f))));\n        _8022 = true;\n    }\n    float3 _4961 = max(s.sheen_color, 0.0f.xxx);\n    float _4970 = max(_4961.x, max(_4961.y, _4961.z));\n    if (_4970 > 0.0f)\n    {\n        float _4978 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _8032 = true;\n        _8033 = _4961;\n        _8034 = _4978;\n        _8035 = _4978 * _4978;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _4978;\n        float _4995 = fa_sheen_albedo(param, param_1);\n        _8037 = _4995;\n        _8036 = 1.0f - min(_4970 * _4995, 1.0f);\n        _8022 = true;\n    }\n    _8025 = _8024 * _8036;\n    float _5014 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5014 != 0.0f)\n    {\n        float3 _5029 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5029;\n        if (dot(_5029, _5029) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5041 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5041.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5041.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5041.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5045 = t;\n        float3 _5046 = normalize(_5045);\n        t = _5046;\n        float3 _5071 = normalize((_5046 * cos(s.anisotropy_rotation)) + ((cross(n, _5046) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _8039 = _5071;\n        _8040 = cross(n, _5071);\n        float _5081 = roughness * roughness;\n        float _5087 = lerp(_5081, 1.0f, _5014 * _5014);\n        bool _5089 = _5014 > 0.0f;\n        _8041 = _5089 ? _5087 : _5081;\n        _8042 = _5089 ? _5081 : _5087;\n        _8038 = _5014;\n        _8022 = true;\n    }\n    float _5106 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5106 > 0.0f)\n    {\n        float3 _5121 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5121;\n        if (dot(_5121, _5121) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5132 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5132.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5132.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5132.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5136 = t_1;\n        float3 _5137 = normalize(_5136);\n        t_1 = _5137;\n        float3 _5146 = cross(n, _5137) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _8045 = normalize((t_1 * s.hair_flow.x) + (_5146 * s.hair_flow.y));\n        }\n        else\n        {\n            _8045 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5146 * sin(s.anisotropy_rotation)));\n        }\n        _8043 = true;\n        _8044 = _5106;\n        _8046 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _8047 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _8048 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _8049 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5106;\n        _8022 = true;\n    }\n    FaLayers _8078 = { _8022, _8023, _8024, _8025, _8026, _8027, _8028, _8029, i.world_normal, _8031, _8032, _8033, _8034, _8035, _8036, _8037, _8038, _8039, _8040, _8041, _8042, _8043, _8044, _8045, _8046, _8047, _8048, _8049 };\n    return _8078;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4667 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4670 = _4667.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4670 * _4670, exp2((-9.27999973297119140625f) * ndv)) * _4670) + _4667.y)) + _4667.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4098 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4105 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4112 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4118 = dot(bx.xyz, d);\n    float _4122 = dot(by.xyz, d);\n    float _4126 = dot(bz.xyz, d);\n    float _4132;\n    if (_4118 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4132 = (1.0f - _4098) / _4118;\n    }\n    else\n    {\n        float _4146;\n        if (_4118 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4146 = ((-1.0f) - _4098) / _4118;\n        }\n        else\n        {\n            _4146 = 1000000015047466219876688855040.0f;\n        }\n        _4132 = _4146;\n    }\n    float tx = _4132;\n    float _4163;\n    if (_4122 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4163 = (1.0f - _4105) / _4122;\n    }\n    else\n    {\n        float _4176;\n        if (_4122 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4176 = ((-1.0f) - _4105) / _4122;\n        }\n        else\n        {\n            _4176 = 1000000015047466219876688855040.0f;\n        }\n        _4163 = _4176;\n    }\n    float ty = _4163;\n    float _4192;\n    if (_4126 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4192 = (1.0f - _4112) / _4126;\n    }\n    else\n    {\n        float _4205;\n        if (_4126 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4205 = ((-1.0f) - _4112) / _4126;\n        }\n        else\n        {\n            _4205 = 1000000015047466219876688855040.0f;\n        }\n        _4192 = _4205;\n    }\n    float _4217 = tx;\n    float _4220 = (_4217 > 0.0f) ? _4217 : 1000000015047466219876688855040.0f;\n    tx = _4220;\n    float _4221 = ty;\n    float _4224 = (_4221 > 0.0f) ? _4221 : 1000000015047466219876688855040.0f;\n    ty = _4224;\n    float _4234 = min(_4220, min(_4224, (_4192 > 0.0f) ? _4192 : 1000000015047466219876688855040.0f));\n    if (_4234 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4250 = (fa_world_pos + (d * _4234)) - posw.xyz;\n    float3 _4255;\n    if (dot(_4250, _4250) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4255 = normalize(_4250);\n    }\n    else\n    {\n        _4255 = d;\n    }\n    return _4255;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _3930;\n    if (lv == 0)\n    {\n        _3930 = 0.0f;\n    }\n    else\n    {\n        _3930 = res + 2.0f;\n    }\n    float _3940;\n    if (lv == 0)\n    {\n        _3940 = 0.0f;\n    }\n    else\n    {\n        _3940 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_3930, _3940)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _3986;\n    if (res > 64.5f)\n    {\n        _3986 = 5.0f;\n    }\n    else\n    {\n        _3986 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4001 = clamp(rough, 0.0f, 1.0f) * (_3986 - 1.0f);\n    int _4008 = int(min(floor(_4001), _3986 - 2.0f));\n    float _4013 = _4001 - float(_4008);\n    float3 param = d;\n    float2 _4017 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4008;\n    float2 param_4 = _4017;\n    float3 _4027 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4013 < 0.00200000009499490261077880859375f)\n    {\n        return _4027;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4008 + 1;\n    float2 param_8 = _4017;\n    return lerp(_4027, fa_probe_level(param_5, param_6, param_7, param_8), _4013.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4281 = (1.0f - _516_fa_rpa_tile.w) - _516_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4285 = _4281 > 0.0005000000237487256526947021484375f;\n    bool _4292;\n    if (_4285)\n    {\n        _4292 = _516_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4292 = _4285;\n    }\n    if (_4292)\n    {\n        float _4298 = rough * rough;\n        float _4329 = 0.60000002384185791015625f * _4298;\n        outc = lerp(lerp(_516_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_516_fa_env_horizon.xyz, _516_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4298)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4329, 0.0500000007450580596923828125f + _4329, d.y).xxx), ((_516_fa_env_sky.xyz + _516_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4298 * 0.60000002384185791015625f).xxx) * _4281;\n    }\n    float4 _4393;\n    float4 _4414;\n    float4 _4428;\n    float4 _4442;\n    float4 _4456;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _516_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4281;\n        bool _4383;\n        if (_4285)\n        {\n            _4383 = _516_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4383 = _4285;\n        }\n        bool run = _4383;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4393 = _516_fa_rpa_tile;\n            }\n            else\n            {\n                _4393 = _516_fa_rpb_tile;\n            }\n            origin = _4393.xy;\n            res = _4393.z;\n            wgt = _4393.w;\n            run = _4393.w > 0.0f;\n            if (t == 1)\n            {\n                _4414 = _516_fa_rpa_pos;\n            }\n            else\n            {\n                _4414 = _516_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4428 = _516_fa_rpa_bx;\n            }\n            else\n            {\n                _4428 = _516_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4442 = _516_fa_rpa_by;\n            }\n            else\n            {\n                _4442 = _516_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4456 = _516_fa_rpa_bz;\n            }\n            else\n            {\n                _4456 = _516_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4414;\n                float4 param_2 = _4428;\n                float4 param_3 = _4442;\n                float4 param_4 = _4456;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5225 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5225, _5225) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5225), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5253;\n            if (L.aniso >= 0.0f)\n            {\n                _5253 = L.b;\n            }\n            else\n            {\n                _5253 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5253, v), _5253), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5284 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5284.x) + (L.f90.xxx * _5284.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5354 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5354.x) + _5354.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5405 = clamp(s.metallic, 0.0f, 1.0f);\n    float _5409 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _5420 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5420;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5405;\n    float param_5 = _5409;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _5405.xxx);\n    FaLayers _5437 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5437;\n    float3 param_8 = _5420;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5409;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_516_fa_cl_info.x) + int(_516_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_516_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5714;\n    if (fa_lm.z > 0.5f)\n    {\n        _5714 = 0.0f;\n    }\n    else\n    {\n        _5714 = 1.0f - clamp(_516_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5725 = _5714 < 1.0f;\n    bool _5731;\n    if (_5725)\n    {\n        int param = li;\n        _5731 = fa_light_baked(param);\n    }\n    else\n    {\n        _5731 = _5725;\n    }\n    return _5731 ? _5714 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _694 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _707 = (c - (ru * hx)) - p;\n        float3 _713 = ru * (2.0f * hx);\n        float _719 = max(dot(_713, _713), 9.9999999392252902907785028219223e-09f);\n        float _723 = dot(_707, _713);\n        float t = clamp((-_723) / _719, 0.0f, 1.0f);\n        if (_694)\n        {\n            float _738 = dot(r, _713);\n            float _744 = _719 - (_738 * _738);\n            if (abs(_744) > (9.9999997473787516355514526367188e-06f * _719))\n            {\n                t = clamp(((dot(r, _707) * _738) - _723) / _744, 0.0f, 1.0f);\n            }\n        }\n        return (p + _707) + (_713 * t);\n    }\n    float3 q = p;\n    float _776 = dot(r, axis);\n    bool _784;\n    if (_694)\n    {\n        _784 = abs(_776) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _784 = _694;\n    }\n    if (_784)\n    {\n        float _794 = dot(c - p, axis) / _776;\n        if (_794 > 0.0f)\n        {\n            q = p + (r * _794);\n        }\n    }\n    float3 _807 = q - c;\n    float2 xy = float2(dot(_807, ru), dot(_807, uu));\n    if (shape > 0.5f)\n    {\n        float _822 = length(xy);\n        if (_822 > hx)\n        {\n            xy *= (hx / _822);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _575_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _575_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _614 = dot(d, right);\n    float _618 = dot(d, up);\n    float _629;\n    if (((_614 * _614) + (_618 * _618)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _629 = atan2(_618, _614) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _629 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_629 - floor(_629)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _465 = abs(d);\n    float _467 = _465.x;\n    float _469 = _465.y;\n    bool _470 = _467 >= _469;\n    bool _478;\n    if (_470)\n    {\n        _478 = _467 >= _465.z;\n    }\n    else\n    {\n        _478 = _470;\n    }\n    int _479;\n    if (_478)\n    {\n        _479 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _493;\n        if (_469 >= _465.z)\n        {\n            _493 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _493 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _479 = _493;\n    }\n    return _479;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _860 = fa_light_base(param);\n    bool _864 = _516_fa_ambient.w > 4.5f;\n    int param_1 = _860;\n    float4 _868 = fa_light_texel(param_1);\n    int param_2 = _860 + 1;\n    float4 _873 = fa_light_texel(param_2);\n    float _876 = _873.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _888 = _864 && (_876 > 2.5f);\n    fa_light_is_area = _888;\n    bool _890 = _876 < 0.5f;\n    float3 l;\n    if (_890)\n    {\n        l = normalize(_868.xyz);\n        if (_864)\n        {\n            int param_3 = _860 + 6;\n            float4 _904 = fa_light_texel(param_3);\n            if (_904.z > 0.5f)\n            {\n                int param_4 = _860 + 4;\n                float4 _914 = fa_light_texel(param_4);\n                int param_5 = _860 + 5;\n                float4 _919 = fa_light_texel(param_5);\n                float2 param_6 = _904.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _914.xyz) * _914.w, (-dot(world_pos, _919.xyz)) * _919.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _949 = _868.xyz;\n        float3 _951 = _949 - world_pos;\n        float3 to_light = _951;\n        float _954 = length(_951);\n        float reach = _954;\n        bool front = true;\n        if (_888)\n        {\n            int param_8 = _860 + 7;\n            reach = max(_954 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _860 + 4;\n            float4 _978 = fa_light_texel(param_9);\n            int param_10 = _860 + 5;\n            float4 _983 = fa_light_texel(param_10);\n            int param_11 = _860 + 6;\n            float4 _988 = fa_light_texel(param_11);\n            float _989 = _988.w;\n            int param_12 = _860 + 2;\n            float3 _996 = normalize(fa_light_texel(param_12).xyz);\n            bool _998 = _989 > 1.5f;\n            bool _1006;\n            if (!_998)\n            {\n                _1006 = dot(_996, to_light) < 0.0f;\n            }\n            else\n            {\n                _1006 = _998;\n            }\n            front = _1006;\n            float3 r = 0.0f.xxx;\n            float3 _1015 = _516_fa_camera_pos.xyz - world_pos;\n            bool _1019 = dot(n, n) > 0.5f;\n            bool _1027;\n            if (_1019)\n            {\n                _1027 = dot(_1015, _1015) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1027 = _1019;\n            }\n            if (_1027)\n            {\n                r = reflect(-normalize(_1015), normalize(n));\n            }\n            float3 param_13 = _949;\n            float3 param_14 = _996;\n            float3 param_15 = _978.xyz;\n            float3 param_16 = _983.xyz;\n            float param_17 = _978.w;\n            float param_18 = _983.w;\n            float param_19 = _989;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1063 = length(to_light);\n        dist = _1063;\n        l = to_light / max(_1063, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1077 = reach / max(_868.w, 0.001000000047497451305389404296875f);\n        float _1083 = clamp(1.0f - (_1077 * _1077), 0.0f, 1.0f);\n        float _1085;\n        if (front)\n        {\n            _1085 = _1083 * _1083;\n        }\n        else\n        {\n            _1085 = 0.0f;\n        }\n        atten = _1085;\n        bool _1096 = _876 < 2.5f;\n        if ((_876 > 1.5f) && _1096)\n        {\n            int param_22 = _860 + 2;\n            float4 _1104 = fa_light_texel(param_22);\n            float _1114 = _1104.w;\n            int param_23 = _860 + 3;\n            float4 _1119 = fa_light_texel(param_23);\n            float _1120 = _1119.x;\n            float cos_inner = _1120;\n            if (_1120 > 1.5f)\n            {\n                cos_inner = lerp(_1114, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1114, cos_inner, dot(-l, normalize(_1104.xyz)));\n        }\n        if (_864 && (_876 < 1.5f))\n        {\n            int param_24 = _860 + 6;\n            float4 _1144 = fa_light_texel(param_24);\n            if (_1144.z > 0.5f)\n            {\n                float3 _1152 = -to_light;\n                int param_25 = _860 + 4;\n                int param_26 = _860 + 5;\n                float3 _1166 = fa_light_texel(param_25).xyz;\n                float3 _1170 = fa_light_texel(param_26).xyz;\n                float3 _1179 = float3(dot(_1152, _1166), dot(_1152, _1170), dot(_1152, cross(_1166, _1170)));\n                float3 param_27 = _1179;\n                int _1183 = fa_cube_face(param_27);\n                int param_28 = _1183;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1210 = float2(dot(_1179, cross(param_29, param_30)), dot(_1179, param_30)) / max(dot(_1179, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1214 = _1183 / 3;\n                float2 param_31 = _1144.xy + (float2(float(_1183 - (_1214 * 3)), float(_1214)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1210.x), 0.5f - (0.5f * _1210.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _860 + 7;\n            float4 _1244 = fa_light_texel(param_33);\n            if (_1244.z > 0.5f)\n            {\n                int param_34 = _860 + 2;\n                int param_35 = _860 + 4;\n                int param_36 = _860 + 5;\n                float2 param_37 = _1244.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_864 && _1096)\n            {\n                int param_42 = _860 + 6;\n                float4 _1291 = fa_light_texel(param_42);\n                int param_43 = _860 + 7;\n                float4 _1296 = fa_light_texel(param_43);\n                bool _1299 = _1291.z > 0.5f;\n                bool _1306;\n                if (!_1299)\n                {\n                    _1306 = _1296.z > 0.5f;\n                }\n                else\n                {\n                    _1306 = _1299;\n                }\n                if (_1306)\n                {\n                    int param_44 = _860 + 2;\n                    float4 _1313 = fa_light_texel(param_44);\n                    float3 _1317 = normalize(_1313.xyz);\n                    int param_45 = _860 + 4;\n                    float4 _1322 = fa_light_texel(param_45);\n                    int param_46 = _860 + 5;\n                    float4 _1327 = fa_light_texel(param_46);\n                    if (_1299)\n                    {\n                        float3 _1335 = -to_light;\n                        float _1342 = _1313.w;\n                        float _1358 = 0.5f / max(dot(_1335, _1317) * (sqrt(max(1.0f - (_1342 * _1342), 0.0f)) / max(_1342, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1291.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1335, _1322.xyz) * _1358), 0.5f - (dot(_1335, _1327.xyz) * _1358));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1296.z > 0.5f)\n                    {\n                        float2 param_49 = _1296.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1317;\n                        float3 param_52 = _1322.xyz;\n                        float3 param_53 = _1327.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8010 = _873.xyz * atten;\n    if (_864)\n    {\n        _8010 *= fa_light_tint;\n    }\n    int _1426;\n    if (_890)\n    {\n        _1426 = 0;\n    }\n    else\n    {\n        _1426 = ((_876 > 1.5f) && (_876 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _8021 = { l, _8010, atten, 1.0f, dist, _1426 };\n    return _8021;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3400 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3403 = _3400.w > 0.5f;\n    bool _3413;\n    if (_3403)\n    {\n        _3413 = abs(d - _3400.x) <= tol;\n    }\n    else\n    {\n        _3413 = _3403;\n    }\n    if (_3413)\n    {\n        best = min(best, mod(floor(_3400.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2215 = fa_shadow_depth(param, param_1);\n    float _2219;\n    if (conv.x < 0.5f)\n    {\n        _2219 = _2215;\n    }\n    else\n    {\n        _2219 = (conv.y * conv.z) / (conv.z - (_2215 * (conv.z - conv.y)));\n    }\n    return _2219;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2265 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2271 = float2(cos(_2265), sin(_2265));\n    float2 dir = _2271;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2280;\n        if (k < 0.0f)\n        {\n            _2280 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2280 = k;\n        }\n        float _2299 = clamp((_2280 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2318 = sqrt((float(i) + 0.5f) * 0.0625f) * _2299;\n            float2 param_3 = uv + (dir * (_2168_fa_shadow_bias.zw * _2318));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2332 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2332 < (zr - (_2318 * plane)))\n            {\n                sum += _2332;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2360 = sum / cnt;\n        float _2370;\n        if (k < 0.0f)\n        {\n            _2370 = (-k) / max(_2360, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2370 = k;\n        }\n        radius = clamp(((max(zr - _2360, 0.0f) * unit) * _2370) / texel_m, 1.5f, 16.0f);\n        dir = _2271;\n    }\n    float lit = 0.0f;\n    int _2396 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2396; i_1++)\n    {\n        float _2415 = sqrt((float(i_1) + 0.5f) / float(_2396)) * radius;\n        float2 param_7 = uv + (dir * (_2168_fa_shadow_bias.zw * _2415));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2415 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2396);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2620 = _516_fa_pbr.z < 0.5f;\n    bool _2627;\n    if (!_2620)\n    {\n        _2627 = _2168_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2627 = _2620;\n    }\n    if (_2627)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2168_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2640 = fa_light_texel(param);\n    float _2641 = _2640.x;\n    if (_2641 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2650 = int(_2641 + 0.5f);\n    int param_1 = _2650;\n    float4 _2654 = fa_light_texel(param_1);\n    int param_2 = _2650 + 1;\n    float4 _2659 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2662 = _2654.y;\n    if (_2662 > 0.0f)\n    {\n        float _2679 = 1.0f - smoothstep(0.75f * _2662, _2662, length(world - _2168_fa_shadow_eye.xyz));\n        fade = _2679;\n        if (_2679 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2654.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2703 = (_2650 + 2) + (face * 6);\n    int param_4 = _2703;\n    int param_5 = _2703 + 1;\n    int param_6 = _2703 + 3;\n    float4 _2717 = fa_light_texel(param_6);\n    int param_7 = _2703 + 4;\n    float4 _2722 = fa_light_texel(param_7);\n    int param_8 = _2703 + 5;\n    float4 _2727 = fa_light_texel(param_8);\n    float _2739 = _2727.x * max(dot(_2717, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2744 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2767 = clamp(dot(n, _2717.xyz), -1.0f, 1.0f);\n    float _2786 = min(sqrt(1.0f - (_2767 * _2767)) / max(abs(dot(n, world - lpos)) / max(dot(_2717, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2789 = _2659.y;\n    float _2791;\n    if (_2789 > 0.0f)\n    {\n        _2791 = _2789;\n    }\n    else\n    {\n        _2791 = 1.5f * _2739;\n    }\n    float4 _2811 = float4(world + (n * (_2791 * sqrt(1.0f - (_2744 * _2744)))), 1.0f);\n    float _2815 = dot(_2717, _2811);\n    float _2818 = _2727.y;\n    if (_2815 < _2818)\n    {\n        return 1.0f;\n    }\n    float2 _2833 = float2(dot(fa_light_texel(param_4), _2811), dot(fa_light_texel(param_5), _2811)) / _2815.xx;\n    float _2835 = _2833.x;\n    bool _2838 = _2835 < _2722.x;\n    bool _2847;\n    if (!_2838)\n    {\n        _2847 = _2835 > _2722.z;\n    }\n    else\n    {\n        _2847 = _2838;\n    }\n    bool _2856;\n    if (!_2847)\n    {\n        _2856 = _2833.y < _2722.y;\n    }\n    else\n    {\n        _2856 = _2847;\n    }\n    bool _2865;\n    if (!_2856)\n    {\n        _2865 = _2833.y > _2722.w;\n    }\n    else\n    {\n        _2865 = _2856;\n    }\n    if (_2865)\n    {\n        return 1.0f;\n    }\n    float _2871 = _2659.x;\n    float _2873;\n    if (_2871 > 0.0f)\n    {\n        _2873 = _2871;\n    }\n    else\n    {\n        _2873 = 1.5f * _2739;\n    }\n    float2 param_9 = _2833;\n    float4 param_10 = _2722;\n    float param_11 = _2815 - (_2873 * (1.0f + (0.5f * _2786)));\n    float param_12 = _2739;\n    float param_13 = 1.0f;\n    float param_14 = _2727.z * 0.25f;\n    float param_15 = (_2739 * min(_2786, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2818, _2727.z);\n    int param_17 = int(_2654.z + 0.5f);\n    float param_18 = _2654.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3433 = _516_fa_ct_b.w > 0.5f;\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = _516_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    bool _3445;\n    if (_3439)\n    {\n        _3445 = _2168_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3445 = _3439;\n    }\n    if (_3445)\n    {\n        int param = (int(_2168_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3457 = fa_light_texel(param);\n        float _3458 = _3457.z;\n        if (_3458 > 0.5f)\n        {\n            traced = true;\n            float _3471 = dot(_516_fa_ct_fwd.xyz, world) + _516_fa_ct_fwd.w;\n            float _3477 = ((0.00200000009499490261077880859375f * _3471) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3483 = float4(world, 1.0f);\n            float _3488 = dot(_516_fa_ct_vpw, _3483);\n            if (_3488 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3505 = float2(dot(_516_fa_ct_vpx, _3483), dot(_516_fa_ct_vpy, _3483)) / _3488.xx;\n                float _3510 = (_3505.x * 0.5f) + 0.5f;\n                float _3514;\n                if (_516_fa_ct_a.y > 0.5f)\n                {\n                    _3514 = (_3505.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3514 = 0.5f - (_3505.y * 0.5f);\n                }\n                bool _3530 = _3510 >= 0.0f;\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3510 < 1.0f;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3514 >= 0.0f;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                bool _3548;\n                if (_3542)\n                {\n                    _3548 = _3514 < 1.0f;\n                }\n                else\n                {\n                    _3548 = _3542;\n                }\n                if (_3548)\n                {\n                    int2 _3555 = int2(_516_fa_ct_a.zw);\n                    int2 _3566 = clamp(int2(float2(_3510, _3514) * _516_fa_ct_a.zw), int2(0, 0), _3555 - int2(1, 1));\n                    float _3570;\n                    if (_3458 < 1.5f)\n                    {\n                        _3570 = 1.0f;\n                    }\n                    else\n                    {\n                        _3570 = (_3458 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3585 = fa_screen_tex.Load(int3(_3566, 0));\n                    bool _3588 = _3585.w > 0.5f;\n                    bool _3598;\n                    if (_3588)\n                    {\n                        _3598 = abs(_3471 - _3585.x) <= _3477;\n                    }\n                    else\n                    {\n                        _3598 = _3588;\n                    }\n                    if (_3598)\n                    {\n                        best = mod(floor(_3585.z / _3570), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3566 + int2(-1, -1);\n                        int2 param_2 = _3555;\n                        float param_3 = _3471;\n                        float param_4 = _3477;\n                        float param_5 = _3570;\n                        float param_6 = best;\n                        float _3624 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3624;\n                        int2 param_7 = _3566 + int2(0, -1);\n                        int2 param_8 = _3555;\n                        float param_9 = _3471;\n                        float param_10 = _3477;\n                        float param_11 = _3570;\n                        float param_12 = _3624;\n                        float _3639 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3639;\n                        int2 param_13 = _3566 + int2(1, -1);\n                        int2 param_14 = _3555;\n                        float param_15 = _3471;\n                        float param_16 = _3477;\n                        float param_17 = _3570;\n                        float param_18 = _3639;\n                        float _3654 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3654;\n                        int2 param_19 = _3566 + int2(-1, 0);\n                        int2 param_20 = _3555;\n                        float param_21 = _3471;\n                        float param_22 = _3477;\n                        float param_23 = _3570;\n                        float param_24 = _3654;\n                        float _3669 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3669;\n                        int2 param_25 = _3566 + int2(1, 0);\n                        int2 param_26 = _3555;\n                        float param_27 = _3471;\n                        float param_28 = _3477;\n                        float param_29 = _3570;\n                        float param_30 = _3669;\n                        float _3684 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3684;\n                        int2 param_31 = _3566 + int2(-1, 1);\n                        int2 param_32 = _3555;\n                        float param_33 = _3471;\n                        float param_34 = _3477;\n                        float param_35 = _3570;\n                        float param_36 = _3684;\n                        float _3699 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3699;\n                        int2 param_37 = _3566 + int2(0, 1);\n                        int2 param_38 = _3555;\n                        float param_39 = _3471;\n                        float param_40 = _3477;\n                        float param_41 = _3570;\n                        float param_42 = _3699;\n                        float _3714 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3714;\n                        int2 param_43 = _3566 + int2(1, 1);\n                        int2 param_44 = _3555;\n                        float param_45 = _3471;\n                        float param_46 = _3477;\n                        float param_47 = _3570;\n                        float param_48 = _3714;\n                        float _3729 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3729;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3732 = !traced;\n    bool _3739;\n    if (!_3732)\n    {\n        _3739 = _516_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3739 = _3732;\n    }\n    if (_3739)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2158;\n    if (i == 0)\n    {\n        _2158 = _2168_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2174;\n        if (i == 1)\n        {\n            _2174 = _2168_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2182;\n            if (i == 2)\n            {\n                _2182 = _2168_fa_shadow_split.z;\n            }\n            else\n            {\n                _2182 = _2168_fa_shadow_split.w;\n            }\n            _2174 = _2182;\n        }\n        _2158 = _2174;\n    }\n    return _2158;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2461 = max(_2168_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2466 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2472 = sqrt(1.0f - (_2466 * _2466));\n    float _2480 = min(_2472 / max(_2466, 0.20000000298023223876953125f), 4.0f);\n    float _2485;\n    if (_2168_fa_shadow_bias.y > 0.0f)\n    {\n        _2485 = _2168_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2485 = 1.5f * _2168_fa_shadow_info[ci].x;\n    }\n    float4 _2510 = mul(float4(world + (n * (_2485 * _2472)), 1.0f), _2168_fa_shadow_mat[ci]);\n    float _2517 = _2510.x;\n    bool _2520 = _2517 < _2168_fa_shadow_rect[ci].x;\n    bool _2529;\n    if (!_2520)\n    {\n        _2529 = _2517 > _2168_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2529 = _2520;\n    }\n    bool _2538;\n    if (!_2529)\n    {\n        _2538 = _2510.y < _2168_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2538 = _2529;\n    }\n    bool _2547;\n    if (!_2538)\n    {\n        _2547 = _2510.y > _2168_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2547 = _2538;\n    }\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = _2510.z > 1.0f;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return -1.0f;\n    }\n    float _2562;\n    if (_2168_fa_shadow_bias.x > 0.0f)\n    {\n        _2562 = _2168_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2562 = 1.5f * _2168_fa_shadow_info[ci].x;\n    }\n    float2 param = _2510.xy;\n    float4 param_1 = _2168_fa_shadow_rect[ci];\n    float param_2 = _2510.z - ((_2562 * (1.0f + (0.5f * _2480))) / _2461);\n    float param_3 = _2168_fa_shadow_info[ci].x;\n    float param_4 = _2461;\n    float param_5 = _2461 * 0.25f;\n    float param_6 = ((_2168_fa_shadow_info[ci].x * min(_2480, 3.0f)) * 0.5f) / _2461;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2168_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2168_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_516_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2940 = int(_2168_fa_shadow_cfg.x + 0.5f);\n    if (_2940 < 1)\n    {\n        return 1.0f;\n    }\n    float _2955 = dot(world - _2168_fa_shadow_eye.xyz, _2168_fa_shadow_fwd.xyz);\n    int param = _2940 - 1;\n    if (_2955 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2967 = _2940 > 1;\n    bool _2974;\n    if (_2967)\n    {\n        _2974 = _2955 > _2168_fa_shadow_split.x;\n    }\n    else\n    {\n        _2974 = _2967;\n    }\n    if (_2974)\n    {\n        ci = 1;\n    }\n    bool _2978 = _2940 > 2;\n    bool _2985;\n    if (_2978)\n    {\n        _2985 = _2955 > _2168_fa_shadow_split.y;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    if (_2985)\n    {\n        ci = 2;\n    }\n    bool _2989 = _2940 > 3;\n    bool _2996;\n    if (_2989)\n    {\n        _2996 = _2955 > _2168_fa_shadow_split.z;\n    }\n    else\n    {\n        _2996 = _2989;\n    }\n    if (_2996)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3007 = min(_2940, 4);\n    float _3048;\n    for (int c = ci; c < _3007; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3027 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3027;\n            break;\n        }\n        if (_3027 < 0.0f)\n        {\n            continue;\n        }\n        s = _3027;\n        ci = c;\n        if (_2168_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3048 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3048 = _2168_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3067 = _2168_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3048, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2955 - (fa_shadow_split_at(param_7) - _3067)) / _3067, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3099;\n        if ((ci + 1) < _2940)\n        {\n            _3099 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3099 = 1.0f;\n        }\n        s = lerp(s, _3099, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3207 = _516_fa_ct_b.y > 0.5f;\n    bool _3213;\n    if (_3207)\n    {\n        _3213 = _516_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3213 = _3207;\n    }\n    if (_3213)\n    {\n        float _3227 = dot(_516_fa_ct_fwd.xyz, fa_world_pos) + _516_fa_ct_fwd.w;\n        float4 _3235 = float4(fa_world_pos, 1.0f);\n        float _3241 = dot(_516_fa_ct_vpw, _3235);\n        if (_3241 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3260 = float2(dot(_516_fa_ct_vpx, _3235), dot(_516_fa_ct_vpy, _3235)) / _3241.xx;\n            float _3265 = (_3260.x * 0.5f) + 0.5f;\n            float _3269;\n            if (_516_fa_ct_a.y > 0.5f)\n            {\n                _3269 = (_3260.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3269 = 0.5f - (_3260.y * 0.5f);\n            }\n            bool _3285 = _3265 >= 0.0f;\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3265 < 1.0f;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3269 >= 0.0f;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            bool _3303;\n            if (_3297)\n            {\n                _3303 = _3269 < 1.0f;\n            }\n            else\n            {\n                _3303 = _3297;\n            }\n            if (_3303)\n            {\n                float4 _3328 = fa_screen_tex.Load(int3(clamp(int2(float2(_3265, _3269) * _516_fa_ct_a.zw), int2(0, 0), int2(_516_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3331 = _3328.w > 0.5f;\n                bool _3347;\n                if (_3331)\n                {\n                    _3347 = abs(_3227 - _3328.x) <= (((0.00200000009499490261077880859375f * _3227) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3347 = _3331;\n                }\n                if (_3347)\n                {\n                    rt_hit = true;\n                    rt_vis = _3328.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3354 = !rt_hit;\n    bool _3361;\n    if (!_3354)\n    {\n        _3361 = _516_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3361 = _3354;\n    }\n    if (_3361)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3377;\n        if (_516_fa_ct_b.z > 0.5f)\n        {\n            _3377 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3377 = rt_vis;\n        }\n        return _3377;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5458 = _516_fa_ct_a.x < 0.5f;\n    bool _5465;\n    if (!_5458)\n    {\n        _5465 = _2168_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5465 = _5458;\n    }\n    if (_5465)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2168_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5478 = fa_light_texel(param);\n    float _5479 = _5478.y;\n    float len = _5479;\n    if (_5479 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5491 = length(world - _516_fa_camera_pos.xyz);\n    float _5500 = 1.0f - smoothstep(0.5f * _516_fa_ct_b.x, _516_fa_ct_b.x, _5491);\n    if (_5500 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5506 = len;\n    float _5509 = min(_5506, 0.89999997615814208984375f * dist);\n    len = _5509;\n    float _5514 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5491);\n    float _5519 = _5514 + (0.5f * _5509);\n    float3 _5525 = world + (gn * _5514);\n    float _5527 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5588;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5542 = (float(k) + _5527) * 0.083333335816860198974609375f;\n        float3 _5550 = _5525 + (l * (_5542 * len));\n        float4 _5556 = float4(_5550, 1.0f);\n        float _5561 = dot(_516_fa_ct_vpw, _5556);\n        if (_5561 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5579 = float2(dot(_516_fa_ct_vpx, _5556), dot(_516_fa_ct_vpy, _5556)) / _5561.xx;\n        float _5583 = _5579.x * 0.5f;\n        float _5584 = _5583 + 0.5f;\n        if (_516_fa_ct_a.y > 0.5f)\n        {\n            _5588 = (_5579.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5588 = 0.5f - (_5579.y * 0.5f);\n        }\n        bool _5604 = _5584 < 0.0f;\n        bool _5611;\n        if (!_5604)\n        {\n            _5611 = _5584 >= 1.0f;\n        }\n        else\n        {\n            _5611 = _5604;\n        }\n        bool _5618;\n        if (!_5611)\n        {\n            _5618 = _5588 < 0.0f;\n        }\n        else\n        {\n            _5618 = _5611;\n        }\n        bool _5625;\n        if (!_5618)\n        {\n            _5625 = _5588 >= 1.0f;\n        }\n        else\n        {\n            _5625 = _5618;\n        }\n        if (_5625)\n        {\n            break;\n        }\n        float4 _5649 = fa_screen_tex.Load(int3(clamp(int2(float2(_5584, _5588) * _516_fa_ct_a.zw), int2(0, 0), int2(_516_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5649.w < 0.5f)\n        {\n            continue;\n        }\n        float _5667 = (dot(_516_fa_ct_fwd.xyz, _5550) + _516_fa_ct_fwd.w) - _5649.x;\n        if ((_5667 > _5514) && (_5667 < _5519))\n        {\n            occ = max(occ, (1.0f - (_5542 * _5542)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5584, 0.5f - _5583), min(_5588, 1.0f - _5588))));\n        }\n    }\n    return 1.0f - (occ * _5500);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _5799 = fa_baked_keep(param);\n    if (_5799 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _8176 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _8176;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5825 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _8178 = _5825.color;\n    float _8179 = _5825.attenuation;\n    float _8180 = _5825.shadow;\n    bool _5828 = _5825.type == 0;\n    if (_5828 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5825.direction;\n        float _5839 = fa_shadow_factor(param_5, param_6);\n        _8180 = _5839;\n        _8178 *= _5839;\n    }\n    else\n    {\n        bool _5850 = _5825.type != 0;\n        bool _5856;\n        if (_5850)\n        {\n            _5856 = _8179 > 0.0f;\n        }\n        else\n        {\n            _5856 = _5850;\n        }\n        if (_5856)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5825.direction;\n            float _5875 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8180 = _5875;\n            _8178 *= _5875;\n        }\n    }\n    bool _5885 = _516_fa_ct_a.x > 0.5f;\n    bool _5891;\n    if (_5885)\n    {\n        _5891 = _8179 > 0.0f;\n    }\n    else\n    {\n        _5891 = _5885;\n    }\n    if (_5891)\n    {\n        float _5898;\n        if (_5828)\n        {\n            _5898 = 1000000000.0f;\n        }\n        else\n        {\n            _5898 = _5825._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5825.direction;\n        float param_18 = _5898;\n        float _5916 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8180 *= _5916;\n        _8178 *= _5916;\n    }\n    float _5929 = _8179;\n    float _5930 = _5929 * _5799;\n    _8179 = _5930;\n    float3 _5934 = _8178;\n    float3 _5935 = _5934 * _5799;\n    _8178 = _5935;\n    LightSample _8195 = { _5825.direction, _5935, _5930, _8180, _5825._distance, _5825.type };\n    return _8195;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2168_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3127 = int(_2168_fa_shadow_cfg.x + 0.5f);\n    float _3137 = dot(world - _2168_fa_shadow_eye.xyz, _2168_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3142 = _3127 > 0;\n    bool _3151;\n    if (_3142)\n    {\n        int param = _3127 - 1;\n        _3151 = _3137 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3151 = _3142;\n    }\n    if (_3151)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3157 = _3127 > 1;\n        bool _3164;\n        if (_3157)\n        {\n            _3164 = _3137 > _2168_fa_shadow_split.x;\n        }\n        else\n        {\n            _3164 = _3157;\n        }\n        if (_3164)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3170 = _3127 > 2;\n        bool _3177;\n        if (_3170)\n        {\n            _3177 = _3137 > _2168_fa_shadow_split.y;\n        }\n        else\n        {\n            _3177 = _3170;\n        }\n        if (_3177)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3183 = _3127 > 3;\n        bool _3190;\n        if (_3183)\n        {\n            _3190 = _3137 > _2168_fa_shadow_split.z;\n        }\n        else\n        {\n            _3190 = _3183;\n        }\n        if (_3190)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6017 = int2(frag) & int2(3, 3);\n    int _6020 = _6017.x;\n    int _6023 = _6017.y;\n    int _6024 = _6023 & 1;\n    int _6037 = _6023 >> 1;\n    return (float((4 * ((2 * ((_6020 & 1) ^ _6024)) + _6024)) + ((2 * ((_6020 >> 1) ^ _6037)) + _6037)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6060 = _516_fa_retro.z > 0.5f;\n    if (_6060)\n    {\n        float3 param = c;\n        float3 _6065 = fa_linear_to_srgb(param);\n        c = _6065;\n    }\n    float _6070 = exp2(_516_fa_retro.x) - 1.0f;\n    float _6075;\n    if (_516_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _6075 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6075 = 0.5f;\n    }\n    c = floor((c * _6070) + _6075.xxx) / _6070.xxx;\n    if (_6060)\n    {\n        float3 param_2 = c;\n        float3 _6101 = fa_srgb_to_linear(param_2);\n        c = _6101;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _7739 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7739 = -_7739;\n    }\n    float2 param = fa_uv;\n    float2 _7318 = fa_retro_uv(param);\n    float3 _7328 = normalize(_516_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _7752 = { fa_world_pos, _7739, fa_world_tangent, _7318, fa_vertex_color, _7328, gl_FrontFacing };\n    SurfaceInput param_2 = _7752;\n    Surface _7336 = fa_standard_surface(param_2);\n    float3 _7778 = _7336.albedo;\n    float _7779 = _7336.alpha;\n    float3 _7780 = _7336.normal;\n    float _7781 = _7336.metallic;\n    float _7782 = _7336.roughness;\n    float _7783 = _7336.occlusion;\n    float3 _7784 = _7336.emission;\n    float _7785 = _7336.clearcoat;\n    float _7786 = _7336.clearcoat_roughness;\n    float3 _7787 = _7336.sheen_color;\n    float _7788 = _7336.sheen_roughness;\n    float _7789 = _7336.anisotropy;\n    float _7790 = _7336.anisotropy_rotation;\n    float _7791 = _7336.specular;\n    float _7792 = _7336.ior;\n    float3 _7793 = _7336.specular_color;\n    float _7794 = _7336.transmission;\n    float _7795 = _7336.thickness;\n    float3 _7796 = _7336.attenuation_color;\n    float _7797 = _7336.attenuation_distance;\n    float _7798 = _7336.hair;\n    float _7799 = _7336.hair_shift;\n    float _7800 = _7336.hair_secondary_shift;\n    float3 _7801 = _7336.hair_secondary_color;\n    float _7802 = _7336.hair_wrap;\n    float2 _7803 = _7336.hair_flow;\n    SurfaceInput _7760 = { fa_world_pos, _7739, fa_world_tangent, _7318, fa_vertex_color, _7328, gl_FrontFacing };\n    SurfaceInput param_3 = _7760;\n    Surface param_4 = _7336;\n    surface(param_3, param_4);\n    _7778 = param_4.albedo;\n    _7779 = param_4.alpha;\n    _7780 = param_4.normal;\n    _7781 = param_4.metallic;\n    _7782 = param_4.roughness;\n    _7783 = param_4.occlusion;\n    _7784 = param_4.emission;\n    _7785 = param_4.clearcoat;\n    _7786 = param_4.clearcoat_roughness;\n    _7787 = param_4.sheen_color;\n    _7788 = param_4.sheen_roughness;\n    _7789 = param_4.anisotropy;\n    _7790 = param_4.anisotropy_rotation;\n    _7791 = param_4.specular;\n    _7792 = param_4.ior;\n    _7793 = param_4.specular_color;\n    _7794 = param_4.transmission;\n    _7795 = param_4.thickness;\n    _7796 = param_4.attenuation_color;\n    _7797 = param_4.attenuation_distance;\n    _7798 = param_4.hair;\n    _7799 = param_4.hair_shift;\n    _7800 = param_4.hair_secondary_shift;\n    _7801 = param_4.hair_secondary_color;\n    _7802 = param_4.hair_wrap;\n    _7803 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _7739;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7778 = param_7;\n    _7780 = param_8;\n    if (_516_fa_emissive.w < 0.5f)\n    {\n        Surface _7909 = { _7778, _7779, _7780, _7781, _7782, _7783, _7784, _7785, _7786, _7787, _7788, _7789, _7790, _7791, _7792, _7793, _7794, _7795, _7796, _7797, _7798, _7799, _7800, _7801, _7802, _7803 };\n        Surface param_9 = _7909;\n        fa_apply_weather(param_9);\n        _7778 = param_9.albedo;\n        _7779 = param_9.alpha;\n        _7780 = param_9.normal;\n        _7781 = param_9.metallic;\n        _7782 = param_9.roughness;\n        _7783 = param_9.occlusion;\n        _7784 = param_9.emission;\n        _7785 = param_9.clearcoat;\n        _7786 = param_9.clearcoat_roughness;\n        _7787 = param_9.sheen_color;\n        _7788 = param_9.sheen_roughness;\n        _7789 = param_9.anisotropy;\n        _7790 = param_9.anisotropy_rotation;\n        _7791 = param_9.specular;\n        _7792 = param_9.ior;\n        _7793 = param_9.specular_color;\n        _7794 = param_9.transmission;\n        _7795 = param_9.thickness;\n        _7796 = param_9.attenuation_color;\n        _7797 = param_9.attenuation_distance;\n        _7798 = param_9.hair;\n        _7799 = param_9.hair_shift;\n        _7800 = param_9.hair_secondary_shift;\n        _7801 = param_9.hair_secondary_color;\n        _7802 = param_9.hair_wrap;\n        _7803 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_516_fa_emissive.w > 0.5f)\n    {\n        result = _7778;\n    }\n    else\n    {\n        float3 _7384 = _7780;\n        float3 _7385 = normalize(_7384);\n        _7780 = _7385;\n        float3 param_10 = _7385;\n        SurfaceInput _7768 = { fa_world_pos, _7739, fa_world_tangent, _7318, fa_vertex_color, _7328, gl_FrontFacing };\n        SurfaceInput param_11 = _7768;\n        Surface _7962 = { _7778, _7779, _7780, _7781, _7782, _7783, _7784, _7785, _7786, _7787, _7788, _7789, _7790, _7791, _7792, _7793, _7794, _7795, _7796, _7797, _7798, _7799, _7800, _7801, _7802, _7803 };\n        Surface param_12 = _7962;\n        float3 param_13 = fa_indirect_diffuse(param_10);\n        float3 lit = ambient(param_11, param_12, param_13);\n        int _7404 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7404; ln++)\n        {\n            int param_14 = ln;\n            int _7417 = fa_cl_light(param_14);\n            int param_15 = _7417;\n            if (fa_baked_keep(param_15) <= 0.0f)\n            {\n                continue;\n            }\n            int param_16 = _7417;\n            float3 param_17 = fa_world_pos;\n            float3 param_18 = _7739;\n            LightSample _7433 = fa_light_shadowed(param_16, param_17, param_18);\n            SurfaceInput _7776 = { fa_world_pos, _7739, fa_world_tangent, _7318, fa_vertex_color, _7328, gl_FrontFacing };\n            SurfaceInput param_19 = _7776;\n            Surface _7989 = { _7778, _7779, _7780, _7781, _7782, _7783, _7784, _7785, _7786, _7787, _7788, _7789, _7790, _7791, _7792, _7793, _7794, _7795, _7796, _7797, _7798, _7799, _7800, _7801, _7802, _7803 };\n            Surface param_20 = _7989;\n            LightSample param_21 = _7433;\n            lit += light(param_19, param_20, param_21);\n        }\n        result = lit;\n    }\n    float3 _7448 = result;\n    float3 _7449 = _7448 + _7784;\n    result = _7449;\n    float3 param_22 = _7449;\n    float3 param_23 = fa_world_pos;\n    result = fa_shadow_debug(param_22, param_23);\n    bool _7458 = _516_fa_fog.w > 0.0f;\n    bool _7465;\n    if (!_7458)\n    {\n        _7465 = _516_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _7465 = _7458;\n    }\n    if (_7465)\n    {\n        float3 _7474 = fa_world_pos - _516_fa_camera_pos.xyz;\n        float _7480 = dot(_7474, _516_fa_fog_c.xyz);\n        bool _7484 = _516_fa_fog_c.w > 0.5f;\n        float _7485;\n        if (_7484)\n        {\n            _7485 = _7480;\n        }\n        else\n        {\n            _7485 = length(_7474);\n        }\n        float _7497 = _7485 - _516_fa_fog_b.x;\n        if (_7497 > 0.0f)\n        {\n            float _7506 = _516_fa_fog.w * _7497;\n            float tau = _7506 * _7506;\n            if (_516_fa_fog_b.y > 0.0f)\n            {\n                float _7522;\n                if (_7484)\n                {\n                    _7522 = fa_world_pos.y - (_516_fa_fog_c.y * _7480);\n                }\n                else\n                {\n                    _7522 = _516_fa_camera_pos.y;\n                }\n                float _7543 = lerp(_7522, fa_world_pos.y, clamp(_516_fa_fog_b.x / _7485, 0.0f, 1.0f));\n                float _7547 = fa_world_pos.y - _7543;\n                float _7552 = _7543 - _516_fa_fog_b.z;\n                float _7557 = fa_world_pos.y - _516_fa_fog_b.z;\n                bool _7560 = _7552 <= 0.0f;\n                bool _7561 = !_7560;\n                bool _7567;\n                if (_7561)\n                {\n                    _7567 = _516_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7567 = _7560;\n                }\n                float _7568;\n                if (_7567)\n                {\n                    _7568 = _516_fa_fog_b.y;\n                }\n                else\n                {\n                    _7568 = _516_fa_fog_b.y * exp(-min(_516_fa_fog_b.w * _7552, 80.0f));\n                }\n                bool _7595;\n                if (_7561)\n                {\n                    _7595 = _516_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7595 = _7560;\n                }\n                float _7596;\n                if (_7595)\n                {\n                    _7596 = _516_fa_fog_b.y * _7552;\n                }\n                else\n                {\n                    _7596 = (_516_fa_fog_b.y * (1.0f - exp(-min(_516_fa_fog_b.w * _7552, 80.0f)))) / _516_fa_fog_b.w;\n                }\n                bool _7621 = _7557 <= 0.0f;\n                bool _7628;\n                if (!_7621)\n                {\n                    _7628 = _516_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7628 = _7621;\n                }\n                float _7629;\n                if (_7628)\n                {\n                    _7629 = _516_fa_fog_b.y * _7557;\n                }\n                else\n                {\n                    _7629 = (_516_fa_fog_b.y * (1.0f - exp(-min(_516_fa_fog_b.w * _7557, 80.0f)))) / _516_fa_fog_b.w;\n                }\n                float _7656;\n                if (abs(_7547) < 0.001000000047497451305389404296875f)\n                {\n                    _7656 = _7568;\n                }\n                else\n                {\n                    _7656 = (_7629 - _7596) / _7547;\n                }\n                tau += (_7497 * max(_7656, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_516_fa_retro.w > 0.5f)\n            {\n                f = clamp((_7485 - _516_fa_retro_b.x) / max(_516_fa_retro_b.y - _516_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _516_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_516_fa_retro.x > 0.0f)\n    {\n        float3 param_24 = result;\n        float3 _7726 = fa_retro_depth(param_24);\n        result = _7726;\n    }\n    fa_frag_color = float4(result, _7779);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_516",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2168",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _331 = int(_328_fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexIndex >= _350)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexIndex) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _666 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _666;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0f;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / _115.xx) * _111) + 0.5f.xx) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _139;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _673 = _518.world_pos;\n    fa_world_pos = _673;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = mul(float4(_673, 1.0f), _82_fa_view_proj);\n    float4 _547 = fa_retro_snap(param_6);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_516",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2168",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _577 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _577;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _584 = _432.world_pos;\n    fa_world_pos = _584;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = mul(float4(_584, 1.0f), _69_fa_view_proj);\n    float4 _461 = fa_retro_snap(param_6);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_542, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_309",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_516",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2168",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _456 = int(_328_fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexIndex >= _475)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexIndex) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_328_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _803 = { mul(float4(position, 1.0f), model).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _803;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _810 = _643.world_pos;\n    fa_world_pos = _810;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(float4(_810, 1.0f), _88_fa_view_proj);\n    float4 _672 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_773, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_88",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_516",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2168",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _597 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _597;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _604 = _362.world_pos;\n    float4 _373 = float4(_604, 1.0f);\n    fa_world_pos = _604;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = mul(_373, _75_fa_view_proj);\n    float4 _394 = fa_retro_snap(param_6);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_604 + mul(_454, fa_prev_model()).xyz) - mul(_454, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n    float4 _194_fa_weather : packoffset(c58);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    float4 _269 = (_985 * _194_fa_base_color) * i.vertex_color;\n    float3 _928 = i.world_normal;\n    float2 _951 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = _194_fa_layers_a.x;\n    float _934 = _194_fa_layers_a.y;\n    float _937 = _194_fa_layers_a.z;\n    float _936 = _194_fa_layers_b.w;\n    float _939 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    Surface _978 = { _269.xyz, _269.w, _928, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _933, _934, _194_fa_layers_b.xyz, _936, _937, _194_fa_layers_a.w, _939, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _951 };\n    return _978;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _812 = { fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _812;\n    SurfaceInput _820 = { fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _820;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n    float4 _105_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _738_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _738_fa_vel_prev_vp : packoffset(c4);\n    float4 _738_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _105_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1008 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1008;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _112 = _105_fa_retro.x > 0.0f;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0f;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / _137.xx) * _133) + 0.5f.xx) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _161;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexIndex >= _548)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexIndex) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _632 = int(_354_fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _632;\n    int param_1 = int(_354_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1015 = _757.world_pos;\n    float4 _768 = float4(_1015, 1.0f);\n    fa_world_pos = _1015;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = mul(_768, _105_fa_view_proj);\n    float4 _789 = fa_retro_snap(param_6);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_768, _105_fa_light_vp).z;\n    fa_pre_r0 = float3(_105_fa_light_vp[0].x, _105_fa_light_vp[1].x, _105_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105_fa_light_vp[0].y, _105_fa_light_vp[1].y, _105_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105_fa_light_vp[0].z, _105_fa_light_vp[1].z, _105_fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_768, _738_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1015 + mul(_848, fa_prev_model()).xyz) - mul(_848, model).xyz, 1.0f), _738_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_738",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _624_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _624_fa_vel_prev_vp : packoffset(c4);\n    float4 _624_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _903 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _903;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_805, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _910 = _643.world_pos;\n    float4 _654 = float4(_910, 1.0f);\n    fa_world_pos = _910;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(_654, _95_fa_view_proj);\n    float4 _675 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_654, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_654, _624_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_910 + mul(_735, fa_prev_model()).xyz) - mul(_735, model).xyz, 1.0f), _624_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_865, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_95",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_338",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_624",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _362_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _985_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _985_fa_vel_prev_vp : packoffset(c4);\n    float4 _985_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _609 = int(_362_fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexIndex >= _628)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexIndex) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1281 = { mul(float4(position, 1.0f), model).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1281;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _119_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / _151.xx) * _147) + 0.5f.xx) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _175;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexIndex >= _800)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexIndex) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _884 = int(_362_fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _884;\n    int param_1 = int(_362_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1165, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1288 = _1004.world_pos;\n    float4 _1015 = float4(_1288, 1.0f);\n    fa_world_pos = _1288;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = mul(_1015, _119_fa_view_proj);\n    float4 _1036 = fa_retro_snap(param_6);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1015, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1015, _985_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1288 + mul(_1095, fa_prev_model()).xyz) - mul(_1095, model).xyz, 1.0f), _985_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1247, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_985",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
