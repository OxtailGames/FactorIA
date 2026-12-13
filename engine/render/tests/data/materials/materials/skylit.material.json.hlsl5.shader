{
  "format": "factoria.shader/1",
  "engine": "0.58.0",
  "template": "7277defae64fb0d735fde4788178600ac8bf6eb52fab7cdcdfb838aa3f625125",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _411 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _411;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _418 = _278.world_pos;\n    fa_world_pos = _418;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = mul(float4(_418, 1.0f), _57_fa_view_proj);\n    float4 _307 = fa_retro_snap(param_6);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4760[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _510_fa_camera_pos : packoffset(c0);\n    float4 _510_fa_ambient : packoffset(c1);\n    float4 _510_fa_base_color : packoffset(c2);\n    float4 _510_fa_emissive : packoffset(c3);\n    float4 _510_fa_model_emissive : packoffset(c4);\n    float4 _510_fa_pbr : packoffset(c5);\n    float4 _510_fa_maps : packoffset(c6);\n    float4 _510_fa_fog : packoffset(c7);\n    float4 _510_fa_fog_b : packoffset(c8);\n    float4 _510_fa_fog_c : packoffset(c9);\n    float4 _510_fa_counts : packoffset(c10);\n    float4 _510_fa_env_sky : packoffset(c11);\n    float4 _510_fa_env_horizon : packoffset(c12);\n    float4 _510_fa_time : packoffset(c13);\n    float4 _510_fa_cl_vpx : packoffset(c14);\n    float4 _510_fa_cl_vpy : packoffset(c15);\n    float4 _510_fa_cl_vpw : packoffset(c16);\n    float4 _510_fa_cl_fwd : packoffset(c17);\n    float4 _510_fa_cl_grid : packoffset(c18);\n    float4 _510_fa_cl_info : packoffset(c19);\n    float4 _510_fa_layers_a : packoffset(c20);\n    float4 _510_fa_layers_b : packoffset(c21);\n    float4 _510_fa_layers_c : packoffset(c22);\n    float4 _510_fa_layers_d : packoffset(c23);\n    float4 _510_fa_ct_a : packoffset(c24);\n    float4 _510_fa_ct_b : packoffset(c25);\n    float4 _510_fa_ct_vpx : packoffset(c26);\n    float4 _510_fa_ct_vpy : packoffset(c27);\n    float4 _510_fa_ct_vpw : packoffset(c28);\n    float4 _510_fa_ct_fwd : packoffset(c29);\n    float4 _510_fa_tr_a : packoffset(c30);\n    float4 _510_fa_tr_b : packoffset(c31);\n    float4 _510_fa_probe_sh[9] : packoffset(c32);\n    float4 _510_fa_atlas : packoffset(c41);\n    float4 _510_fa_rpa_tile : packoffset(c42);\n    float4 _510_fa_rpa_pos : packoffset(c43);\n    float4 _510_fa_rpa_bx : packoffset(c44);\n    float4 _510_fa_rpa_by : packoffset(c45);\n    float4 _510_fa_rpa_bz : packoffset(c46);\n    float4 _510_fa_rpb_tile : packoffset(c47);\n    float4 _510_fa_rpb_pos : packoffset(c48);\n    float4 _510_fa_rpb_bx : packoffset(c49);\n    float4 _510_fa_rpb_by : packoffset(c50);\n    float4 _510_fa_rpb_bz : packoffset(c51);\n    float4 _510_fa_gi : packoffset(c52);\n    float4 _510_fa_gi_px : packoffset(c53);\n    float4 _510_fa_retro : packoffset(c54);\n    float4 _510_fa_retro_b : packoffset(c55);\n    float4 _510_fa_layers_e : packoffset(c56);\n    float4 _510_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2162_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2162_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2162_fa_shadow_info[4] : packoffset(c20);\n    float4 _2162_fa_shadow_split : packoffset(c24);\n    float4 _2162_fa_shadow_cfg : packoffset(c25);\n    float4 _2162_fa_shadow_bias : packoffset(c26);\n    float4 _2162_fa_shadow_eye : packoffset(c27);\n    float4 _2162_fa_shadow_fwd : packoffset(c28);\n    float4 _2162_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _5983;\n    if (_510_fa_retro_b.z > 0.5f)\n    {\n        _5983 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5983 = uv;\n    }\n    return _5983;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1438 = _510_fa_cl_info.x < 0.0f;\n    bool _1445;\n    if (!_1438)\n    {\n        _1445 = _510_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1445 = _1438;\n    }\n    bool _1453;\n    if (!_1445)\n    {\n        _1453 = _510_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1453 = _1445;\n    }\n    bool _1460;\n    if (!_1453)\n    {\n        _1460 = _510_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1460 = _1453;\n    }\n    bool _1467;\n    if (!_1460)\n    {\n        _1467 = _510_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1467 = _1460;\n    }\n    if (_1467)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1477 = float4(world_pos, 1.0f);\n    float _1483 = dot(_510_fa_cl_vpw, _1477);\n    if (!(_1483 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1505 = float2(dot(_510_fa_cl_vpx, _1477), dot(_510_fa_cl_vpy, _1477)) / _1483.xx;\n    int _1509 = int(_510_fa_cl_grid.x);\n    int _1513 = int(_510_fa_cl_grid.y);\n    int param = (int(_510_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_510_fa_cl_fwd.xyz, world_pos) + _510_fa_cl_fwd.w, _510_fa_cl_grid.w) / _510_fa_cl_grid.w) * _510_fa_cl_grid.z)), 0, int(_510_fa_cl_info.y) - 1) * _1513) + clamp(int(floor(((_1505.y * 0.5f) + 0.5f) * _510_fa_cl_grid.y)), 0, _1513 - 1)) * _1509)) + clamp(int(floor(((_1505.x * 0.5f) + 0.5f) * _510_fa_cl_grid.x)), 0, _1509 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1589 = fa_cluster_texel(param);\n    return int2(int(_1589.x), int(_1589.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5726 = dot(_510_fa_ct_fwd.xyz, world_pos) + _510_fa_ct_fwd.w;\n    float _5729 = fwidth(_5726);\n    bool _5732 = _510_fa_ct_b.y > 0.5f;\n    bool _5739;\n    if (!_5732)\n    {\n        _5739 = _510_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5739 = _5732;\n    }\n    if (_5739)\n    {\n        fa_rt_slope = min(1.5f * _5729, 0.100000001490116119384765625f * _5726);\n    }\n    fa_cl_ndir = int(_510_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5755 = fa_cluster_lookup(param);\n    fa_cl_slot = _5755.x;\n    fa_cl_local = _5755.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _5967 = fa_linear_to_srgb(param);\n        c = _5967;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _5975 = fa_srgb_to_linear(param_1);\n            c = _5975;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _393;\n    if (i.front_facing)\n    {\n        _393 = i.world_normal;\n    }\n    else\n    {\n        _393 = -i.world_normal;\n    }\n    float3 _417 = normalize(i.world_tangent.xyz - (_393 * dot(_393, i.world_tangent.xyz)));\n    float3 _444 = normalize(((_417 * m.x) + ((cross(_393, _417) * i.world_tangent.w) * m.y)) + (_393 * m.z));\n    float3 _447;\n    if (i.front_facing)\n    {\n        _447 = _444;\n    }\n    else\n    {\n        _447 = -_444;\n    }\n    return _447;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _510_fa_env_horizon.w);\n    float param = _510_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6115 = fa_tex_fix(param_2, param_3);\n    float4 _8256 = base_t;\n    _8256.x = _6115.x;\n    _8256.y = _6115.y;\n    _8256.z = _6115.z;\n    base_t = _8256;\n    float4 _6129 = (_8256 * _510_fa_base_color) * i.vertex_color;\n    float3 _8018 = i.world_normal;\n    float2 _8041 = 0.0f.xx;\n    if (_510_fa_maps.z > 0.5f)\n    {\n        float param_4 = _510_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _510_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6165 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6165 * 2.0f) - 1.0f.xxx;\n        bool _6172 = _510_fa_layers_f.w > 0.5f;\n        bool _6179;\n        if (_6172)\n        {\n            _6179 = _510_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6179 = _6172;\n        }\n        if (_6179)\n        {\n            _8041 = m.xy;\n        }\n        else\n        {\n            float3 _6188 = m;\n            float2 _6190 = _6188.xy * _510_fa_maps.x;\n            float3 _8264 = _6188;\n            _8264.x = _6190.x;\n            _8264.y = _6190.y;\n            m = _8264;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8264;\n            _8018 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _510_fa_env_horizon.w);\n    float param_10 = _510_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6220 = fa_tex_fix(param_12, param_13);\n    float4 _8267 = mrt;\n    _8267.x = _6220.x;\n    _8267.y = _6220.y;\n    _8267.z = _6220.z;\n    mrt = _8267;\n    float4 _6250 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _510_fa_env_horizon.w);\n    float param_14 = _510_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6250.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6261 = fa_tex_fix(param_16, param_17);\n    float param_18 = _510_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _510_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6293 = fa_tex_fix(param_20, param_21);\n    float _8023 = _510_fa_layers_a.x;\n    float _8024 = _510_fa_layers_a.y;\n    float _8027 = _510_fa_layers_a.z;\n    float _8026 = _510_fa_layers_b.w;\n    float _8029 = _510_fa_layers_c.x;\n    if (_510_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_510_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _8023 *= _6261.y;\n            _8024 *= _6261.z;\n            _8026 *= _6250.w;\n        }\n        if (_510_fa_layers_c.z > 1.5f)\n        {\n            _8027 *= mrt.x;\n            _8029 *= mrt.w;\n        }\n    }\n    Surface _8068 = { _6129.xyz, _6129.w, _8018, clamp(_510_fa_pbr.x * _6220.z, 0.0f, 1.0f), clamp(_510_fa_pbr.y * _6220.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_510_fa_maps.y * (_6261.x - 1.0f)), _510_fa_emissive.xyz + (_510_fa_model_emissive.xyz * _6293), _8023, _8024, _510_fa_layers_b.xyz, _8026, _8027, _510_fa_layers_a.w, _8029, _510_fa_layers_c.y, _510_fa_layers_d.xyz, _510_fa_tr_a.x, _510_fa_tr_a.y, _510_fa_tr_b.xyz, _510_fa_tr_a.z, _510_fa_layers_e.x, _510_fa_layers_e.y, _510_fa_layers_e.z, _510_fa_layers_f.xyz, _510_fa_layers_e.w, _8041 };\n    return _8068;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1669 = rect.zw - rect.xy;\n    float2 _1673 = _1669 * atlas;\n    float2 _1677 = ddx * _1673;\n    float2 _1681 = ddy * _1673;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1669), clamp(0.5f * log2(max(max(dot(_1677, _1677), dot(_1681, _1681)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1714 = _510_fa_counts.y < 0.5f;\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = _510_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    if (_1721)\n    {\n        return;\n    }\n    float3 _1727 = ddx(world_pos);\n    float3 _1730 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1734 = fa_cluster_texel(param);\n    int _1738 = int(_1734.w);\n    if (_1738 < 1)\n    {\n        return;\n    }\n    int _1748 = int(_510_fa_counts.y + 0.5f);\n    int param_1 = _1748;\n    float4 _1752 = fa_light_texel(param_1);\n    float2 _1755 = _1752.yz;\n    int _1759 = int(_1752.w);\n    int param_2 = _1748 + 1;\n    float4 _1764 = fa_light_texel(param_2);\n    float _1765 = _1764.x;\n    int _1771 = int(_510_fa_counts.w + 0.5f) - 1;\n    int _1775 = int(_1734.z);\n    float3 _2040;\n    for (int k = 0; k < _1738; k++)\n    {\n        int _1788 = _1775 + k;\n        int param_3 = _1759 + (_1788 >> 2);\n        int _1805 = (_1748 + 2) + (int(fa_light_texel(param_3)[_1788 & 3]) * 7);\n        int param_4 = _1805 + 6;\n        float4 _1810 = fa_light_texel(param_4);\n        if (((int(_1810.w + 0.5f) >> _1771) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1805;\n        float4 _1825 = fa_light_texel(param_5);\n        int param_6 = _1805 + 1;\n        float4 _1830 = fa_light_texel(param_6);\n        int param_7 = _1805 + 2;\n        float4 _1835 = fa_light_texel(param_7);\n        float3 _1838 = _1825.xyz;\n        float _1843 = dot(_1838, world_pos) + _1825.w;\n        float3 _1845 = _1830.xyz;\n        float _1850 = dot(_1845, world_pos) + _1830.w;\n        float3 _1852 = _1835.xyz;\n        float _1857 = dot(_1852, world_pos) + _1835.w;\n        bool _1862 = abs(_1843) > 0.5f;\n        bool _1870;\n        if (!_1862)\n        {\n            _1870 = abs(_1850) > 0.5f;\n        }\n        else\n        {\n            _1870 = _1862;\n        }\n        bool _1878;\n        if (!_1870)\n        {\n            _1878 = abs(_1857) > 0.5f;\n        }\n        else\n        {\n            _1878 = _1870;\n        }\n        if (_1878)\n        {\n            continue;\n        }\n        float _1893 = clamp(dot(geo_normal, normalize(_1852)) * _1810.z, 0.0f, 1.0f);\n        if (_1893 <= 0.0f)\n        {\n            continue;\n        }\n        float _1913 = (clamp((0.5f - abs(_1857)) * 10.0f, 0.0f, 1.0f) * _1893) * _1810.x;\n        float2 _1921 = float2(_1843 + 0.5f, 0.5f - _1850);\n        float2 _1931 = float2(dot(_1838, _1727), dot(_1845, _1727));\n        float2 _1941 = float2(dot(_1838, _1730), dot(_1845, _1730));\n        int param_8 = _1805 + 5;\n        float4 _1946 = fa_light_texel(param_8);\n        int param_9 = _1805 + 3;\n        float4 _1951 = fa_light_texel(param_9);\n        int param_10 = _1805 + 4;\n        float4 _1956 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1946.xyz;\n        bool _1966 = _1951.z > _1951.x;\n        if (_1966)\n        {\n            float4 param_11 = _1951;\n            float2 param_12 = _1921;\n            float2 param_13 = _1755;\n            float2 param_14 = _1931;\n            float2 param_15 = _1941;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1765 > 0.5f) && (_1765 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1992 = fa_dc_to_linear(param_16);\n                float4 _8118 = tx;\n                _8118.x = _1992.x;\n                _8118.y = _1992.y;\n                _8118.z = _1992.z;\n                tx = _8118;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1913 * tex_a) * _1946.w, 0.0f, 1.0f).xxx);\n        if (_1956.z > _1956.x)\n        {\n            float4 param_17 = _1956;\n            float2 param_18 = _1921;\n            float2 param_19 = _1755;\n            float2 param_20 = _1931;\n            float2 param_21 = _1941;\n            float4 _2036 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1765 > 1.5f)\n            {\n                float3 param_22 = _2036.xyz;\n                float3 _2046 = fa_dc_to_srgb(param_22);\n                _2040 = _2046;\n            }\n            else\n            {\n                _2040 = _2036.xyz;\n            }\n            float3 _2055 = (_2040 * 2.0f) - 1.0f.xxx;\n            float2 _2060 = _2055.xy * _1810.y;\n            float3 _2082 = (normalize(_1838) * _2060.x) + (normalize(_1845) * _2060.y);\n            float3 _2085 = normalize(normal);\n            normal = normalize(lerp(_2085, normalize((_2085 * max(_2055.z, 0.0500000007450580596923828125f)) + (_2082 - (_2085 * dot(_2085, _2082)))), clamp(_1913 * (_1966 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3911_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3911_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_510_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3852 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3852;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4498 = (1.0f - _510_fa_rpa_tile.w) - _510_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4503 = _510_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4498 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4503)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _510_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4498;\n            }\n        }\n        else\n        {\n            amb = _510_fa_ambient.xyz * _4498;\n        }\n    }\n    bool _4554 = _510_fa_rpa_tile.w > 0.0f;\n    if (_4554)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _510_fa_rpa_tile.xy;\n            float param_4 = _510_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _510_fa_rpa_tile.w);\n        }\n    }\n    bool _4585 = _510_fa_rpb_tile.w > 0.0f;\n    if (_4585)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _510_fa_rpb_tile.xy;\n            float param_7 = _510_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _510_fa_rpb_tile.w);\n        }\n    }\n    if ((_4503 || _4554) || _4585)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3872 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3875 = _3872.x;\n    float _3877 = _3872.z;\n    float2 e = float2(_3875, _3877);\n    if (_3872.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3877)) * ((_3875 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3875)) * ((_3877 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _6418 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _6423 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _6428 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _6433 = fa_light_texel(param_3);\n    bool _6436 = _6433.z < 0.5f;\n    bool _6444;\n    if (!_6436)\n    {\n        _6444 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _6444 = _6436;\n    }\n    if (_6444)\n    {\n        return 0.0f.xxx;\n    }\n    float _6451 = max(_6418.w, 9.9999997473787516355514526367188e-05f);\n    float3 _6454 = _6423.xyz;\n    float3 _6458 = _6418.xyz;\n    float3 _6462 = (fa_world_pos - _6458) / _6451.xxx;\n    float3 _6471 = min(_6462 + 0.5f.xxx, (_6454 - 0.5f.xxx) - _6462);\n    float _6480 = min(_6471.x, min(_6471.y, _6471.z));\n    if (!(_6480 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _6495 = _6454 - 1.0f.xxx;\n    float3 _6496 = clamp(_6462, 0.0f.xxx, _6495);\n    float3 _6504 = min(floor(_6496), max(_6454 - 2.0f.xxx, 0.0f.xxx));\n    float3 _6508 = _6496 - _6504;\n    float3 _6519 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _6451));\n    int _6524 = int(_6428.y + 0.5f);\n    float _6529 = 0.3257350027561187744140625f * n.y;\n    float _6533 = 0.3257350027561187744140625f * n.z;\n    float _6537 = 0.3257350027561187744140625f * n.x;\n    float _6544 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _6551 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _6560 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _6567 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _6580 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _6587 = 8 + int(_6433.w);\n    float _6614;\n    float _6627;\n    float _6641;\n    for (int k = 0; k < _6587; k++)\n    {\n        float _6600 = float(k & 1);\n        float _6604 = float((k >> 1) & 1);\n        float _6608 = float((k >> 2) & 1);\n        if (_6600 > 0.5f)\n        {\n            _6614 = _6508.x;\n        }\n        else\n        {\n            _6614 = 1.0f - _6508.x;\n        }\n        if (_6604 > 0.5f)\n        {\n            _6627 = _6508.y;\n        }\n        else\n        {\n            _6627 = 1.0f - _6508.y;\n        }\n        if (_6608 > 0.5f)\n        {\n            _6641 = _6508.z;\n        }\n        else\n        {\n            _6641 = 1.0f - _6508.z;\n        }\n        float _6651 = (_6614 * _6627) * _6641;\n        if (!(_6651 > 0.0f))\n        {\n            continue;\n        }\n        float3 _6664 = min(_6504 + float3(_6600, _6604, _6608), _6495);\n        int _6684 = int(((_6428.x + _6664.x) + (_6423.x * (_6664.y + (_6423.y * _6664.z)))) + 0.5f);\n        float2 _6699 = float2(float(_6684 % _6524) * 10.0f, 1024.0f + (float(_6684 / _6524) * 11.0f));\n        float2 param_4 = _6699 + float2(9.5f, 10.5f);\n        float4 _6707 = fa_gi_fetch(param_4);\n        bool _6710 = _6707.y < 0.5f;\n        bool _6719;\n        if (!_6710)\n        {\n            _6719 = _6707.x > _6433.y;\n        }\n        else\n        {\n            _6719 = _6710;\n        }\n        if (_6719)\n        {\n            continue;\n        }\n        float3 _6731 = _6519 - (_6458 + (_6664 * _6451));\n        float _6734 = length(_6731);\n        float3 _6740 = _6731 / max(_6734, 9.9999997473787516355514526367188e-05f).xxx;\n        float _6750 = max(9.9999997473787516355514526367188e-05f, (dot(-_6740, n) + 1.0f) * 0.5f);\n        float w = _6651 * (_6750 * _6750);\n        float3 param_5 = _6740;\n        float2 param_6 = (_6699 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _6769 = fa_gi_fetch(param_6);\n        float _6776 = _6734 / max(_6428.z, 9.9999997473787516355514526367188e-05f);\n        float _6779 = _6769.x;\n        if (_6776 > _6779)\n        {\n            float _6792 = max(_6769.y - (_6779 * _6779), 0.0f);\n            float _6797 = _6776 - _6779;\n            float _6806 = _6792 / max(_6792 + (_6797 * _6797), 9.9999999600419720025001879548654e-13f);\n            w *= ((_6806 * _6806) * _6806);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _6699 + float2(0.5f, 10.5f);\n        float2 param_8 = _6699 + float2(1.5f, 10.5f);\n        float2 param_9 = _6699 + float2(2.5f, 10.5f);\n        float2 param_10 = _6699 + float2(3.5f, 10.5f);\n        float2 param_11 = _6699 + float2(4.5f, 10.5f);\n        float2 param_12 = _6699 + float2(5.5f, 10.5f);\n        float2 param_13 = _6699 + float2(6.5f, 10.5f);\n        float2 param_14 = _6699 + float2(7.5f, 10.5f);\n        float2 param_15 = _6699 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _6529)) + (fa_gi_fetch(param_9).xyz * _6533)) + (fa_gi_fetch(param_10).xyz * _6537)) + (fa_gi_fetch(param_11).xyz * _6544)) + (fa_gi_fetch(param_12).xyz * _6551)) + (fa_gi_fetch(param_13).xyz * _6560)) + (fa_gi_fetch(param_14).xyz * _6567)) + (fa_gi_fetch(param_15).xyz * _6580)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_6480 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _6932;\n    if (_510_fa_gi.z > 0.5f)\n    {\n        _6932 = _6433.x;\n    }\n    else\n    {\n        _6932 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_6428.w * _6932);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _6956 = normalize(_510_fa_camera_pos.xyz - fa_world_pos);\n    int _6961 = int(_510_fa_gi.x + 0.5f);\n    int _6966 = int(_510_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _6966) && (k < 8); k++)\n    {\n        int param = _6961 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _6956;\n        float3 _6991 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6996 = param_3 * left;\n        acc += (_6991 * _6996);\n        left -= _6996;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_510_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7025 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _7025;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_510_fa_gi_px.x > 0.5f)\n    {\n        float4 _7067 = float4(fa_world_pos, 1.0f);\n        float2 _7086 = float2(dot(_510_fa_ct_vpx, _7067), dot(_510_fa_ct_vpy, _7067)) / max(dot(_510_fa_ct_vpw, _7067), 9.9999997473787516355514526367188e-05f).xx;\n        float _7095;\n        if (_510_fa_ct_a.y > 0.5f)\n        {\n            _7095 = (_7086.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7095 = 0.5f - (_7086.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_7086.x * 0.5f) + 0.5f, _7095) * _510_fa_ct_a.zw), int2(0, 0), int2(_510_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_510_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _510_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_510_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4685 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4693 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4696 = int(_4685);\n    int _4699 = int(_4693);\n    float _4709 = _4693 - float(_4699);\n    int _4764 = (_4696 * 9) + _4699;\n    int _4784 = ((_4696 + 1) * 9) + _4699;\n    return lerp(lerp(_4760[_4764], _4760[_4764 + 1], _4709), lerp(_4760[_4784], _4760[_4784 + 1], _4709), _4685 - float(_4696));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _7842 = false;\n    float _7843 = 1.0f;\n    float _7844 = 1.0f;\n    float _7845 = 1.0f;\n    float _7846 = 0.0f;\n    float _7847 = 0.0f;\n    float _7848 = 0.0f;\n    float _7849 = 0.0f;\n    float _7851 = 1.0f;\n    bool _7852 = false;\n    float3 _7853 = 0.0f.xxx;\n    float _7854 = 1.0f;\n    float _7855 = 1.0f;\n    float _7856 = 1.0f;\n    float _7857 = 0.0f;\n    float _7858 = 0.0f;\n    float3 _7859 = float3(1.0f, 0.0f, 0.0f);\n    float3 _7860 = float3(0.0f, 0.0f, 1.0f);\n    float _7861 = 1.0f;\n    float _7862 = 1.0f;\n    bool _7863 = false;\n    float _7864 = 0.0f;\n    float3 _7865 = float3(1.0f, 0.0f, 0.0f);\n    float _7866 = 0.0f;\n    float _7867 = 0.0f;\n    float3 _7868 = 1.0f.xxx;\n    float _7869 = 0.0f;\n    float _4844 = clamp(s.specular, 0.0f, 1.0f);\n    float _4848 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4853 = (_4844 != 1.0f) || (_4848 != 1.5f);\n    bool _4862;\n    if (!_4853)\n    {\n        _4862 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _4862 = _4853;\n    }\n    if (_4862)\n    {\n        float _4870 = (_4848 - 1.0f) / (_4848 + 1.0f);\n        f0 = lerp(min((_4870 * _4870).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4844, s.albedo, metallic.xxx);\n        _7843 = lerp(_4844, 1.0f, metallic);\n        _7842 = true;\n    }\n    float _4897 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_4897 > 0.0f)\n    {\n        float _4905 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _7846 = _4897;\n        _7847 = _4905;\n        float _4912 = _4905 * _4905;\n        _7848 = _4912;\n        _7849 = _4912 * _4912;\n        float _4924 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _7851 = _4924;\n        _7844 = 1.0f - (_4897 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _4924, 0.0f, 1.0f), 5.0f))));\n        _7842 = true;\n    }\n    float3 _4943 = max(s.sheen_color, 0.0f.xxx);\n    float _4952 = max(_4943.x, max(_4943.y, _4943.z));\n    if (_4952 > 0.0f)\n    {\n        float _4960 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _7852 = true;\n        _7853 = _4943;\n        _7854 = _4960;\n        _7855 = _4960 * _4960;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _4960;\n        float _4977 = fa_sheen_albedo(param, param_1);\n        _7857 = _4977;\n        _7856 = 1.0f - min(_4952 * _4977, 1.0f);\n        _7842 = true;\n    }\n    _7845 = _7844 * _7856;\n    float _4996 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_4996 != 0.0f)\n    {\n        float3 _5011 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5011;\n        if (dot(_5011, _5011) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5023 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5023.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5023.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5023.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5027 = t;\n        float3 _5028 = normalize(_5027);\n        t = _5028;\n        float3 _5053 = normalize((_5028 * cos(s.anisotropy_rotation)) + ((cross(n, _5028) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _7859 = _5053;\n        _7860 = cross(n, _5053);\n        float _5063 = roughness * roughness;\n        float _5069 = lerp(_5063, 1.0f, _4996 * _4996);\n        bool _5071 = _4996 > 0.0f;\n        _7861 = _5071 ? _5069 : _5063;\n        _7862 = _5071 ? _5063 : _5069;\n        _7858 = _4996;\n        _7842 = true;\n    }\n    float _5088 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5088 > 0.0f)\n    {\n        float3 _5103 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5103;\n        if (dot(_5103, _5103) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5114 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5114.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5114.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5114.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5118 = t_1;\n        float3 _5119 = normalize(_5118);\n        t_1 = _5119;\n        float3 _5128 = cross(n, _5119) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _7865 = normalize((t_1 * s.hair_flow.x) + (_5128 * s.hair_flow.y));\n        }\n        else\n        {\n            _7865 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5128 * sin(s.anisotropy_rotation)));\n        }\n        _7863 = true;\n        _7864 = _5088;\n        _7866 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _7867 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _7868 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _7869 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5088;\n        _7842 = true;\n    }\n    FaLayers _7898 = { _7842, _7843, _7844, _7845, _7846, _7847, _7848, _7849, i.world_normal, _7851, _7852, _7853, _7854, _7855, _7856, _7857, _7858, _7859, _7860, _7861, _7862, _7863, _7864, _7865, _7866, _7867, _7868, _7869 };\n    return _7898;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4649 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4652 = _4649.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4652 * _4652, exp2((-9.27999973297119140625f) * ndv)) * _4652) + _4649.y)) + _4649.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4092 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4099 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4106 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4112 = dot(bx.xyz, d);\n    float _4116 = dot(by.xyz, d);\n    float _4120 = dot(bz.xyz, d);\n    float _4126;\n    if (_4112 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4126 = (1.0f - _4092) / _4112;\n    }\n    else\n    {\n        float _4140;\n        if (_4112 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4140 = ((-1.0f) - _4092) / _4112;\n        }\n        else\n        {\n            _4140 = 1000000015047466219876688855040.0f;\n        }\n        _4126 = _4140;\n    }\n    float tx = _4126;\n    float _4157;\n    if (_4116 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4157 = (1.0f - _4099) / _4116;\n    }\n    else\n    {\n        float _4170;\n        if (_4116 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4170 = ((-1.0f) - _4099) / _4116;\n        }\n        else\n        {\n            _4170 = 1000000015047466219876688855040.0f;\n        }\n        _4157 = _4170;\n    }\n    float ty = _4157;\n    float _4186;\n    if (_4120 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4186 = (1.0f - _4106) / _4120;\n    }\n    else\n    {\n        float _4199;\n        if (_4120 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4199 = ((-1.0f) - _4106) / _4120;\n        }\n        else\n        {\n            _4199 = 1000000015047466219876688855040.0f;\n        }\n        _4186 = _4199;\n    }\n    float _4211 = tx;\n    float _4214 = (_4211 > 0.0f) ? _4211 : 1000000015047466219876688855040.0f;\n    tx = _4214;\n    float _4215 = ty;\n    float _4218 = (_4215 > 0.0f) ? _4215 : 1000000015047466219876688855040.0f;\n    ty = _4218;\n    float _4228 = min(_4214, min(_4218, (_4186 > 0.0f) ? _4186 : 1000000015047466219876688855040.0f));\n    if (_4228 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4244 = (fa_world_pos + (d * _4228)) - posw.xyz;\n    float3 _4249;\n    if (dot(_4244, _4244) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4249 = normalize(_4244);\n    }\n    else\n    {\n        _4249 = d;\n    }\n    return _4249;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _3924;\n    if (lv == 0)\n    {\n        _3924 = 0.0f;\n    }\n    else\n    {\n        _3924 = res + 2.0f;\n    }\n    float _3934;\n    if (lv == 0)\n    {\n        _3934 = 0.0f;\n    }\n    else\n    {\n        _3934 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_3924, _3934)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _3980;\n    if (res > 64.5f)\n    {\n        _3980 = 5.0f;\n    }\n    else\n    {\n        _3980 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _3995 = clamp(rough, 0.0f, 1.0f) * (_3980 - 1.0f);\n    int _4002 = int(min(floor(_3995), _3980 - 2.0f));\n    float _4007 = _3995 - float(_4002);\n    float3 param = d;\n    float2 _4011 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4002;\n    float2 param_4 = _4011;\n    float3 _4021 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4007 < 0.00200000009499490261077880859375f)\n    {\n        return _4021;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4002 + 1;\n    float2 param_8 = _4011;\n    return lerp(_4021, fa_probe_level(param_5, param_6, param_7, param_8), _4007.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4267 = (1.0f - _510_fa_rpa_tile.w) - _510_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4271 = _4267 > 0.0005000000237487256526947021484375f;\n    bool _4278;\n    if (_4271)\n    {\n        _4278 = _510_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float _4284 = rough * rough;\n        float _4315 = 0.60000002384185791015625f * _4284;\n        outc = lerp(lerp(_510_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_510_fa_env_horizon.xyz, _510_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4284)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4315, 0.0500000007450580596923828125f + _4315, d.y).xxx), ((_510_fa_env_sky.xyz + _510_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4284 * 0.60000002384185791015625f).xxx) * _4267;\n    }\n    float4 _4379;\n    float4 _4400;\n    float4 _4414;\n    float4 _4428;\n    float4 _4442;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _510_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4267;\n        bool _4369;\n        if (_4271)\n        {\n            _4369 = _510_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4369 = _4271;\n        }\n        bool run = _4369;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4379 = _510_fa_rpa_tile;\n            }\n            else\n            {\n                _4379 = _510_fa_rpb_tile;\n            }\n            origin = _4379.xy;\n            res = _4379.z;\n            wgt = _4379.w;\n            run = _4379.w > 0.0f;\n            if (t == 1)\n            {\n                _4400 = _510_fa_rpa_pos;\n            }\n            else\n            {\n                _4400 = _510_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4414 = _510_fa_rpa_bx;\n            }\n            else\n            {\n                _4414 = _510_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4428 = _510_fa_rpa_by;\n            }\n            else\n            {\n                _4428 = _510_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4442 = _510_fa_rpa_bz;\n            }\n            else\n            {\n                _4442 = _510_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4400;\n                float4 param_2 = _4414;\n                float4 param_3 = _4428;\n                float4 param_4 = _4442;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5207 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5207, _5207) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5207), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5235;\n            if (L.aniso >= 0.0f)\n            {\n                _5235 = L.b;\n            }\n            else\n            {\n                _5235 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5235, v), _5235), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5266 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5266.x) + (L.f90.xxx * _5266.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5336 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5336.x) + _5336.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5387 = clamp(s.metallic, 0.0f, 1.0f);\n    float _5391 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _5402 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5402;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5387;\n    float param_5 = _5391;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _5387.xxx);\n    FaLayers _5419 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5419;\n    float3 param_8 = _5402;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5391;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_510_fa_cl_info.x) + int(_510_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_510_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5696;\n    if (fa_lm.z > 0.5f)\n    {\n        _5696 = 0.0f;\n    }\n    else\n    {\n        _5696 = 1.0f - clamp(_510_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5707 = _5696 < 1.0f;\n    bool _5713;\n    if (_5707)\n    {\n        int param = li;\n        _5713 = fa_light_baked(param);\n    }\n    else\n    {\n        _5713 = _5707;\n    }\n    return _5713 ? _5696 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _688 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _701 = (c - (ru * hx)) - p;\n        float3 _707 = ru * (2.0f * hx);\n        float _713 = max(dot(_707, _707), 9.9999999392252902907785028219223e-09f);\n        float _717 = dot(_701, _707);\n        float t = clamp((-_717) / _713, 0.0f, 1.0f);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06f * _713))\n            {\n                t = clamp(((dot(r, _701) * _732) - _717) / _738, 0.0f, 1.0f);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    float3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0f)\n        {\n            q = p + (r * _788);\n        }\n    }\n    float3 _801 = q - c;\n    float2 xy = float2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5f)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _569_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _569_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _623 = atan2(_612, _608) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _623 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_623 - floor(_623)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _459 = abs(d);\n    float _461 = _459.x;\n    float _463 = _459.y;\n    bool _464 = _461 >= _463;\n    bool _472;\n    if (_464)\n    {\n        _472 = _461 >= _459.z;\n    }\n    else\n    {\n        _472 = _464;\n    }\n    int _473;\n    if (_472)\n    {\n        _473 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _487;\n        if (_463 >= _459.z)\n        {\n            _487 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _487 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _473 = _487;\n    }\n    return _473;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _854 = fa_light_base(param);\n    bool _858 = _510_fa_ambient.w > 4.5f;\n    int param_1 = _854;\n    float4 _862 = fa_light_texel(param_1);\n    int param_2 = _854 + 1;\n    float4 _867 = fa_light_texel(param_2);\n    float _870 = _867.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _882 = _858 && (_870 > 2.5f);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5f;\n    float3 l;\n    if (_884)\n    {\n        l = normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            float4 _898 = fa_light_texel(param_3);\n            if (_898.z > 0.5f)\n            {\n                int param_4 = _854 + 4;\n                float4 _908 = fa_light_texel(param_4);\n                int param_5 = _854 + 5;\n                float4 _913 = fa_light_texel(param_5);\n                float2 param_6 = _898.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _943 = _862.xyz;\n        float3 _945 = _943 - world_pos;\n        float3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = max(_948 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _854 + 4;\n            float4 _972 = fa_light_texel(param_9);\n            int param_10 = _854 + 5;\n            float4 _977 = fa_light_texel(param_10);\n            int param_11 = _854 + 6;\n            float4 _982 = fa_light_texel(param_11);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            float3 _990 = normalize(fa_light_texel(param_12).xyz);\n            bool _992 = _983 > 1.5f;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0f;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            float3 r = 0.0f.xxx;\n            float3 _1009 = _510_fa_camera_pos.xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5f;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-normalize(_1009), normalize(n));\n            }\n            float3 param_13 = _943;\n            float3 param_14 = _990;\n            float3 param_15 = _972.xyz;\n            float3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / max(_1057, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1071 = reach / max(_862.w, 0.001000000047497451305389404296875f);\n        float _1077 = clamp(1.0f - (_1071 * _1071), 0.0f, 1.0f);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0f;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5f;\n        if ((_870 > 1.5f) && _1090)\n        {\n            int param_22 = _854 + 2;\n            float4 _1098 = fa_light_texel(param_22);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            float4 _1113 = fa_light_texel(param_23);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5f)\n            {\n                cos_inner = lerp(_1108, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5f))\n        {\n            int param_24 = _854 + 6;\n            float4 _1138 = fa_light_texel(param_24);\n            if (_1138.z > 0.5f)\n            {\n                float3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                float3 _1160 = fa_light_texel(param_25).xyz;\n                float3 _1164 = fa_light_texel(param_26).xyz;\n                float3 _1173 = float3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                float3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1204 = float2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1208 = _1177 / 3;\n                float2 param_31 = _1138.xy + (float2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1204.x), 0.5f - (0.5f * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _854 + 7;\n            float4 _1238 = fa_light_texel(param_33);\n            if (_1238.z > 0.5f)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                float2 param_37 = _1238.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                float4 _1285 = fa_light_texel(param_42);\n                int param_43 = _854 + 7;\n                float4 _1290 = fa_light_texel(param_43);\n                bool _1293 = _1285.z > 0.5f;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5f;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    float4 _1307 = fa_light_texel(param_44);\n                    float3 _1311 = normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    float4 _1316 = fa_light_texel(param_45);\n                    int param_46 = _854 + 5;\n                    float4 _1321 = fa_light_texel(param_46);\n                    if (_1293)\n                    {\n                        float3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5f / max(dot(_1329, _1311) * (sqrt(max(1.0f - (_1336 * _1336), 0.0f)) / max(_1336, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1285.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1329, _1316.xyz) * _1352), 0.5f - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1290.z > 0.5f)\n                    {\n                        float2 param_49 = _1290.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1311;\n                        float3 param_52 = _1316.xyz;\n                        float3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7830 = _867.xyz * atten;\n    if (_858)\n    {\n        _7830 *= fa_light_tint;\n    }\n    int _1420;\n    if (_884)\n    {\n        _1420 = 0;\n    }\n    else\n    {\n        _1420 = ((_870 > 1.5f) && (_870 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _7841 = { l, _7830, atten, 1.0f, dist, _1420 };\n    return _7841;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3394 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3397 = _3394.w > 0.5f;\n    bool _3407;\n    if (_3397)\n    {\n        _3407 = abs(d - _3394.x) <= tol;\n    }\n    else\n    {\n        _3407 = _3397;\n    }\n    if (_3407)\n    {\n        best = min(best, mod(floor(_3394.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2209 = fa_shadow_depth(param, param_1);\n    float _2213;\n    if (conv.x < 0.5f)\n    {\n        _2213 = _2209;\n    }\n    else\n    {\n        _2213 = (conv.y * conv.z) / (conv.z - (_2209 * (conv.z - conv.y)));\n    }\n    return _2213;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2259 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2265 = float2(cos(_2259), sin(_2259));\n    float2 dir = _2265;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2274;\n        if (k < 0.0f)\n        {\n            _2274 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2274 = k;\n        }\n        float _2293 = clamp((_2274 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2312 = sqrt((float(i) + 0.5f) * 0.0625f) * _2293;\n            float2 param_3 = uv + (dir * (_2162_fa_shadow_bias.zw * _2312));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2326 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2326 < (zr - (_2312 * plane)))\n            {\n                sum += _2326;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2354 = sum / cnt;\n        float _2364;\n        if (k < 0.0f)\n        {\n            _2364 = (-k) / max(_2354, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2364 = k;\n        }\n        radius = clamp(((max(zr - _2354, 0.0f) * unit) * _2364) / texel_m, 1.5f, 16.0f);\n        dir = _2265;\n    }\n    float lit = 0.0f;\n    int _2390 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2390; i_1++)\n    {\n        float _2409 = sqrt((float(i_1) + 0.5f) / float(_2390)) * radius;\n        float2 param_7 = uv + (dir * (_2162_fa_shadow_bias.zw * _2409));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2409 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2390);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2614 = _510_fa_pbr.z < 0.5f;\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = _2162_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2162_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2634 = fa_light_texel(param);\n    float _2635 = _2634.x;\n    if (_2635 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2644 = int(_2635 + 0.5f);\n    int param_1 = _2644;\n    float4 _2648 = fa_light_texel(param_1);\n    int param_2 = _2644 + 1;\n    float4 _2653 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2656 = _2648.y;\n    if (_2656 > 0.0f)\n    {\n        float _2673 = 1.0f - smoothstep(0.75f * _2656, _2656, length(world - _2162_fa_shadow_eye.xyz));\n        fade = _2673;\n        if (_2673 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2648.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2697 = (_2644 + 2) + (face * 6);\n    int param_4 = _2697;\n    int param_5 = _2697 + 1;\n    int param_6 = _2697 + 3;\n    float4 _2711 = fa_light_texel(param_6);\n    int param_7 = _2697 + 4;\n    float4 _2716 = fa_light_texel(param_7);\n    int param_8 = _2697 + 5;\n    float4 _2721 = fa_light_texel(param_8);\n    float _2733 = _2721.x * max(dot(_2711, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2738 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2761 = clamp(dot(n, _2711.xyz), -1.0f, 1.0f);\n    float _2780 = min(sqrt(1.0f - (_2761 * _2761)) / max(abs(dot(n, world - lpos)) / max(dot(_2711, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2783 = _2653.y;\n    float _2785;\n    if (_2783 > 0.0f)\n    {\n        _2785 = _2783;\n    }\n    else\n    {\n        _2785 = 1.5f * _2733;\n    }\n    float4 _2805 = float4(world + (n * (_2785 * sqrt(1.0f - (_2738 * _2738)))), 1.0f);\n    float _2809 = dot(_2711, _2805);\n    float _2812 = _2721.y;\n    if (_2809 < _2812)\n    {\n        return 1.0f;\n    }\n    float2 _2827 = float2(dot(fa_light_texel(param_4), _2805), dot(fa_light_texel(param_5), _2805)) / _2809.xx;\n    float _2829 = _2827.x;\n    bool _2832 = _2829 < _2716.x;\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2829 > _2716.z;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2827.y < _2716.y;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2859;\n    if (!_2850)\n    {\n        _2859 = _2827.y > _2716.w;\n    }\n    else\n    {\n        _2859 = _2850;\n    }\n    if (_2859)\n    {\n        return 1.0f;\n    }\n    float _2865 = _2653.x;\n    float _2867;\n    if (_2865 > 0.0f)\n    {\n        _2867 = _2865;\n    }\n    else\n    {\n        _2867 = 1.5f * _2733;\n    }\n    float2 param_9 = _2827;\n    float4 param_10 = _2716;\n    float param_11 = _2809 - (_2867 * (1.0f + (0.5f * _2780)));\n    float param_12 = _2733;\n    float param_13 = 1.0f;\n    float param_14 = _2721.z * 0.25f;\n    float param_15 = (_2733 * min(_2780, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2812, _2721.z);\n    int param_17 = int(_2648.z + 0.5f);\n    float param_18 = _2648.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3427 = _510_fa_ct_b.w > 0.5f;\n    bool _3433;\n    if (_3427)\n    {\n        _3433 = _510_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3433 = _3427;\n    }\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = _2162_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    if (_3439)\n    {\n        int param = (int(_2162_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3451 = fa_light_texel(param);\n        float _3452 = _3451.z;\n        if (_3452 > 0.5f)\n        {\n            traced = true;\n            float _3465 = dot(_510_fa_ct_fwd.xyz, world) + _510_fa_ct_fwd.w;\n            float _3471 = ((0.00200000009499490261077880859375f * _3465) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3477 = float4(world, 1.0f);\n            float _3482 = dot(_510_fa_ct_vpw, _3477);\n            if (_3482 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3499 = float2(dot(_510_fa_ct_vpx, _3477), dot(_510_fa_ct_vpy, _3477)) / _3482.xx;\n                float _3504 = (_3499.x * 0.5f) + 0.5f;\n                float _3508;\n                if (_510_fa_ct_a.y > 0.5f)\n                {\n                    _3508 = (_3499.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3508 = 0.5f - (_3499.y * 0.5f);\n                }\n                bool _3524 = _3504 >= 0.0f;\n                bool _3530;\n                if (_3524)\n                {\n                    _3530 = _3504 < 1.0f;\n                }\n                else\n                {\n                    _3530 = _3524;\n                }\n                bool _3536;\n                if (_3530)\n                {\n                    _3536 = _3508 >= 0.0f;\n                }\n                else\n                {\n                    _3536 = _3530;\n                }\n                bool _3542;\n                if (_3536)\n                {\n                    _3542 = _3508 < 1.0f;\n                }\n                else\n                {\n                    _3542 = _3536;\n                }\n                if (_3542)\n                {\n                    int2 _3549 = int2(_510_fa_ct_a.zw);\n                    int2 _3560 = clamp(int2(float2(_3504, _3508) * _510_fa_ct_a.zw), int2(0, 0), _3549 - int2(1, 1));\n                    float _3564;\n                    if (_3452 < 1.5f)\n                    {\n                        _3564 = 1.0f;\n                    }\n                    else\n                    {\n                        _3564 = (_3452 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3579 = fa_screen_tex.Load(int3(_3560, 0));\n                    bool _3582 = _3579.w > 0.5f;\n                    bool _3592;\n                    if (_3582)\n                    {\n                        _3592 = abs(_3465 - _3579.x) <= _3471;\n                    }\n                    else\n                    {\n                        _3592 = _3582;\n                    }\n                    if (_3592)\n                    {\n                        best = mod(floor(_3579.z / _3564), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3560 + int2(-1, -1);\n                        int2 param_2 = _3549;\n                        float param_3 = _3465;\n                        float param_4 = _3471;\n                        float param_5 = _3564;\n                        float param_6 = best;\n                        float _3618 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3618;\n                        int2 param_7 = _3560 + int2(0, -1);\n                        int2 param_8 = _3549;\n                        float param_9 = _3465;\n                        float param_10 = _3471;\n                        float param_11 = _3564;\n                        float param_12 = _3618;\n                        float _3633 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3633;\n                        int2 param_13 = _3560 + int2(1, -1);\n                        int2 param_14 = _3549;\n                        float param_15 = _3465;\n                        float param_16 = _3471;\n                        float param_17 = _3564;\n                        float param_18 = _3633;\n                        float _3648 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3648;\n                        int2 param_19 = _3560 + int2(-1, 0);\n                        int2 param_20 = _3549;\n                        float param_21 = _3465;\n                        float param_22 = _3471;\n                        float param_23 = _3564;\n                        float param_24 = _3648;\n                        float _3663 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3663;\n                        int2 param_25 = _3560 + int2(1, 0);\n                        int2 param_26 = _3549;\n                        float param_27 = _3465;\n                        float param_28 = _3471;\n                        float param_29 = _3564;\n                        float param_30 = _3663;\n                        float _3678 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3678;\n                        int2 param_31 = _3560 + int2(-1, 1);\n                        int2 param_32 = _3549;\n                        float param_33 = _3465;\n                        float param_34 = _3471;\n                        float param_35 = _3564;\n                        float param_36 = _3678;\n                        float _3693 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3693;\n                        int2 param_37 = _3560 + int2(0, 1);\n                        int2 param_38 = _3549;\n                        float param_39 = _3465;\n                        float param_40 = _3471;\n                        float param_41 = _3564;\n                        float param_42 = _3693;\n                        float _3708 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3708;\n                        int2 param_43 = _3560 + int2(1, 1);\n                        int2 param_44 = _3549;\n                        float param_45 = _3465;\n                        float param_46 = _3471;\n                        float param_47 = _3564;\n                        float param_48 = _3708;\n                        float _3723 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3723;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3726 = !traced;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = _510_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2152;\n    if (i == 0)\n    {\n        _2152 = _2162_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2168;\n        if (i == 1)\n        {\n            _2168 = _2162_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2176;\n            if (i == 2)\n            {\n                _2176 = _2162_fa_shadow_split.z;\n            }\n            else\n            {\n                _2176 = _2162_fa_shadow_split.w;\n            }\n            _2168 = _2176;\n        }\n        _2152 = _2168;\n    }\n    return _2152;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2455 = max(_2162_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2460 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2466 = sqrt(1.0f - (_2460 * _2460));\n    float _2474 = min(_2466 / max(_2460, 0.20000000298023223876953125f), 4.0f);\n    float _2479;\n    if (_2162_fa_shadow_bias.y > 0.0f)\n    {\n        _2479 = _2162_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2479 = 1.5f * _2162_fa_shadow_info[ci].x;\n    }\n    float4 _2504 = mul(float4(world + (n * (_2479 * _2466)), 1.0f), _2162_fa_shadow_mat[ci]);\n    float _2511 = _2504.x;\n    bool _2514 = _2511 < _2162_fa_shadow_rect[ci].x;\n    bool _2523;\n    if (!_2514)\n    {\n        _2523 = _2511 > _2162_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2523 = _2514;\n    }\n    bool _2532;\n    if (!_2523)\n    {\n        _2532 = _2504.y < _2162_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2532 = _2523;\n    }\n    bool _2541;\n    if (!_2532)\n    {\n        _2541 = _2504.y > _2162_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2541 = _2532;\n    }\n    bool _2548;\n    if (!_2541)\n    {\n        _2548 = _2504.z > 1.0f;\n    }\n    else\n    {\n        _2548 = _2541;\n    }\n    if (_2548)\n    {\n        return -1.0f;\n    }\n    float _2556;\n    if (_2162_fa_shadow_bias.x > 0.0f)\n    {\n        _2556 = _2162_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2556 = 1.5f * _2162_fa_shadow_info[ci].x;\n    }\n    float2 param = _2504.xy;\n    float4 param_1 = _2162_fa_shadow_rect[ci];\n    float param_2 = _2504.z - ((_2556 * (1.0f + (0.5f * _2474))) / _2455);\n    float param_3 = _2162_fa_shadow_info[ci].x;\n    float param_4 = _2455;\n    float param_5 = _2455 * 0.25f;\n    float param_6 = ((_2162_fa_shadow_info[ci].x * min(_2474, 3.0f)) * 0.5f) / _2455;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2162_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2162_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_510_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2934 = int(_2162_fa_shadow_cfg.x + 0.5f);\n    if (_2934 < 1)\n    {\n        return 1.0f;\n    }\n    float _2949 = dot(world - _2162_fa_shadow_eye.xyz, _2162_fa_shadow_fwd.xyz);\n    int param = _2934 - 1;\n    if (_2949 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2961 = _2934 > 1;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2949 > _2162_fa_shadow_split.x;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 1;\n    }\n    bool _2972 = _2934 > 2;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2949 > _2162_fa_shadow_split.y;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 2;\n    }\n    bool _2983 = _2934 > 3;\n    bool _2990;\n    if (_2983)\n    {\n        _2990 = _2949 > _2162_fa_shadow_split.z;\n    }\n    else\n    {\n        _2990 = _2983;\n    }\n    if (_2990)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3001 = min(_2934, 4);\n    float _3042;\n    for (int c = ci; c < _3001; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3021 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3021;\n            break;\n        }\n        if (_3021 < 0.0f)\n        {\n            continue;\n        }\n        s = _3021;\n        ci = c;\n        if (_2162_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3042 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3042 = _2162_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3061 = _2162_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3042, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2949 - (fa_shadow_split_at(param_7) - _3061)) / _3061, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3093;\n        if ((ci + 1) < _2934)\n        {\n            _3093 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3093 = 1.0f;\n        }\n        s = lerp(s, _3093, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3201 = _510_fa_ct_b.y > 0.5f;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = _510_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    if (_3207)\n    {\n        float _3221 = dot(_510_fa_ct_fwd.xyz, fa_world_pos) + _510_fa_ct_fwd.w;\n        float4 _3229 = float4(fa_world_pos, 1.0f);\n        float _3235 = dot(_510_fa_ct_vpw, _3229);\n        if (_3235 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3254 = float2(dot(_510_fa_ct_vpx, _3229), dot(_510_fa_ct_vpy, _3229)) / _3235.xx;\n            float _3259 = (_3254.x * 0.5f) + 0.5f;\n            float _3263;\n            if (_510_fa_ct_a.y > 0.5f)\n            {\n                _3263 = (_3254.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3263 = 0.5f - (_3254.y * 0.5f);\n            }\n            bool _3279 = _3259 >= 0.0f;\n            bool _3285;\n            if (_3279)\n            {\n                _3285 = _3259 < 1.0f;\n            }\n            else\n            {\n                _3285 = _3279;\n            }\n            bool _3291;\n            if (_3285)\n            {\n                _3291 = _3263 >= 0.0f;\n            }\n            else\n            {\n                _3291 = _3285;\n            }\n            bool _3297;\n            if (_3291)\n            {\n                _3297 = _3263 < 1.0f;\n            }\n            else\n            {\n                _3297 = _3291;\n            }\n            if (_3297)\n            {\n                float4 _3322 = fa_screen_tex.Load(int3(clamp(int2(float2(_3259, _3263) * _510_fa_ct_a.zw), int2(0, 0), int2(_510_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3325 = _3322.w > 0.5f;\n                bool _3341;\n                if (_3325)\n                {\n                    _3341 = abs(_3221 - _3322.x) <= (((0.00200000009499490261077880859375f * _3221) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3341 = _3325;\n                }\n                if (_3341)\n                {\n                    rt_hit = true;\n                    rt_vis = _3322.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3348 = !rt_hit;\n    bool _3355;\n    if (!_3348)\n    {\n        _3355 = _510_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3355 = _3348;\n    }\n    if (_3355)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3371;\n        if (_510_fa_ct_b.z > 0.5f)\n        {\n            _3371 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3371 = rt_vis;\n        }\n        return _3371;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5440 = _510_fa_ct_a.x < 0.5f;\n    bool _5447;\n    if (!_5440)\n    {\n        _5447 = _2162_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5447 = _5440;\n    }\n    if (_5447)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2162_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5460 = fa_light_texel(param);\n    float _5461 = _5460.y;\n    float len = _5461;\n    if (_5461 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5473 = length(world - _510_fa_camera_pos.xyz);\n    float _5482 = 1.0f - smoothstep(0.5f * _510_fa_ct_b.x, _510_fa_ct_b.x, _5473);\n    if (_5482 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5488 = len;\n    float _5491 = min(_5488, 0.89999997615814208984375f * dist);\n    len = _5491;\n    float _5496 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5473);\n    float _5501 = _5496 + (0.5f * _5491);\n    float3 _5507 = world + (gn * _5496);\n    float _5509 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5570;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5524 = (float(k) + _5509) * 0.083333335816860198974609375f;\n        float3 _5532 = _5507 + (l * (_5524 * len));\n        float4 _5538 = float4(_5532, 1.0f);\n        float _5543 = dot(_510_fa_ct_vpw, _5538);\n        if (_5543 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5561 = float2(dot(_510_fa_ct_vpx, _5538), dot(_510_fa_ct_vpy, _5538)) / _5543.xx;\n        float _5565 = _5561.x * 0.5f;\n        float _5566 = _5565 + 0.5f;\n        if (_510_fa_ct_a.y > 0.5f)\n        {\n            _5570 = (_5561.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5570 = 0.5f - (_5561.y * 0.5f);\n        }\n        bool _5586 = _5566 < 0.0f;\n        bool _5593;\n        if (!_5586)\n        {\n            _5593 = _5566 >= 1.0f;\n        }\n        else\n        {\n            _5593 = _5586;\n        }\n        bool _5600;\n        if (!_5593)\n        {\n            _5600 = _5570 < 0.0f;\n        }\n        else\n        {\n            _5600 = _5593;\n        }\n        bool _5607;\n        if (!_5600)\n        {\n            _5607 = _5570 >= 1.0f;\n        }\n        else\n        {\n            _5607 = _5600;\n        }\n        if (_5607)\n        {\n            break;\n        }\n        float4 _5631 = fa_screen_tex.Load(int3(clamp(int2(float2(_5566, _5570) * _510_fa_ct_a.zw), int2(0, 0), int2(_510_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5631.w < 0.5f)\n        {\n            continue;\n        }\n        float _5649 = (dot(_510_fa_ct_fwd.xyz, _5532) + _510_fa_ct_fwd.w) - _5631.x;\n        if ((_5649 > _5496) && (_5649 < _5501))\n        {\n            occ = max(occ, (1.0f - (_5524 * _5524)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5566, 0.5f - _5565), min(_5570, 1.0f - _5570))));\n        }\n    }\n    return 1.0f - (occ * _5482);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _5781 = fa_baked_keep(param);\n    if (_5781 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _7996 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _7996;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5807 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _7998 = _5807.color;\n    float _7999 = _5807.attenuation;\n    float _8000 = _5807.shadow;\n    bool _5810 = _5807.type == 0;\n    if (_5810 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5807.direction;\n        float _5821 = fa_shadow_factor(param_5, param_6);\n        _8000 = _5821;\n        _7998 *= _5821;\n    }\n    else\n    {\n        bool _5832 = _5807.type != 0;\n        bool _5838;\n        if (_5832)\n        {\n            _5838 = _7999 > 0.0f;\n        }\n        else\n        {\n            _5838 = _5832;\n        }\n        if (_5838)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5807.direction;\n            float _5857 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _8000 = _5857;\n            _7998 *= _5857;\n        }\n    }\n    bool _5867 = _510_fa_ct_a.x > 0.5f;\n    bool _5873;\n    if (_5867)\n    {\n        _5873 = _7999 > 0.0f;\n    }\n    else\n    {\n        _5873 = _5867;\n    }\n    if (_5873)\n    {\n        float _5880;\n        if (_5810)\n        {\n            _5880 = 1000000000.0f;\n        }\n        else\n        {\n            _5880 = _5807._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5807.direction;\n        float param_18 = _5880;\n        float _5898 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _8000 *= _5898;\n        _7998 *= _5898;\n    }\n    float _5911 = _7999;\n    float _5912 = _5911 * _5781;\n    _7999 = _5912;\n    float3 _5916 = _7998;\n    float3 _5917 = _5916 * _5781;\n    _7998 = _5917;\n    LightSample _8015 = { _5807.direction, _5917, _5912, _8000, _5807._distance, _5807.type };\n    return _8015;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2162_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3121 = int(_2162_fa_shadow_cfg.x + 0.5f);\n    float _3131 = dot(world - _2162_fa_shadow_eye.xyz, _2162_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3136 = _3121 > 0;\n    bool _3145;\n    if (_3136)\n    {\n        int param = _3121 - 1;\n        _3145 = _3131 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3145 = _3136;\n    }\n    if (_3145)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3151 = _3121 > 1;\n        bool _3158;\n        if (_3151)\n        {\n            _3158 = _3131 > _2162_fa_shadow_split.x;\n        }\n        else\n        {\n            _3158 = _3151;\n        }\n        if (_3158)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3164 = _3121 > 2;\n        bool _3171;\n        if (_3164)\n        {\n            _3171 = _3131 > _2162_fa_shadow_split.y;\n        }\n        else\n        {\n            _3171 = _3164;\n        }\n        if (_3171)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3177 = _3121 > 3;\n        bool _3184;\n        if (_3177)\n        {\n            _3184 = _3131 > _2162_fa_shadow_split.z;\n        }\n        else\n        {\n            _3184 = _3177;\n        }\n        if (_3184)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _5999 = int2(frag) & int2(3, 3);\n    int _6002 = _5999.x;\n    int _6005 = _5999.y;\n    int _6006 = _6005 & 1;\n    int _6019 = _6005 >> 1;\n    return (float((4 * ((2 * ((_6002 & 1) ^ _6006)) + _6006)) + ((2 * ((_6002 >> 1) ^ _6019)) + _6019)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6042 = _510_fa_retro.z > 0.5f;\n    if (_6042)\n    {\n        float3 param = c;\n        float3 _6047 = fa_linear_to_srgb(param);\n        c = _6047;\n    }\n    float _6052 = exp2(_510_fa_retro.x) - 1.0f;\n    float _6057;\n    if (_510_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _6057 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6057 = 0.5f;\n    }\n    c = floor((c * _6052) + _6057.xxx) / _6052.xxx;\n    if (_6042)\n    {\n        float3 param_2 = c;\n        float3 _6083 = fa_srgb_to_linear(param_2);\n        c = _6083;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _7612 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7612 = -_7612;\n    }\n    float2 param = fa_uv;\n    float2 _7200 = fa_retro_uv(param);\n    float3 _7210 = normalize(_510_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _7625 = { fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing };\n    SurfaceInput param_2 = _7625;\n    Surface _7218 = fa_standard_surface(param_2);\n    float3 _7651 = _7218.albedo;\n    float _7652 = _7218.alpha;\n    float3 _7653 = _7218.normal;\n    float _7654 = _7218.metallic;\n    float _7655 = _7218.roughness;\n    float _7656 = _7218.occlusion;\n    float3 _7657 = _7218.emission;\n    float _7658 = _7218.clearcoat;\n    float _7659 = _7218.clearcoat_roughness;\n    float3 _7660 = _7218.sheen_color;\n    float _7661 = _7218.sheen_roughness;\n    float _7662 = _7218.anisotropy;\n    float _7663 = _7218.anisotropy_rotation;\n    float _7664 = _7218.specular;\n    float _7665 = _7218.ior;\n    float3 _7666 = _7218.specular_color;\n    float _7667 = _7218.transmission;\n    float _7668 = _7218.thickness;\n    float3 _7669 = _7218.attenuation_color;\n    float _7670 = _7218.attenuation_distance;\n    float _7671 = _7218.hair;\n    float _7672 = _7218.hair_shift;\n    float _7673 = _7218.hair_secondary_shift;\n    float3 _7674 = _7218.hair_secondary_color;\n    float _7675 = _7218.hair_wrap;\n    float2 _7676 = _7218.hair_flow;\n    SurfaceInput _7633 = { fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing };\n    SurfaceInput param_3 = _7633;\n    Surface param_4 = _7218;\n    surface(param_3, param_4);\n    _7651 = param_4.albedo;\n    _7652 = param_4.alpha;\n    _7653 = param_4.normal;\n    _7654 = param_4.metallic;\n    _7655 = param_4.roughness;\n    _7656 = param_4.occlusion;\n    _7657 = param_4.emission;\n    _7658 = param_4.clearcoat;\n    _7659 = param_4.clearcoat_roughness;\n    _7660 = param_4.sheen_color;\n    _7661 = param_4.sheen_roughness;\n    _7662 = param_4.anisotropy;\n    _7663 = param_4.anisotropy_rotation;\n    _7664 = param_4.specular;\n    _7665 = param_4.ior;\n    _7666 = param_4.specular_color;\n    _7667 = param_4.transmission;\n    _7668 = param_4.thickness;\n    _7669 = param_4.attenuation_color;\n    _7670 = param_4.attenuation_distance;\n    _7671 = param_4.hair;\n    _7672 = param_4.hair_shift;\n    _7673 = param_4.hair_secondary_shift;\n    _7674 = param_4.hair_secondary_color;\n    _7675 = param_4.hair_wrap;\n    _7676 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _7612;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7651 = param_7;\n    _7653 = param_8;\n    float3 result;\n    if (_510_fa_emissive.w > 0.5f)\n    {\n        result = _7651;\n    }\n    else\n    {\n        float3 _7257 = _7653;\n        float3 _7258 = normalize(_7257);\n        _7653 = _7258;\n        float3 param_9 = _7258;\n        SurfaceInput _7641 = { fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing };\n        SurfaceInput param_10 = _7641;\n        Surface _7782 = { _7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676 };\n        Surface param_11 = _7782;\n        float3 param_12 = fa_indirect_diffuse(param_9);\n        float3 lit = ambient(param_10, param_11, param_12);\n        int _7277 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _7277; ln++)\n        {\n            int param_13 = ln;\n            int _7290 = fa_cl_light(param_13);\n            int param_14 = _7290;\n            if (fa_baked_keep(param_14) <= 0.0f)\n            {\n                continue;\n            }\n            int param_15 = _7290;\n            float3 param_16 = fa_world_pos;\n            float3 param_17 = _7612;\n            LightSample _7306 = fa_light_shadowed(param_15, param_16, param_17);\n            SurfaceInput _7649 = { fa_world_pos, _7612, fa_world_tangent, _7200, fa_vertex_color, _7210, gl_FrontFacing };\n            SurfaceInput param_18 = _7649;\n            Surface _7809 = { _7651, _7652, _7653, _7654, _7655, _7656, _7657, _7658, _7659, _7660, _7661, _7662, _7663, _7664, _7665, _7666, _7667, _7668, _7669, _7670, _7671, _7672, _7673, _7674, _7675, _7676 };\n            Surface param_19 = _7809;\n            LightSample param_20 = _7306;\n            lit += light(param_18, param_19, param_20);\n        }\n        result = lit;\n    }\n    float3 _7321 = result;\n    float3 _7322 = _7321 + _7657;\n    result = _7322;\n    float3 param_21 = _7322;\n    float3 param_22 = fa_world_pos;\n    result = fa_shadow_debug(param_21, param_22);\n    bool _7331 = _510_fa_fog.w > 0.0f;\n    bool _7338;\n    if (!_7331)\n    {\n        _7338 = _510_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _7338 = _7331;\n    }\n    if (_7338)\n    {\n        float3 _7347 = fa_world_pos - _510_fa_camera_pos.xyz;\n        float _7353 = dot(_7347, _510_fa_fog_c.xyz);\n        bool _7357 = _510_fa_fog_c.w > 0.5f;\n        float _7358;\n        if (_7357)\n        {\n            _7358 = _7353;\n        }\n        else\n        {\n            _7358 = length(_7347);\n        }\n        float _7370 = _7358 - _510_fa_fog_b.x;\n        if (_7370 > 0.0f)\n        {\n            float _7379 = _510_fa_fog.w * _7370;\n            float tau = _7379 * _7379;\n            if (_510_fa_fog_b.y > 0.0f)\n            {\n                float _7395;\n                if (_7357)\n                {\n                    _7395 = fa_world_pos.y - (_510_fa_fog_c.y * _7353);\n                }\n                else\n                {\n                    _7395 = _510_fa_camera_pos.y;\n                }\n                float _7416 = lerp(_7395, fa_world_pos.y, clamp(_510_fa_fog_b.x / _7358, 0.0f, 1.0f));\n                float _7420 = fa_world_pos.y - _7416;\n                float _7425 = _7416 - _510_fa_fog_b.z;\n                float _7430 = fa_world_pos.y - _510_fa_fog_b.z;\n                bool _7433 = _7425 <= 0.0f;\n                bool _7434 = !_7433;\n                bool _7440;\n                if (_7434)\n                {\n                    _7440 = _510_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7440 = _7433;\n                }\n                float _7441;\n                if (_7440)\n                {\n                    _7441 = _510_fa_fog_b.y;\n                }\n                else\n                {\n                    _7441 = _510_fa_fog_b.y * exp(-min(_510_fa_fog_b.w * _7425, 80.0f));\n                }\n                bool _7468;\n                if (_7434)\n                {\n                    _7468 = _510_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7468 = _7433;\n                }\n                float _7469;\n                if (_7468)\n                {\n                    _7469 = _510_fa_fog_b.y * _7425;\n                }\n                else\n                {\n                    _7469 = (_510_fa_fog_b.y * (1.0f - exp(-min(_510_fa_fog_b.w * _7425, 80.0f)))) / _510_fa_fog_b.w;\n                }\n                bool _7494 = _7430 <= 0.0f;\n                bool _7501;\n                if (!_7494)\n                {\n                    _7501 = _510_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _7501 = _7494;\n                }\n                float _7502;\n                if (_7501)\n                {\n                    _7502 = _510_fa_fog_b.y * _7430;\n                }\n                else\n                {\n                    _7502 = (_510_fa_fog_b.y * (1.0f - exp(-min(_510_fa_fog_b.w * _7430, 80.0f)))) / _510_fa_fog_b.w;\n                }\n                float _7529;\n                if (abs(_7420) < 0.001000000047497451305389404296875f)\n                {\n                    _7529 = _7441;\n                }\n                else\n                {\n                    _7529 = (_7502 - _7469) / _7420;\n                }\n                tau += (_7370 * max(_7529, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_510_fa_retro.w > 0.5f)\n            {\n                f = clamp((_7358 - _510_fa_retro_b.x) / max(_510_fa_retro_b.y - _510_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _510_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_510_fa_retro.x > 0.0f)\n    {\n        float3 param_23 = result;\n        float3 _7599 = fa_retro_depth(param_23);\n        result = _7599;\n    }\n    fa_frag_color = float4(result, _7652);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2162",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _331 = int(_328_fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexIndex >= _350)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexIndex) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _666 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _666;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0f;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / _115.xx) * _111) + 0.5f.xx) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _139;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _673 = _518.world_pos;\n    fa_world_pos = _673;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = mul(float4(_673, 1.0f), _82_fa_view_proj);\n    float4 _547 = fa_retro_snap(param_6);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2162",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _577 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _577;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _584 = _432.world_pos;\n    fa_world_pos = _584;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = mul(float4(_584, 1.0f), _69_fa_view_proj);\n    float4 _461 = fa_retro_snap(param_6);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_542, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2162",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _456 = int(_328_fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexIndex >= _475)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexIndex) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_328_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _803 = { mul(float4(position, 1.0f), model).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _803;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _810 = _643.world_pos;\n    fa_world_pos = _810;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(float4(_810, 1.0f), _88_fa_view_proj);\n    float4 _672 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_773, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2162",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _597 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _597;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _604 = _362.world_pos;\n    float4 _373 = float4(_604, 1.0f);\n    fa_world_pos = _604;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = mul(_373, _75_fa_view_proj);\n    float4 _394 = fa_retro_snap(param_6);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_604 + mul(_454, fa_prev_model()).xyz) - mul(_454, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _985 = base_t;\n    _985.x = _253.x;\n    _985.y = _253.y;\n    _985.z = _253.z;\n    base_t = _985;\n    float4 _269 = (_985 * _194_fa_base_color) * i.vertex_color;\n    float3 _928 = i.world_normal;\n    float2 _951 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _951 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _993 = _332;\n            _993.x = _334.x;\n            _993.y = _334.y;\n            m = _993;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _993;\n            _928 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _996 = mrt;\n    _996.x = _365.x;\n    _996.y = _365.y;\n    _996.z = _365.z;\n    mrt = _996;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _933 = _194_fa_layers_a.x;\n    float _934 = _194_fa_layers_a.y;\n    float _937 = _194_fa_layers_a.z;\n    float _936 = _194_fa_layers_b.w;\n    float _939 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _933 *= _409.y;\n            _934 *= _409.z;\n            _936 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _937 *= mrt.x;\n            _939 *= mrt.w;\n        }\n    }\n    Surface _978 = { _269.xyz, _269.w, _928, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _933, _934, _194_fa_layers_b.xyz, _936, _937, _194_fa_layers_a.w, _939, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _951 };\n    return _978;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _799 = -_799;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _812 = { fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _812;\n    SurfaceInput _820 = { fa_world_pos, _799, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _820;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _738_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _738_fa_vel_prev_vp : packoffset(c4);\n    float4 _738_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _105_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1008 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1008;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _112 = _105_fa_retro.x > 0.0f;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0f;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / _137.xx) * _133) + 0.5f.xx) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _161;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexIndex >= _548)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexIndex) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _632 = int(_354_fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _632;\n    int param_1 = int(_354_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1015 = _757.world_pos;\n    float4 _768 = float4(_1015, 1.0f);\n    fa_world_pos = _1015;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = mul(_768, _105_fa_view_proj);\n    float4 _789 = fa_retro_snap(param_6);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_768, _105_fa_light_vp).z;\n    fa_pre_r0 = float3(_105_fa_light_vp[0].x, _105_fa_light_vp[1].x, _105_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105_fa_light_vp[0].y, _105_fa_light_vp[1].y, _105_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105_fa_light_vp[0].z, _105_fa_light_vp[1].z, _105_fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_768, _738_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1015 + mul(_848, fa_prev_model()).xyz) - mul(_848, model).xyz, 1.0f), _738_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _624_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _624_fa_vel_prev_vp : packoffset(c4);\n    float4 _624_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _903 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _903;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_805, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _910 = _643.world_pos;\n    float4 _654 = float4(_910, 1.0f);\n    fa_world_pos = _910;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(_654, _95_fa_view_proj);\n    float4 _675 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_654, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_654, _624_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_910 + mul(_735, fa_prev_model()).xyz) - mul(_735, model).xyz, 1.0f), _624_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_865, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _362_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _985_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _985_fa_vel_prev_vp : packoffset(c4);\n    float4 _985_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _609 = int(_362_fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexIndex >= _628)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexIndex) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1281 = { mul(float4(position, 1.0f), model).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1281;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _119_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / _151.xx) * _147) + 0.5f.xx) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _175;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexIndex >= _800)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexIndex) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _884 = int(_362_fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _884;\n    int param_1 = int(_362_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1165, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1288 = _1004.world_pos;\n    float4 _1015 = float4(_1288, 1.0f);\n    fa_world_pos = _1288;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = mul(_1015, _119_fa_view_proj);\n    float4 _1036 = fa_retro_snap(param_6);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1015, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1015, _985_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1288 + mul(_1095, fa_prev_model()).xyz) - mul(_1095, model).xyz, 1.0f), _985_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1247, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 192,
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
            "size": 928,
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
