{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _414 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _414;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _421 = _278.world_pos;\n    fa_world_pos = _421;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = mul(float4(_421, 1.0f), _57_fa_view_proj);\n    float4 _307 = fa_retro_snap(param_6);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4486[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _7835 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _498_fa_camera_pos : packoffset(c0);\n    float4 _498_fa_ambient : packoffset(c1);\n    float4 _498_fa_base_color : packoffset(c2);\n    float4 _498_fa_emissive : packoffset(c3);\n    float4 _498_fa_model_emissive : packoffset(c4);\n    float4 _498_fa_pbr : packoffset(c5);\n    float4 _498_fa_maps : packoffset(c6);\n    float4 _498_fa_fog : packoffset(c7);\n    float4 _498_fa_fog_b : packoffset(c8);\n    float4 _498_fa_fog_c : packoffset(c9);\n    float4 _498_fa_counts : packoffset(c10);\n    float4 _498_fa_env_sky : packoffset(c11);\n    float4 _498_fa_env_horizon : packoffset(c12);\n    float4 _498_fa_time : packoffset(c13);\n    float4 _498_fa_cl_vpx : packoffset(c14);\n    float4 _498_fa_cl_vpy : packoffset(c15);\n    float4 _498_fa_cl_vpw : packoffset(c16);\n    float4 _498_fa_cl_fwd : packoffset(c17);\n    float4 _498_fa_cl_grid : packoffset(c18);\n    float4 _498_fa_cl_info : packoffset(c19);\n    float4 _498_fa_layers_a : packoffset(c20);\n    float4 _498_fa_layers_b : packoffset(c21);\n    float4 _498_fa_layers_c : packoffset(c22);\n    float4 _498_fa_layers_d : packoffset(c23);\n    float4 _498_fa_ct_a : packoffset(c24);\n    float4 _498_fa_ct_b : packoffset(c25);\n    float4 _498_fa_ct_vpx : packoffset(c26);\n    float4 _498_fa_ct_vpy : packoffset(c27);\n    float4 _498_fa_ct_vpw : packoffset(c28);\n    float4 _498_fa_ct_fwd : packoffset(c29);\n    float4 _498_fa_tr_a : packoffset(c30);\n    float4 _498_fa_tr_b : packoffset(c31);\n    float4 _498_fa_probe_sh[9] : packoffset(c32);\n    float4 _498_fa_atlas : packoffset(c41);\n    float4 _498_fa_rpa_tile : packoffset(c42);\n    float4 _498_fa_rpa_pos : packoffset(c43);\n    float4 _498_fa_rpa_bx : packoffset(c44);\n    float4 _498_fa_rpa_by : packoffset(c45);\n    float4 _498_fa_rpa_bz : packoffset(c46);\n    float4 _498_fa_rpb_tile : packoffset(c47);\n    float4 _498_fa_rpb_pos : packoffset(c48);\n    float4 _498_fa_rpb_bx : packoffset(c49);\n    float4 _498_fa_rpb_by : packoffset(c50);\n    float4 _498_fa_rpb_bz : packoffset(c51);\n    float4 _498_fa_gi : packoffset(c52);\n    float4 _498_fa_gi_px : packoffset(c53);\n    float4 _498_fa_retro : packoffset(c54);\n    float4 _498_fa_retro_b : packoffset(c55);\n    float4 _498_fa_layers_e : packoffset(c56);\n    float4 _498_fa_layers_f : packoffset(c57);\n    float4 _498_fa_weather : packoffset(c58);\n    float4 _498_fa_weather2 : packoffset(c59);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2151_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2151_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2151_fa_shadow_info[4] : packoffset(c20);\n    float4 _2151_fa_shadow_split : packoffset(c24);\n    float4 _2151_fa_shadow_cfg : packoffset(c25);\n    float4 _2151_fa_shadow_bias : packoffset(c26);\n    float4 _2151_fa_shadow_eye : packoffset(c27);\n    float4 _2151_fa_shadow_fwd : packoffset(c28);\n    float4 _2151_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _5807_dark : packoffset(c0);\n    float _5807_fa_pad0 : packoffset(c0.y);\n    float _5807_fa_pad1 : packoffset(c0.z);\n    float _5807_fa_pad2 : packoffset(c0.w);\n    float _5807_skyAmount : packoffset(c1);\n    float _5807_fa_pad3 : packoffset(c1.y);\n    float _5807_fa_pad4 : packoffset(c1.z);\n    float _5807_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _5884;\n    if (_498_fa_retro_b.z > 0.5f)\n    {\n        _5884 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5884 = uv;\n    }\n    return _5884;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1427 = _498_fa_cl_info.x < 0.0f;\n    bool _1434;\n    if (!_1427)\n    {\n        _1434 = _498_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1434 = _1427;\n    }\n    bool _1442;\n    if (!_1434)\n    {\n        _1442 = _498_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1442 = _1434;\n    }\n    bool _1449;\n    if (!_1442)\n    {\n        _1449 = _498_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1449 = _1442;\n    }\n    bool _1456;\n    if (!_1449)\n    {\n        _1456 = _498_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1456 = _1449;\n    }\n    if (_1456)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1466 = float4(world_pos, 1.0f);\n    float _1472 = dot(_498_fa_cl_vpw, _1466);\n    if (!(_1472 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1494 = float2(dot(_498_fa_cl_vpx, _1466), dot(_498_fa_cl_vpy, _1466)) / _1472.xx;\n    int _1498 = int(_498_fa_cl_grid.x);\n    int _1502 = int(_498_fa_cl_grid.y);\n    int param = (int(_498_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_498_fa_cl_fwd.xyz, world_pos) + _498_fa_cl_fwd.w, _498_fa_cl_grid.w) / _498_fa_cl_grid.w) * _498_fa_cl_grid.z)), 0, int(_498_fa_cl_info.y) - 1) * _1502) + clamp(int(floor(((_1494.y * 0.5f) + 0.5f) * _498_fa_cl_grid.y)), 0, _1502 - 1)) * _1498)) + clamp(int(floor(((_1494.x * 0.5f) + 0.5f) * _498_fa_cl_grid.x)), 0, _1498 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1578 = fa_cluster_texel(param);\n    return int2(int(_1578.x), int(_1578.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5463 = dot(_498_fa_ct_fwd.xyz, world_pos) + _498_fa_ct_fwd.w;\n    float _5466 = fwidth(_5463);\n    bool _5469 = _498_fa_ct_b.y > 0.5f;\n    bool _5476;\n    if (!_5469)\n    {\n        _5476 = _498_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5476 = _5469;\n    }\n    if (_5476)\n    {\n        fa_rt_slope = min(1.5f * _5466, 0.100000001490116119384765625f * _5463);\n    }\n    fa_cl_ndir = int(_498_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5492 = fa_cluster_lookup(param);\n    fa_cl_slot = _5492.x;\n    fa_cl_local = _5492.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _5868 = fa_linear_to_srgb(param);\n        c = _5868;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _5876 = fa_srgb_to_linear(param_1);\n            c = _5876;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _379;\n    if (i.front_facing)\n    {\n        _379 = i.world_normal;\n    }\n    else\n    {\n        _379 = -i.world_normal;\n    }\n    float3 _403 = normalize(i.world_tangent.xyz - (_379 * dot(_379, i.world_tangent.xyz)));\n    float3 _431 = normalize(((_403 * m.x) + ((cross(_379, _403) * i.world_tangent.w) * m.y)) + (_379 * m.z));\n    float3 _434;\n    if (i.front_facing)\n    {\n        _434 = _431;\n    }\n    else\n    {\n        _434 = -_431;\n    }\n    return _434;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _498_fa_env_horizon.w);\n    float param = _498_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6016 = fa_tex_fix(param_2, param_3);\n    float4 _7787 = base_t;\n    _7787.x = _6016.x;\n    _7787.y = _6016.y;\n    _7787.z = _6016.z;\n    base_t = _7787;\n    float4 _6030 = (_7787 * _498_fa_base_color) * i.vertex_color;\n    float3 _7549 = i.world_normal;\n    float2 _7572 = 0.0f.xx;\n    if (_498_fa_maps.z > 0.5f)\n    {\n        float param_4 = _498_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _498_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6066 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6066 * 2.0f) - 1.0f.xxx;\n        bool _6073 = _498_fa_layers_f.w > 0.5f;\n        bool _6080;\n        if (_6073)\n        {\n            _6080 = _498_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6080 = _6073;\n        }\n        if (_6080)\n        {\n            _7572 = m.xy;\n        }\n        else\n        {\n            float3 _6089 = m;\n            float2 _6091 = _6089.xy * _498_fa_maps.x;\n            float3 _7795 = _6089;\n            _7795.x = _6091.x;\n            _7795.y = _6091.y;\n            m = _7795;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7795;\n            _7549 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _498_fa_env_horizon.w);\n    float param_10 = _498_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6121 = fa_tex_fix(param_12, param_13);\n    float4 _7798 = mrt;\n    _7798.x = _6121.x;\n    _7798.y = _6121.y;\n    _7798.z = _6121.z;\n    mrt = _7798;\n    float4 _6151 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _498_fa_env_horizon.w);\n    float param_14 = _498_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6151.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6162 = fa_tex_fix(param_16, param_17);\n    float param_18 = _498_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _498_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6194 = fa_tex_fix(param_20, param_21);\n    float _7554 = _498_fa_layers_a.x;\n    float _7555 = _498_fa_layers_a.y;\n    float _7558 = _498_fa_layers_a.z;\n    float _7557 = _498_fa_layers_b.w;\n    float _7560 = _498_fa_layers_c.x;\n    if (_498_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_498_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _7554 *= _6162.y;\n            _7555 *= _6162.z;\n            _7557 *= _6151.w;\n        }\n        if (_498_fa_layers_c.z > 1.5f)\n        {\n            _7558 *= mrt.x;\n            _7560 *= mrt.w;\n        }\n    }\n    Surface _7599 = { _6030.xyz, _6030.w, _7549, clamp(_498_fa_pbr.x * _6121.z, 0.0f, 1.0f), clamp(_498_fa_pbr.y * _6121.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_498_fa_maps.y * (_6162.x - 1.0f)), _498_fa_emissive.xyz + (_498_fa_model_emissive.xyz * _6194), _7554, _7555, _498_fa_layers_b.xyz, _7557, _7558, _498_fa_layers_a.w, _7560, _498_fa_layers_c.y, _498_fa_layers_d.xyz, _498_fa_tr_a.x, _498_fa_tr_a.y, _498_fa_tr_b.xyz, _498_fa_tr_a.z, _498_fa_layers_e.x, _498_fa_layers_e.y, _498_fa_layers_e.z, _498_fa_layers_f.xyz, _498_fa_layers_e.w, _7572 };\n    return _7599;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1658 = rect.zw - rect.xy;\n    float2 _1662 = _1658 * atlas;\n    float2 _1666 = ddx * _1662;\n    float2 _1670 = ddy * _1662;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1658), clamp(0.5f * log2(max(max(dot(_1666, _1666), dot(_1670, _1670)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1703 = _498_fa_counts.y < 0.5f;\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = _498_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    if (_1710)\n    {\n        return;\n    }\n    float3 _1716 = ddx(world_pos);\n    float3 _1719 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1723 = fa_cluster_texel(param);\n    int _1727 = int(_1723.w);\n    if (_1727 < 1)\n    {\n        return;\n    }\n    int _1737 = int(_498_fa_counts.y + 0.5f);\n    int param_1 = _1737;\n    float4 _1741 = fa_light_texel(param_1);\n    float2 _1744 = _1741.yz;\n    int _1748 = int(_1741.w);\n    int param_2 = _1737 + 1;\n    float4 _1753 = fa_light_texel(param_2);\n    float _1754 = _1753.x;\n    int _1760 = int(_498_fa_counts.w + 0.5f) - 1;\n    int _1764 = int(_1723.z);\n    float3 _2029;\n    for (int k = 0; k < _1727; k++)\n    {\n        int _1777 = _1764 + k;\n        int param_3 = _1748 + (_1777 >> 2);\n        int _1794 = (_1737 + 2) + (int(fa_light_texel(param_3)[_1777 & 3]) * 7);\n        int param_4 = _1794 + 6;\n        float4 _1799 = fa_light_texel(param_4);\n        if (((int(_1799.w + 0.5f) >> _1760) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1794;\n        float4 _1814 = fa_light_texel(param_5);\n        int param_6 = _1794 + 1;\n        float4 _1819 = fa_light_texel(param_6);\n        int param_7 = _1794 + 2;\n        float4 _1824 = fa_light_texel(param_7);\n        float3 _1827 = _1814.xyz;\n        float _1832 = dot(_1827, world_pos) + _1814.w;\n        float3 _1834 = _1819.xyz;\n        float _1839 = dot(_1834, world_pos) + _1819.w;\n        float3 _1841 = _1824.xyz;\n        float _1846 = dot(_1841, world_pos) + _1824.w;\n        bool _1851 = abs(_1832) > 0.5f;\n        bool _1859;\n        if (!_1851)\n        {\n            _1859 = abs(_1839) > 0.5f;\n        }\n        else\n        {\n            _1859 = _1851;\n        }\n        bool _1867;\n        if (!_1859)\n        {\n            _1867 = abs(_1846) > 0.5f;\n        }\n        else\n        {\n            _1867 = _1859;\n        }\n        if (_1867)\n        {\n            continue;\n        }\n        float _1882 = clamp(dot(geo_normal, normalize(_1841)) * _1799.z, 0.0f, 1.0f);\n        if (_1882 <= 0.0f)\n        {\n            continue;\n        }\n        float _1902 = (clamp((0.5f - abs(_1846)) * 10.0f, 0.0f, 1.0f) * _1882) * _1799.x;\n        float2 _1910 = float2(_1832 + 0.5f, 0.5f - _1839);\n        float2 _1920 = float2(dot(_1827, _1716), dot(_1834, _1716));\n        float2 _1930 = float2(dot(_1827, _1719), dot(_1834, _1719));\n        int param_8 = _1794 + 5;\n        float4 _1935 = fa_light_texel(param_8);\n        int param_9 = _1794 + 3;\n        float4 _1940 = fa_light_texel(param_9);\n        int param_10 = _1794 + 4;\n        float4 _1945 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1935.xyz;\n        bool _1955 = _1940.z > _1940.x;\n        if (_1955)\n        {\n            float4 param_11 = _1940;\n            float2 param_12 = _1910;\n            float2 param_13 = _1744;\n            float2 param_14 = _1920;\n            float2 param_15 = _1930;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1754 > 0.5f) && (_1754 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1981 = fa_dc_to_linear(param_16);\n                float4 _7649 = tx;\n                _7649.x = _1981.x;\n                _7649.y = _1981.y;\n                _7649.z = _1981.z;\n                tx = _7649;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1902 * tex_a) * _1935.w, 0.0f, 1.0f).xxx);\n        if (_1945.z > _1945.x)\n        {\n            float4 param_17 = _1945;\n            float2 param_18 = _1910;\n            float2 param_19 = _1744;\n            float2 param_20 = _1920;\n            float2 param_21 = _1930;\n            float4 _2025 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1754 > 1.5f)\n            {\n                float3 param_22 = _2025.xyz;\n                float3 _2035 = fa_dc_to_srgb(param_22);\n                _2029 = _2035;\n            }\n            else\n            {\n                _2029 = _2025.xyz;\n            }\n            float3 _2044 = (_2029 * 2.0f) - 1.0f.xxx;\n            float2 _2049 = _2044.xy * _1799.y;\n            float3 _2071 = (normalize(_1827) * _2049.x) + (normalize(_1834) * _2049.y);\n            float3 _2074 = normalize(normal);\n            normal = normalize(lerp(_2074, normalize((_2074 * max(_2044.z, 0.0500000007450580596923828125f)) + (_2071 - (_2074 * dot(_2074, _2071)))), clamp(_1902 * (_1955 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6312 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6322 = _6312 + dot(_6312, _6312.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6322.x + _6322.y) * _6322.z);\n}\n\nfloat fa_vnoise(float2 p)\n{\n    float2 _6336 = floor(p);\n    float2 _6339 = frac(p);\n    float2 _6347 = (_6339 * _6339) * (3.0f.xx - (_6339 * 2.0f));\n    float2 param = _6336;\n    float2 param_1 = _6336 + float2(1.0f, 0.0f);\n    float _6357 = _6347.x;\n    float2 param_2 = _6336 + float2(0.0f, 1.0f);\n    float2 param_3 = _6336 + 1.0f.xx;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6357), lerp(fa_hash21(param_2), fa_hash21(param_3), _6357), _6347.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain)\n{\n    float2 _6378 = xz * 3.0f;\n    float2 _6381 = floor(_6378);\n    float2 param = _6381 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6399 = frac(_6378) - 0.5f.xx;\n    float2 param_1 = _6381 + 3.0f.xx;\n    float2 param_2 = _6381 + 29.0f.xx;\n    float2 _6417 = _6399 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6381 + 17.0f.xx;\n    float _6429 = frac((_498_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6432 = length(_6417);\n    float _6437 = _6432 - (_6429 * 0.3499999940395355224609375f);\n    return (_6417 / max(_6432, 9.9999997473787516355514526367188e-05f).xx) * (sin(_6437 * 70.0f) * (((1.0f - _6429) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6437)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6399.x), abs(_6399.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _6476 = clamp(_498_fa_weather.x, 0.0f, 1.0f);\n    float _6480 = clamp(_498_fa_weather.y, 0.0f, 1.0f);\n    float _6484 = clamp(_498_fa_weather.w, 0.0f, 1.0f);\n    if (((_6476 <= 0.0f) && (_6480 <= 0.0f)) && (_6484 <= 0.0f))\n    {\n        return;\n    }\n    float3 _6499 = s.normal;\n    float _6503 = _6480 * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_6499).y);\n    float _6506 = s.metallic;\n    float _6508 = 1.0f - clamp(_6506, 0.0f, 1.0f);\n    float _6512 = 1.0f - _6503;\n    float _6513 = _6476 * _6512;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _6513) * _6508));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _6513);\n    float _6536 = (0.300000011920928955078125f * _6513) * _6508;\n    if (_6536 > s.clearcoat)\n    {\n        s.clearcoat = _6536;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _6549;\n    if (_6484 > 0.0f)\n    {\n        _6549 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _6549 = 0.0f;\n    }\n    if (_6549 > 0.0f)\n    {\n        float2 param = fa_world_pos.xz * 0.4000000059604644775390625f;\n        float2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float _6595 = (smoothstep(0.0f, 0.07999999821186065673828125f, (_6484 * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param) * 0.64999997615814208984375f) + (fa_vnoise(param_1) * 0.3499999940395355224609375f))) * _6549) * _6512;\n        if (_6595 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _6595.xxx);\n            float _6610 = clamp(_498_fa_weather2.x, 0.0f, 1.0f);\n            if (_6610 > 0.0f)\n            {\n                float2 param_2 = fa_world_pos.xz;\n                float param_3 = _6610;\n                float2 _6620 = fa_ripples(param_2, param_3);\n                n += (float3(_6620.x, 0.0f, _6620.y) * _6595);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _6595));\n            s.metallic *= (1.0f - _6595);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _6595);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _6595);\n            s.clearcoat = max(s.clearcoat, _6595);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_498_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_6503 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _6512;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _6503);\n    s.clearcoat *= _6512;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _7835;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_498_fa_cl_info.x) + int(_498_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_498_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5433;\n    if (fa_lm.z > 0.5f)\n    {\n        _5433 = 0.0f;\n    }\n    else\n    {\n        _5433 = 1.0f - clamp(_498_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5444 = _5433 < 1.0f;\n    bool _5450;\n    if (_5444)\n    {\n        int param = li;\n        _5450 = fa_light_baked(param);\n    }\n    else\n    {\n        _5450 = _5444;\n    }\n    return _5450 ? _5433 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _676 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _689 = (c - (ru * hx)) - p;\n        float3 _695 = ru * (2.0f * hx);\n        float _701 = max(dot(_695, _695), 9.9999999392252902907785028219223e-09f);\n        float _705 = dot(_689, _695);\n        float t = clamp((-_705) / _701, 0.0f, 1.0f);\n        if (_676)\n        {\n            float _720 = dot(r, _695);\n            float _726 = _701 - (_720 * _720);\n            if (abs(_726) > (9.9999997473787516355514526367188e-06f * _701))\n            {\n                t = clamp(((dot(r, _689) * _720) - _705) / _726, 0.0f, 1.0f);\n            }\n        }\n        return (p + _689) + (_695 * t);\n    }\n    float3 q = p;\n    float _758 = dot(r, axis);\n    bool _766;\n    if (_676)\n    {\n        _766 = abs(_758) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _766 = _676;\n    }\n    if (_766)\n    {\n        float _776 = dot(c - p, axis) / _758;\n        if (_776 > 0.0f)\n        {\n            q = p + (r * _776);\n        }\n    }\n    float3 _789 = q - c;\n    float2 xy = float2(dot(_789, ru), dot(_789, uu));\n    if (shape > 0.5f)\n    {\n        float _804 = length(xy);\n        if (_804 > hx)\n        {\n            xy *= (hx / _804);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _557_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _557_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _596 = dot(d, right);\n    float _600 = dot(d, up);\n    float _611;\n    if (((_596 * _596) + (_600 * _600)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _611 = atan2(_600, _596) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _611 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_611 - floor(_611)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _446 = abs(d);\n    float _448 = _446.x;\n    float _450 = _446.y;\n    bool _451 = _448 >= _450;\n    bool _459;\n    if (_451)\n    {\n        _459 = _448 >= _446.z;\n    }\n    else\n    {\n        _459 = _451;\n    }\n    int _460;\n    if (_459)\n    {\n        _460 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _474;\n        if (_450 >= _446.z)\n        {\n            _474 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _474 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _460 = _474;\n    }\n    return _460;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _842 = fa_light_base(param);\n    bool _846 = _498_fa_ambient.w > 4.5f;\n    int param_1 = _842;\n    float4 _850 = fa_light_texel(param_1);\n    int param_2 = _842 + 1;\n    float4 _855 = fa_light_texel(param_2);\n    float _858 = _855.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _870 = _846 && (_858 > 2.5f);\n    fa_light_is_area = _870;\n    bool _872 = _858 < 0.5f;\n    float3 l;\n    if (_872)\n    {\n        l = normalize(_850.xyz);\n        if (_846)\n        {\n            int param_3 = _842 + 6;\n            float4 _886 = fa_light_texel(param_3);\n            if (_886.z > 0.5f)\n            {\n                int param_4 = _842 + 4;\n                float4 _896 = fa_light_texel(param_4);\n                int param_5 = _842 + 5;\n                float4 _901 = fa_light_texel(param_5);\n                float2 param_6 = _886.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _896.xyz) * _896.w, (-dot(world_pos, _901.xyz)) * _901.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _931 = _850.xyz;\n        float3 _933 = _931 - world_pos;\n        float3 to_light = _933;\n        float _936 = length(_933);\n        float reach = _936;\n        bool front = true;\n        if (_870)\n        {\n            int param_8 = _842 + 7;\n            reach = max(_936 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _842 + 4;\n            float4 _960 = fa_light_texel(param_9);\n            int param_10 = _842 + 5;\n            float4 _965 = fa_light_texel(param_10);\n            int param_11 = _842 + 6;\n            float4 _970 = fa_light_texel(param_11);\n            float _971 = _970.w;\n            int param_12 = _842 + 2;\n            float3 _978 = normalize(fa_light_texel(param_12).xyz);\n            bool _980 = _971 > 1.5f;\n            bool _988;\n            if (!_980)\n            {\n                _988 = dot(_978, to_light) < 0.0f;\n            }\n            else\n            {\n                _988 = _980;\n            }\n            front = _988;\n            float3 r = 0.0f.xxx;\n            float3 _997 = _498_fa_camera_pos.xyz - world_pos;\n            bool _1001 = dot(n, n) > 0.5f;\n            bool _1009;\n            if (_1001)\n            {\n                _1009 = dot(_997, _997) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1009 = _1001;\n            }\n            if (_1009)\n            {\n                r = reflect(-normalize(_997), normalize(n));\n            }\n            float3 param_13 = _931;\n            float3 param_14 = _978;\n            float3 param_15 = _960.xyz;\n            float3 param_16 = _965.xyz;\n            float param_17 = _960.w;\n            float param_18 = _965.w;\n            float param_19 = _971;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1045 = length(to_light);\n        dist = _1045;\n        l = to_light / max(_1045, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1059 = reach / max(_850.w, 0.001000000047497451305389404296875f);\n        float _1065 = clamp(1.0f - (_1059 * _1059), 0.0f, 1.0f);\n        float _1067;\n        if (front)\n        {\n            _1067 = _1065 * _1065;\n        }\n        else\n        {\n            _1067 = 0.0f;\n        }\n        atten = _1067;\n        bool _1078 = _858 < 2.5f;\n        if ((_858 > 1.5f) && _1078)\n        {\n            int param_22 = _842 + 2;\n            float4 _1086 = fa_light_texel(param_22);\n            float _1096 = _1086.w;\n            int param_23 = _842 + 3;\n            float4 _1101 = fa_light_texel(param_23);\n            float _1102 = _1101.x;\n            float cos_inner = _1102;\n            if (_1102 > 1.5f)\n            {\n                cos_inner = lerp(_1096, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1096, cos_inner, dot(-l, normalize(_1086.xyz)));\n        }\n        if (_846 && (_858 < 1.5f))\n        {\n            int param_24 = _842 + 6;\n            float4 _1126 = fa_light_texel(param_24);\n            if (_1126.z > 0.5f)\n            {\n                float3 _1134 = -to_light;\n                int param_25 = _842 + 4;\n                int param_26 = _842 + 5;\n                float3 _1148 = fa_light_texel(param_25).xyz;\n                float3 _1152 = fa_light_texel(param_26).xyz;\n                float3 _1161 = float3(dot(_1134, _1148), dot(_1134, _1152), dot(_1134, cross(_1148, _1152)));\n                float3 param_27 = _1161;\n                int _1165 = fa_cube_face(param_27);\n                int param_28 = _1165;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1192 = float2(dot(_1161, cross(param_29, param_30)), dot(_1161, param_30)) / max(dot(_1161, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1196 = _1165 / 3;\n                float2 param_31 = _1126.xy + (float2(float(_1165 - (_1196 * 3)), float(_1196)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1192.x), 0.5f - (0.5f * _1192.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _842 + 7;\n            float4 _1226 = fa_light_texel(param_33);\n            if (_1226.z > 0.5f)\n            {\n                int param_34 = _842 + 2;\n                int param_35 = _842 + 4;\n                int param_36 = _842 + 5;\n                float2 param_37 = _1226.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_846 && _1078)\n            {\n                int param_42 = _842 + 6;\n                float4 _1273 = fa_light_texel(param_42);\n                int param_43 = _842 + 7;\n                float4 _1278 = fa_light_texel(param_43);\n                bool _1281 = _1273.z > 0.5f;\n                bool _1288;\n                if (!_1281)\n                {\n                    _1288 = _1278.z > 0.5f;\n                }\n                else\n                {\n                    _1288 = _1281;\n                }\n                if (_1288)\n                {\n                    int param_44 = _842 + 2;\n                    float4 _1295 = fa_light_texel(param_44);\n                    float3 _1299 = normalize(_1295.xyz);\n                    int param_45 = _842 + 4;\n                    float4 _1304 = fa_light_texel(param_45);\n                    int param_46 = _842 + 5;\n                    float4 _1309 = fa_light_texel(param_46);\n                    if (_1281)\n                    {\n                        float3 _1317 = -to_light;\n                        float _1324 = _1295.w;\n                        float _1340 = 0.5f / max(dot(_1317, _1299) * (sqrt(max(1.0f - (_1324 * _1324), 0.0f)) / max(_1324, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1273.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1317, _1304.xyz) * _1340), 0.5f - (dot(_1317, _1309.xyz) * _1340));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1278.z > 0.5f)\n                    {\n                        float2 param_49 = _1278.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1299;\n                        float3 param_52 = _1304.xyz;\n                        float3 param_53 = _1309.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7320 = _855.xyz * atten;\n    if (_846)\n    {\n        _7320 *= fa_light_tint;\n    }\n    int _1409;\n    if (_872)\n    {\n        _1409 = 0;\n    }\n    else\n    {\n        _1409 = ((_858 > 1.5f) && (_858 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _7331 = { l, _7320, atten, 1.0f, dist, _1409 };\n    return _7331;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _5691 = n < 0;\n    bool _5698;\n    if (!_5691)\n    {\n        _5698 = n >= fa_light_count();\n    }\n    else\n    {\n        _5698 = _5691;\n    }\n    if (_5698)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5706 = fa_cl_light(param);\n    int param_1 = _5706;\n    float _5710 = fa_baked_keep(param_1);\n    if (_5710 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5706;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _5726 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _7537 = { _5726.direction, _5726.color * _5710, _5726.attenuation * _5710, _5726.shadow, _5726._distance, _5726.type };\n    return _7537;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3383 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3386 = _3383.w > 0.5f;\n    bool _3396;\n    if (_3386)\n    {\n        _3396 = abs(d - _3383.x) <= tol;\n    }\n    else\n    {\n        _3396 = _3386;\n    }\n    if (_3396)\n    {\n        best = min(best, mod(floor(_3383.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2198 = fa_shadow_depth(param, param_1);\n    float _2202;\n    if (conv.x < 0.5f)\n    {\n        _2202 = _2198;\n    }\n    else\n    {\n        _2202 = (conv.y * conv.z) / (conv.z - (_2198 * (conv.z - conv.y)));\n    }\n    return _2202;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2248 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2254 = float2(cos(_2248), sin(_2248));\n    float2 dir = _2254;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2263;\n        if (k < 0.0f)\n        {\n            _2263 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2263 = k;\n        }\n        float _2282 = clamp((_2263 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2301 = sqrt((float(i) + 0.5f) * 0.0625f) * _2282;\n            float2 param_3 = uv + (dir * (_2151_fa_shadow_bias.zw * _2301));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2315 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2315 < (zr - (_2301 * plane)))\n            {\n                sum += _2315;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2343 = sum / cnt;\n        float _2353;\n        if (k < 0.0f)\n        {\n            _2353 = (-k) / max(_2343, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2353 = k;\n        }\n        radius = clamp(((max(zr - _2343, 0.0f) * unit) * _2353) / texel_m, 1.5f, 16.0f);\n        dir = _2254;\n    }\n    float lit = 0.0f;\n    int _2379 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2379; i_1++)\n    {\n        float _2398 = sqrt((float(i_1) + 0.5f) / float(_2379)) * radius;\n        float2 param_7 = uv + (dir * (_2151_fa_shadow_bias.zw * _2398));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2398 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2379);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2603 = _498_fa_pbr.z < 0.5f;\n    bool _2610;\n    if (!_2603)\n    {\n        _2610 = _2151_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2610 = _2603;\n    }\n    if (_2610)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2151_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2623 = fa_light_texel(param);\n    float _2624 = _2623.x;\n    if (_2624 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2633 = int(_2624 + 0.5f);\n    int param_1 = _2633;\n    float4 _2637 = fa_light_texel(param_1);\n    int param_2 = _2633 + 1;\n    float4 _2642 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2645 = _2637.y;\n    if (_2645 > 0.0f)\n    {\n        float _2662 = 1.0f - smoothstep(0.75f * _2645, _2645, length(world - _2151_fa_shadow_eye.xyz));\n        fade = _2662;\n        if (_2662 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2637.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2686 = (_2633 + 2) + (face * 6);\n    int param_4 = _2686;\n    int param_5 = _2686 + 1;\n    int param_6 = _2686 + 3;\n    float4 _2700 = fa_light_texel(param_6);\n    int param_7 = _2686 + 4;\n    float4 _2705 = fa_light_texel(param_7);\n    int param_8 = _2686 + 5;\n    float4 _2710 = fa_light_texel(param_8);\n    float _2722 = _2710.x * max(dot(_2700, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2727 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2750 = clamp(dot(n, _2700.xyz), -1.0f, 1.0f);\n    float _2769 = min(sqrt(1.0f - (_2750 * _2750)) / max(abs(dot(n, world - lpos)) / max(dot(_2700, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2772 = _2642.y;\n    float _2774;\n    if (_2772 > 0.0f)\n    {\n        _2774 = _2772;\n    }\n    else\n    {\n        _2774 = 1.5f * _2722;\n    }\n    float4 _2794 = float4(world + (n * (_2774 * sqrt(1.0f - (_2727 * _2727)))), 1.0f);\n    float _2798 = dot(_2700, _2794);\n    float _2801 = _2710.y;\n    if (_2798 < _2801)\n    {\n        return 1.0f;\n    }\n    float2 _2816 = float2(dot(fa_light_texel(param_4), _2794), dot(fa_light_texel(param_5), _2794)) / _2798.xx;\n    float _2818 = _2816.x;\n    bool _2821 = _2818 < _2705.x;\n    bool _2830;\n    if (!_2821)\n    {\n        _2830 = _2818 > _2705.z;\n    }\n    else\n    {\n        _2830 = _2821;\n    }\n    bool _2839;\n    if (!_2830)\n    {\n        _2839 = _2816.y < _2705.y;\n    }\n    else\n    {\n        _2839 = _2830;\n    }\n    bool _2848;\n    if (!_2839)\n    {\n        _2848 = _2816.y > _2705.w;\n    }\n    else\n    {\n        _2848 = _2839;\n    }\n    if (_2848)\n    {\n        return 1.0f;\n    }\n    float _2854 = _2642.x;\n    float _2856;\n    if (_2854 > 0.0f)\n    {\n        _2856 = _2854;\n    }\n    else\n    {\n        _2856 = 1.5f * _2722;\n    }\n    float2 param_9 = _2816;\n    float4 param_10 = _2705;\n    float param_11 = _2798 - (_2856 * (1.0f + (0.5f * _2769)));\n    float param_12 = _2722;\n    float param_13 = 1.0f;\n    float param_14 = _2710.z * 0.25f;\n    float param_15 = (_2722 * min(_2769, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2801, _2710.z);\n    int param_17 = int(_2637.z + 0.5f);\n    float param_18 = _2637.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3416 = _498_fa_ct_b.w > 0.5f;\n    bool _3422;\n    if (_3416)\n    {\n        _3422 = _498_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3422 = _3416;\n    }\n    bool _3428;\n    if (_3422)\n    {\n        _3428 = _2151_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3428 = _3422;\n    }\n    if (_3428)\n    {\n        int param = (int(_2151_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3440 = fa_light_texel(param);\n        float _3441 = _3440.z;\n        if (_3441 > 0.5f)\n        {\n            traced = true;\n            float _3454 = dot(_498_fa_ct_fwd.xyz, world) + _498_fa_ct_fwd.w;\n            float _3460 = ((0.00200000009499490261077880859375f * _3454) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3466 = float4(world, 1.0f);\n            float _3471 = dot(_498_fa_ct_vpw, _3466);\n            if (_3471 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3488 = float2(dot(_498_fa_ct_vpx, _3466), dot(_498_fa_ct_vpy, _3466)) / _3471.xx;\n                float _3493 = (_3488.x * 0.5f) + 0.5f;\n                float _3497;\n                if (_498_fa_ct_a.y > 0.5f)\n                {\n                    _3497 = (_3488.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3497 = 0.5f - (_3488.y * 0.5f);\n                }\n                bool _3513 = _3493 >= 0.0f;\n                bool _3519;\n                if (_3513)\n                {\n                    _3519 = _3493 < 1.0f;\n                }\n                else\n                {\n                    _3519 = _3513;\n                }\n                bool _3525;\n                if (_3519)\n                {\n                    _3525 = _3497 >= 0.0f;\n                }\n                else\n                {\n                    _3525 = _3519;\n                }\n                bool _3531;\n                if (_3525)\n                {\n                    _3531 = _3497 < 1.0f;\n                }\n                else\n                {\n                    _3531 = _3525;\n                }\n                if (_3531)\n                {\n                    int2 _3538 = int2(_498_fa_ct_a.zw);\n                    int2 _3549 = clamp(int2(float2(_3493, _3497) * _498_fa_ct_a.zw), int2(0, 0), _3538 - int2(1, 1));\n                    float _3553;\n                    if (_3441 < 1.5f)\n                    {\n                        _3553 = 1.0f;\n                    }\n                    else\n                    {\n                        _3553 = (_3441 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3568 = fa_screen_tex.Load(int3(_3549, 0));\n                    bool _3571 = _3568.w > 0.5f;\n                    bool _3581;\n                    if (_3571)\n                    {\n                        _3581 = abs(_3454 - _3568.x) <= _3460;\n                    }\n                    else\n                    {\n                        _3581 = _3571;\n                    }\n                    if (_3581)\n                    {\n                        best = mod(floor(_3568.z / _3553), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3549 + int2(-1, -1);\n                        int2 param_2 = _3538;\n                        float param_3 = _3454;\n                        float param_4 = _3460;\n                        float param_5 = _3553;\n                        float param_6 = best;\n                        float _3607 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3607;\n                        int2 param_7 = _3549 + int2(0, -1);\n                        int2 param_8 = _3538;\n                        float param_9 = _3454;\n                        float param_10 = _3460;\n                        float param_11 = _3553;\n                        float param_12 = _3607;\n                        float _3622 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3622;\n                        int2 param_13 = _3549 + int2(1, -1);\n                        int2 param_14 = _3538;\n                        float param_15 = _3454;\n                        float param_16 = _3460;\n                        float param_17 = _3553;\n                        float param_18 = _3622;\n                        float _3637 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3637;\n                        int2 param_19 = _3549 + int2(-1, 0);\n                        int2 param_20 = _3538;\n                        float param_21 = _3454;\n                        float param_22 = _3460;\n                        float param_23 = _3553;\n                        float param_24 = _3637;\n                        float _3652 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3652;\n                        int2 param_25 = _3549 + int2(1, 0);\n                        int2 param_26 = _3538;\n                        float param_27 = _3454;\n                        float param_28 = _3460;\n                        float param_29 = _3553;\n                        float param_30 = _3652;\n                        float _3667 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3667;\n                        int2 param_31 = _3549 + int2(-1, 1);\n                        int2 param_32 = _3538;\n                        float param_33 = _3454;\n                        float param_34 = _3460;\n                        float param_35 = _3553;\n                        float param_36 = _3667;\n                        float _3682 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3682;\n                        int2 param_37 = _3549 + int2(0, 1);\n                        int2 param_38 = _3538;\n                        float param_39 = _3454;\n                        float param_40 = _3460;\n                        float param_41 = _3553;\n                        float param_42 = _3682;\n                        float _3697 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3697;\n                        int2 param_43 = _3549 + int2(1, 1);\n                        int2 param_44 = _3538;\n                        float param_45 = _3454;\n                        float param_46 = _3460;\n                        float param_47 = _3553;\n                        float param_48 = _3697;\n                        float _3712 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3712;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3715 = !traced;\n    bool _3722;\n    if (!_3715)\n    {\n        _3722 = _498_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3722 = _3715;\n    }\n    if (_3722)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2141;\n    if (i == 0)\n    {\n        _2141 = _2151_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2157;\n        if (i == 1)\n        {\n            _2157 = _2151_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2165;\n            if (i == 2)\n            {\n                _2165 = _2151_fa_shadow_split.z;\n            }\n            else\n            {\n                _2165 = _2151_fa_shadow_split.w;\n            }\n            _2157 = _2165;\n        }\n        _2141 = _2157;\n    }\n    return _2141;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2444 = max(_2151_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2449 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2455 = sqrt(1.0f - (_2449 * _2449));\n    float _2463 = min(_2455 / max(_2449, 0.20000000298023223876953125f), 4.0f);\n    float _2468;\n    if (_2151_fa_shadow_bias.y > 0.0f)\n    {\n        _2468 = _2151_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2468 = 1.5f * _2151_fa_shadow_info[ci].x;\n    }\n    float4 _2493 = mul(float4(world + (n * (_2468 * _2455)), 1.0f), _2151_fa_shadow_mat[ci]);\n    float _2500 = _2493.x;\n    bool _2503 = _2500 < _2151_fa_shadow_rect[ci].x;\n    bool _2512;\n    if (!_2503)\n    {\n        _2512 = _2500 > _2151_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2512 = _2503;\n    }\n    bool _2521;\n    if (!_2512)\n    {\n        _2521 = _2493.y < _2151_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2521 = _2512;\n    }\n    bool _2530;\n    if (!_2521)\n    {\n        _2530 = _2493.y > _2151_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2530 = _2521;\n    }\n    bool _2537;\n    if (!_2530)\n    {\n        _2537 = _2493.z > 1.0f;\n    }\n    else\n    {\n        _2537 = _2530;\n    }\n    if (_2537)\n    {\n        return -1.0f;\n    }\n    float _2545;\n    if (_2151_fa_shadow_bias.x > 0.0f)\n    {\n        _2545 = _2151_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2545 = 1.5f * _2151_fa_shadow_info[ci].x;\n    }\n    float2 param = _2493.xy;\n    float4 param_1 = _2151_fa_shadow_rect[ci];\n    float param_2 = _2493.z - ((_2545 * (1.0f + (0.5f * _2463))) / _2444);\n    float param_3 = _2151_fa_shadow_info[ci].x;\n    float param_4 = _2444;\n    float param_5 = _2444 * 0.25f;\n    float param_6 = ((_2151_fa_shadow_info[ci].x * min(_2463, 3.0f)) * 0.5f) / _2444;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2151_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2151_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_498_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2923 = int(_2151_fa_shadow_cfg.x + 0.5f);\n    if (_2923 < 1)\n    {\n        return 1.0f;\n    }\n    float _2938 = dot(world - _2151_fa_shadow_eye.xyz, _2151_fa_shadow_fwd.xyz);\n    int param = _2923 - 1;\n    if (_2938 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2950 = _2923 > 1;\n    bool _2957;\n    if (_2950)\n    {\n        _2957 = _2938 > _2151_fa_shadow_split.x;\n    }\n    else\n    {\n        _2957 = _2950;\n    }\n    if (_2957)\n    {\n        ci = 1;\n    }\n    bool _2961 = _2923 > 2;\n    bool _2968;\n    if (_2961)\n    {\n        _2968 = _2938 > _2151_fa_shadow_split.y;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        ci = 2;\n    }\n    bool _2972 = _2923 > 3;\n    bool _2979;\n    if (_2972)\n    {\n        _2979 = _2938 > _2151_fa_shadow_split.z;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2990 = min(_2923, 4);\n    float _3031;\n    for (int c = ci; c < _2990; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3010 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3010;\n            break;\n        }\n        if (_3010 < 0.0f)\n        {\n            continue;\n        }\n        s = _3010;\n        ci = c;\n        if (_2151_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3031 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3031 = _2151_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3050 = _2151_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3031, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2938 - (fa_shadow_split_at(param_7) - _3050)) / _3050, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3082;\n        if ((ci + 1) < _2923)\n        {\n            _3082 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3082 = 1.0f;\n        }\n        s = lerp(s, _3082, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3190 = _498_fa_ct_b.y > 0.5f;\n    bool _3196;\n    if (_3190)\n    {\n        _3196 = _498_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3196 = _3190;\n    }\n    if (_3196)\n    {\n        float _3210 = dot(_498_fa_ct_fwd.xyz, fa_world_pos) + _498_fa_ct_fwd.w;\n        float4 _3218 = float4(fa_world_pos, 1.0f);\n        float _3224 = dot(_498_fa_ct_vpw, _3218);\n        if (_3224 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3243 = float2(dot(_498_fa_ct_vpx, _3218), dot(_498_fa_ct_vpy, _3218)) / _3224.xx;\n            float _3248 = (_3243.x * 0.5f) + 0.5f;\n            float _3252;\n            if (_498_fa_ct_a.y > 0.5f)\n            {\n                _3252 = (_3243.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3252 = 0.5f - (_3243.y * 0.5f);\n            }\n            bool _3268 = _3248 >= 0.0f;\n            bool _3274;\n            if (_3268)\n            {\n                _3274 = _3248 < 1.0f;\n            }\n            else\n            {\n                _3274 = _3268;\n            }\n            bool _3280;\n            if (_3274)\n            {\n                _3280 = _3252 >= 0.0f;\n            }\n            else\n            {\n                _3280 = _3274;\n            }\n            bool _3286;\n            if (_3280)\n            {\n                _3286 = _3252 < 1.0f;\n            }\n            else\n            {\n                _3286 = _3280;\n            }\n            if (_3286)\n            {\n                float4 _3311 = fa_screen_tex.Load(int3(clamp(int2(float2(_3248, _3252) * _498_fa_ct_a.zw), int2(0, 0), int2(_498_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3314 = _3311.w > 0.5f;\n                bool _3330;\n                if (_3314)\n                {\n                    _3330 = abs(_3210 - _3311.x) <= (((0.00200000009499490261077880859375f * _3210) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3330 = _3314;\n                }\n                if (_3330)\n                {\n                    rt_hit = true;\n                    rt_vis = _3311.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3337 = !rt_hit;\n    bool _3344;\n    if (!_3337)\n    {\n        _3344 = _498_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3344 = _3337;\n    }\n    if (_3344)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3360;\n        if (_498_fa_ct_b.z > 0.5f)\n        {\n            _3360 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3360 = rt_vis;\n        }\n        return _3360;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5177 = _498_fa_ct_a.x < 0.5f;\n    bool _5184;\n    if (!_5177)\n    {\n        _5184 = _2151_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5184 = _5177;\n    }\n    if (_5184)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2151_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5197 = fa_light_texel(param);\n    float _5198 = _5197.y;\n    float len = _5198;\n    if (_5198 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5210 = length(world - _498_fa_camera_pos.xyz);\n    float _5219 = 1.0f - smoothstep(0.5f * _498_fa_ct_b.x, _498_fa_ct_b.x, _5210);\n    if (_5219 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5225 = len;\n    float _5228 = min(_5225, 0.89999997615814208984375f * dist);\n    len = _5228;\n    float _5233 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5210);\n    float _5238 = _5233 + (0.5f * _5228);\n    float3 _5244 = world + (gn * _5233);\n    float _5246 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5307;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5261 = (float(k) + _5246) * 0.083333335816860198974609375f;\n        float3 _5269 = _5244 + (l * (_5261 * len));\n        float4 _5275 = float4(_5269, 1.0f);\n        float _5280 = dot(_498_fa_ct_vpw, _5275);\n        if (_5280 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5298 = float2(dot(_498_fa_ct_vpx, _5275), dot(_498_fa_ct_vpy, _5275)) / _5280.xx;\n        float _5302 = _5298.x * 0.5f;\n        float _5303 = _5302 + 0.5f;\n        if (_498_fa_ct_a.y > 0.5f)\n        {\n            _5307 = (_5298.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5307 = 0.5f - (_5298.y * 0.5f);\n        }\n        bool _5323 = _5303 < 0.0f;\n        bool _5330;\n        if (!_5323)\n        {\n            _5330 = _5303 >= 1.0f;\n        }\n        else\n        {\n            _5330 = _5323;\n        }\n        bool _5337;\n        if (!_5330)\n        {\n            _5337 = _5307 < 0.0f;\n        }\n        else\n        {\n            _5337 = _5330;\n        }\n        bool _5344;\n        if (!_5337)\n        {\n            _5344 = _5307 >= 1.0f;\n        }\n        else\n        {\n            _5344 = _5337;\n        }\n        if (_5344)\n        {\n            break;\n        }\n        float4 _5368 = fa_screen_tex.Load(int3(clamp(int2(float2(_5303, _5307) * _498_fa_ct_a.zw), int2(0, 0), int2(_498_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5368.w < 0.5f)\n        {\n            continue;\n        }\n        float _5386 = (dot(_498_fa_ct_fwd.xyz, _5269) + _498_fa_ct_fwd.w) - _5368.x;\n        if ((_5386 > _5233) && (_5386 < _5238))\n        {\n            occ = max(occ, (1.0f - (_5261 * _5261)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5303, 0.5f - _5302), min(_5307, 1.0f - _5307))));\n        }\n    }\n    return 1.0f - (occ * _5219);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _5518 = fa_baked_keep(param);\n    if (_5518 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _7499 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _7499;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5544 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _7501 = _5544.color;\n    float _7502 = _5544.attenuation;\n    float _7503 = _5544.shadow;\n    bool _5547 = _5544.type == 0;\n    if (_5547 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5544.direction;\n        float _5558 = fa_shadow_factor(param_5, param_6);\n        _7503 = _5558;\n        _7501 *= _5558;\n    }\n    else\n    {\n        bool _5569 = _5544.type != 0;\n        bool _5575;\n        if (_5569)\n        {\n            _5575 = _7502 > 0.0f;\n        }\n        else\n        {\n            _5575 = _5569;\n        }\n        if (_5575)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5544.direction;\n            float _5594 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7503 = _5594;\n            _7501 *= _5594;\n        }\n    }\n    bool _5604 = _498_fa_ct_a.x > 0.5f;\n    bool _5610;\n    if (_5604)\n    {\n        _5610 = _7502 > 0.0f;\n    }\n    else\n    {\n        _5610 = _5604;\n    }\n    if (_5610)\n    {\n        float _5617;\n        if (_5547)\n        {\n            _5617 = 1000000000.0f;\n        }\n        else\n        {\n            _5617 = _5544._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5544.direction;\n        float param_18 = _5617;\n        float _5635 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7503 *= _5635;\n        _7501 *= _5635;\n    }\n    float _5648 = _7502;\n    float _5649 = _5648 * _5518;\n    _7502 = _5649;\n    float3 _5653 = _7501;\n    float3 _5654 = _5653 * _5518;\n    _7501 = _5654;\n    LightSample _7518 = { _5544.direction, _5654, _5649, _7503, _5544._distance, _5544.type };\n    return _7518;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _5665 = n < 0;\n    bool _5672;\n    if (!_5665)\n    {\n        _5672 = n >= fa_light_count();\n    }\n    else\n    {\n        _5672 = _5665;\n    }\n    if (_5672)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    LightSample _5687 = fa_light_shadowed(param_1, param_2, param_3);\n    return _5687;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4411 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4419 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4422 = int(_4411);\n    int _4425 = int(_4419);\n    float _4435 = _4419 - float(_4425);\n    int _4491 = (_4422 * 9) + _4425;\n    int _4511 = ((_4422 + 1) * 9) + _4425;\n    return lerp(lerp(_4486[_4491], _4486[_4491 + 1], _4435), lerp(_4486[_4511], _4486[_4511 + 1], _4435), _4411 - float(_4422));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _7332 = false;\n    float _7333 = 1.0f;\n    float _7334 = 1.0f;\n    float _7335 = 1.0f;\n    float _7336 = 0.0f;\n    float _7337 = 0.0f;\n    float _7338 = 0.0f;\n    float _7339 = 0.0f;\n    float _7341 = 1.0f;\n    bool _7342 = false;\n    float3 _7343 = 0.0f.xxx;\n    float _7344 = 1.0f;\n    float _7345 = 1.0f;\n    float _7346 = 1.0f;\n    float _7347 = 0.0f;\n    float _7348 = 0.0f;\n    float3 _7349 = float3(1.0f, 0.0f, 0.0f);\n    float3 _7350 = float3(0.0f, 0.0f, 1.0f);\n    float _7351 = 1.0f;\n    float _7352 = 1.0f;\n    bool _7353 = false;\n    float _7354 = 0.0f;\n    float3 _7355 = float3(1.0f, 0.0f, 0.0f);\n    float _7356 = 0.0f;\n    float _7357 = 0.0f;\n    float3 _7358 = 1.0f.xxx;\n    float _7359 = 0.0f;\n    float _4571 = clamp(s.specular, 0.0f, 1.0f);\n    float _4575 = clamp(s.ior, 1.0f, 3.0f);\n    bool _4580 = (_4571 != 1.0f) || (_4575 != 1.5f);\n    bool _4589;\n    if (!_4580)\n    {\n        _4589 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _4589 = _4580;\n    }\n    if (_4589)\n    {\n        float _4597 = (_4575 - 1.0f) / (_4575 + 1.0f);\n        f0 = lerp(min((_4597 * _4597).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _4571, s.albedo, metallic.xxx);\n        _7333 = lerp(_4571, 1.0f, metallic);\n        _7332 = true;\n    }\n    float _4624 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_4624 > 0.0f)\n    {\n        float _4632 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _7336 = _4624;\n        _7337 = _4632;\n        float _4639 = _4632 * _4632;\n        _7338 = _4639;\n        _7339 = _4639 * _4639;\n        float _4651 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _7341 = _4651;\n        _7334 = 1.0f - (_4624 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _4651, 0.0f, 1.0f), 5.0f))));\n        _7332 = true;\n    }\n    float3 _4670 = max(s.sheen_color, 0.0f.xxx);\n    float _4679 = max(_4670.x, max(_4670.y, _4670.z));\n    if (_4679 > 0.0f)\n    {\n        float _4687 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _7342 = true;\n        _7343 = _4670;\n        _7344 = _4687;\n        _7345 = _4687 * _4687;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _4687;\n        float _4704 = fa_sheen_albedo(param, param_1);\n        _7347 = _4704;\n        _7346 = 1.0f - min(_4679 * _4704, 1.0f);\n        _7332 = true;\n    }\n    _7335 = _7334 * _7346;\n    float _4723 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_4723 != 0.0f)\n    {\n        float3 _4738 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _4738;\n        if (dot(_4738, _4738) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _4750 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_4750.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _4750.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _4750.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _4754 = t;\n        float3 _4755 = normalize(_4754);\n        t = _4755;\n        float3 _4780 = normalize((_4755 * cos(s.anisotropy_rotation)) + ((cross(n, _4755) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _7349 = _4780;\n        _7350 = cross(n, _4780);\n        float _4790 = roughness * roughness;\n        float _4796 = lerp(_4790, 1.0f, _4723 * _4723);\n        bool _4798 = _4723 > 0.0f;\n        _7351 = _4798 ? _4796 : _4790;\n        _7352 = _4798 ? _4790 : _4796;\n        _7348 = _4723;\n        _7332 = true;\n    }\n    float _4815 = clamp(s.hair, 0.0f, 1.0f);\n    if (_4815 > 0.0f)\n    {\n        float3 _4830 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _4830;\n        if (dot(_4830, _4830) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _4841 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_4841.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _4841.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _4841.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _4845 = t_1;\n        float3 _4846 = normalize(_4845);\n        t_1 = _4846;\n        float3 _4855 = cross(n, _4846) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _7355 = normalize((t_1 * s.hair_flow.x) + (_4855 * s.hair_flow.y));\n        }\n        else\n        {\n            _7355 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_4855 * sin(s.anisotropy_rotation)));\n        }\n        _7353 = true;\n        _7354 = _4815;\n        _7356 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _7357 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _7358 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _7359 = clamp(s.hair_wrap, 0.0f, 1.0f) * _4815;\n        _7332 = true;\n    }\n    FaLayers _7388 = { _7332, _7333, _7334, _7335, _7336, _7337, _7338, _7339, i.world_normal, _7341, _7342, _7343, _7344, _7345, _7346, _7347, _7348, _7349, _7350, _7351, _7352, _7353, _7354, _7355, _7356, _7357, _7358, _7359 };\n    return _7388;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4375 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4378 = _4375.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4378 * _4378, exp2((-9.27999973297119140625f) * ndv)) * _4378) + _4375.y)) + _4375.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _3952 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3959 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3966 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3972 = dot(bx.xyz, d);\n    float _3976 = dot(by.xyz, d);\n    float _3980 = dot(bz.xyz, d);\n    float _3986;\n    if (_3972 > 9.9999999747524270787835121154785e-07f)\n    {\n        _3986 = (1.0f - _3952) / _3972;\n    }\n    else\n    {\n        float _4000;\n        if (_3972 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4000 = ((-1.0f) - _3952) / _3972;\n        }\n        else\n        {\n            _4000 = 1000000015047466219876688855040.0f;\n        }\n        _3986 = _4000;\n    }\n    float tx = _3986;\n    float _4017;\n    if (_3976 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4017 = (1.0f - _3959) / _3976;\n    }\n    else\n    {\n        float _4030;\n        if (_3976 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4030 = ((-1.0f) - _3959) / _3976;\n        }\n        else\n        {\n            _4030 = 1000000015047466219876688855040.0f;\n        }\n        _4017 = _4030;\n    }\n    float ty = _4017;\n    float _4046;\n    if (_3980 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4046 = (1.0f - _3966) / _3980;\n    }\n    else\n    {\n        float _4059;\n        if (_3980 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4059 = ((-1.0f) - _3966) / _3980;\n        }\n        else\n        {\n            _4059 = 1000000015047466219876688855040.0f;\n        }\n        _4046 = _4059;\n    }\n    float _4071 = tx;\n    float _4074 = (_4071 > 0.0f) ? _4071 : 1000000015047466219876688855040.0f;\n    tx = _4074;\n    float _4075 = ty;\n    float _4078 = (_4075 > 0.0f) ? _4075 : 1000000015047466219876688855040.0f;\n    ty = _4078;\n    float _4088 = min(_4074, min(_4078, (_4046 > 0.0f) ? _4046 : 1000000015047466219876688855040.0f));\n    if (_4088 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4104 = (fa_world_pos + (d * _4088)) - posw.xyz;\n    float3 _4109;\n    if (dot(_4104, _4104) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4109 = normalize(_4104);\n    }\n    else\n    {\n        _4109 = d;\n    }\n    return _4109;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3766 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3769 = _3766.x;\n    float _3771 = _3766.z;\n    float2 e = float2(_3769, _3771);\n    if (_3766.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3771)) * ((_3769 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3769)) * ((_3771 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3805_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3805_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _3818;\n    if (lv == 0)\n    {\n        _3818 = 0.0f;\n    }\n    else\n    {\n        _3818 = res + 2.0f;\n    }\n    float _3828;\n    if (lv == 0)\n    {\n        _3828 = 0.0f;\n    }\n    else\n    {\n        _3828 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_3818, _3828)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _3874;\n    if (res > 64.5f)\n    {\n        _3874 = 5.0f;\n    }\n    else\n    {\n        _3874 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _3889 = clamp(rough, 0.0f, 1.0f) * (_3874 - 1.0f);\n    int _3896 = int(min(floor(_3889), _3874 - 2.0f));\n    float _3901 = _3889 - float(_3896);\n    float3 param = d;\n    float2 _3905 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3896;\n    float2 param_4 = _3905;\n    float3 _3915 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_3901 < 0.00200000009499490261077880859375f)\n    {\n        return _3915;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3896 + 1;\n    float2 param_8 = _3905;\n    return lerp(_3915, fa_probe_level(param_5, param_6, param_7, param_8), _3901.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_498_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4135 = (1.0f - _498_fa_rpa_tile.w) - _498_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4139 = _4135 > 0.0005000000237487256526947021484375f;\n    bool _4146;\n    if (_4139)\n    {\n        _4146 = _498_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4146 = _4139;\n    }\n    if (_4146)\n    {\n        float _4152 = rough * rough;\n        float _4183 = 0.60000002384185791015625f * _4152;\n        outc = lerp(lerp(_498_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_498_fa_env_horizon.xyz, _498_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4152)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4183, 0.0500000007450580596923828125f + _4183, d.y).xxx), ((_498_fa_env_sky.xyz + _498_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4152 * 0.60000002384185791015625f).xxx) * _4135;\n    }\n    float4 _4249;\n    float4 _4270;\n    float4 _4284;\n    float4 _4298;\n    float4 _4312;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _498_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4135;\n        bool _4239;\n        if (_4139)\n        {\n            _4239 = _498_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4239 = _4139;\n        }\n        bool run = _4239;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4249 = _498_fa_rpa_tile;\n            }\n            else\n            {\n                _4249 = _498_fa_rpb_tile;\n            }\n            origin = _4249.xy;\n            res = _4249.z;\n            wgt = _4249.w;\n            run = _4249.w > 0.0f;\n            if (t == 1)\n            {\n                _4270 = _498_fa_rpa_pos;\n            }\n            else\n            {\n                _4270 = _498_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4284 = _498_fa_rpa_bx;\n            }\n            else\n            {\n                _4284 = _498_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4298 = _498_fa_rpa_by;\n            }\n            else\n            {\n                _4298 = _498_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4312 = _498_fa_rpa_bz;\n            }\n            else\n            {\n                _4312 = _498_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4270;\n                float4 param_2 = _4284;\n                float4 param_3 = _4298;\n                float4 param_4 = _4312;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _4934 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4934, _4934) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_4934), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _4962;\n            if (L.aniso >= 0.0f)\n            {\n                _4962 = L.b;\n            }\n            else\n            {\n                _4962 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_4962, v), _4962), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _4993 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _4993.x) + (L.f90.xxx * _4993.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5063 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5063.x) + _5063.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _5124 = clamp(s.metallic, 0.0f, 1.0f);\n    float _5128 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _5139 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5139;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5124;\n    float param_5 = _5128;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _5124.xxx);\n    FaLayers _5156 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5156;\n    float3 param_8 = _5139;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5128;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5756 = fa_light_unshadowed(param, param_1);\n        float _5764 = dot(_5756.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_5764 > bestPower)\n        {\n            bestPower = _5764;\n            best = n;\n        }\n    }\n    float3 lit = (_498_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5793 = fa_light(param_2, param_3);\n        float _5801;\n        if (dot(s.normal, _5793.direction) > 0.5f)\n        {\n            _5801 = 1.0f;\n        }\n        else\n        {\n            _5801 = _5807_dark;\n        }\n        lit += ((s.albedo * _5793.color) * _5801);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _5807_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2151_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3110 = int(_2151_fa_shadow_cfg.x + 0.5f);\n    float _3120 = dot(world - _2151_fa_shadow_eye.xyz, _2151_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3125 = _3110 > 0;\n    bool _3134;\n    if (_3125)\n    {\n        int param = _3110 - 1;\n        _3134 = _3120 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3134 = _3125;\n    }\n    if (_3134)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3140 = _3110 > 1;\n        bool _3147;\n        if (_3140)\n        {\n            _3147 = _3120 > _2151_fa_shadow_split.x;\n        }\n        else\n        {\n            _3147 = _3140;\n        }\n        if (_3147)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3153 = _3110 > 2;\n        bool _3160;\n        if (_3153)\n        {\n            _3160 = _3120 > _2151_fa_shadow_split.y;\n        }\n        else\n        {\n            _3160 = _3153;\n        }\n        if (_3160)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3166 = _3110 > 3;\n        bool _3173;\n        if (_3166)\n        {\n            _3173 = _3120 > _2151_fa_shadow_split.z;\n        }\n        else\n        {\n            _3173 = _3166;\n        }\n        if (_3173)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _5900 = int2(frag) & int2(3, 3);\n    int _5903 = _5900.x;\n    int _5906 = _5900.y;\n    int _5907 = _5906 & 1;\n    int _5920 = _5906 >> 1;\n    return (float((4 * ((2 * ((_5903 & 1) ^ _5907)) + _5907)) + ((2 * ((_5903 >> 1) ^ _5920)) + _5920)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _5943 = _498_fa_retro.z > 0.5f;\n    if (_5943)\n    {\n        float3 param = c;\n        float3 _5948 = fa_linear_to_srgb(param);\n        c = _5948;\n    }\n    float _5953 = exp2(_498_fa_retro.x) - 1.0f;\n    float _5958;\n    if (_498_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _5958 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5958 = 0.5f;\n    }\n    c = floor((c * _5953) + _5958.xxx) / _5953.xxx;\n    if (_5943)\n    {\n        float3 param_2 = c;\n        float3 _5984 = fa_srgb_to_linear(param_2);\n        c = _5984;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _7103 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7103 = -_7103;\n    }\n    float2 param = fa_uv;\n    float2 _6726 = fa_retro_uv(param);\n    float3 _6736 = normalize(_498_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _7116 = { fa_world_pos, _7103, fa_world_tangent, _6726, fa_vertex_color, _6736, gl_FrontFacing };\n    SurfaceInput param_2 = _7116;\n    Surface _6744 = fa_standard_surface(param_2);\n    float3 _7134 = _6744.albedo;\n    float _7135 = _6744.alpha;\n    float3 _7136 = _6744.normal;\n    float _7137 = _6744.metallic;\n    float _7138 = _6744.roughness;\n    float _7139 = _6744.occlusion;\n    float3 _7140 = _6744.emission;\n    float _7141 = _6744.clearcoat;\n    float _7142 = _6744.clearcoat_roughness;\n    float3 _7143 = _6744.sheen_color;\n    float _7144 = _6744.sheen_roughness;\n    float _7145 = _6744.anisotropy;\n    float _7146 = _6744.anisotropy_rotation;\n    float _7147 = _6744.specular;\n    float _7148 = _6744.ior;\n    float3 _7149 = _6744.specular_color;\n    float _7150 = _6744.transmission;\n    float _7151 = _6744.thickness;\n    float3 _7152 = _6744.attenuation_color;\n    float _7153 = _6744.attenuation_distance;\n    float _7154 = _6744.hair;\n    float _7155 = _6744.hair_shift;\n    float _7156 = _6744.hair_secondary_shift;\n    float3 _7157 = _6744.hair_secondary_color;\n    float _7158 = _6744.hair_wrap;\n    float2 _7159 = _6744.hair_flow;\n    SurfaceInput _7124 = { fa_world_pos, _7103, fa_world_tangent, _6726, fa_vertex_color, _6736, gl_FrontFacing };\n    SurfaceInput param_3 = _7124;\n    Surface param_4 = _6744;\n    surface(param_3, param_4);\n    _7134 = param_4.albedo;\n    _7135 = param_4.alpha;\n    _7136 = param_4.normal;\n    _7137 = param_4.metallic;\n    _7138 = param_4.roughness;\n    _7139 = param_4.occlusion;\n    _7140 = param_4.emission;\n    _7141 = param_4.clearcoat;\n    _7142 = param_4.clearcoat_roughness;\n    _7143 = param_4.sheen_color;\n    _7144 = param_4.sheen_roughness;\n    _7145 = param_4.anisotropy;\n    _7146 = param_4.anisotropy_rotation;\n    _7147 = param_4.specular;\n    _7148 = param_4.ior;\n    _7149 = param_4.specular_color;\n    _7150 = param_4.transmission;\n    _7151 = param_4.thickness;\n    _7152 = param_4.attenuation_color;\n    _7153 = param_4.attenuation_distance;\n    _7154 = param_4.hair;\n    _7155 = param_4.hair_shift;\n    _7156 = param_4.hair_secondary_shift;\n    _7157 = param_4.hair_secondary_color;\n    _7158 = param_4.hair_wrap;\n    _7159 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _7103;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7134 = param_7;\n    _7136 = param_8;\n    if (_498_fa_emissive.w < 0.5f)\n    {\n        Surface _7265 = { _7134, _7135, _7136, _7137, _7138, _7139, _7140, _7141, _7142, _7143, _7144, _7145, _7146, _7147, _7148, _7149, _7150, _7151, _7152, _7153, _7154, _7155, _7156, _7157, _7158, _7159 };\n        Surface param_9 = _7265;\n        float3 param_10 = _7103;\n        fa_apply_weather(param_9, param_10);\n        _7134 = param_9.albedo;\n        _7135 = param_9.alpha;\n        _7136 = param_9.normal;\n        _7137 = param_9.metallic;\n        _7138 = param_9.roughness;\n        _7139 = param_9.occlusion;\n        _7140 = param_9.emission;\n        _7141 = param_9.clearcoat;\n        _7142 = param_9.clearcoat_roughness;\n        _7143 = param_9.sheen_color;\n        _7144 = param_9.sheen_roughness;\n        _7145 = param_9.anisotropy;\n        _7146 = param_9.anisotropy_rotation;\n        _7147 = param_9.specular;\n        _7148 = param_9.ior;\n        _7149 = param_9.specular_color;\n        _7150 = param_9.transmission;\n        _7151 = param_9.thickness;\n        _7152 = param_9.attenuation_color;\n        _7153 = param_9.attenuation_distance;\n        _7154 = param_9.hair;\n        _7155 = param_9.hair_shift;\n        _7156 = param_9.hair_secondary_shift;\n        _7157 = param_9.hair_secondary_color;\n        _7158 = param_9.hair_wrap;\n        _7159 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_498_fa_emissive.w > 0.5f)\n    {\n        result = _7134;\n    }\n    else\n    {\n        float3 _6795 = _7136;\n        float3 _6796 = normalize(_6795);\n        _7136 = _6796;\n        SurfaceInput _7132 = { fa_world_pos, _7103, fa_world_tangent, _6726, fa_vertex_color, _6736, gl_FrontFacing };\n        SurfaceInput param_11 = _7132;\n        Surface _7318 = { _7134, _7135, _6796, _7137, _7138, _7139, _7140, _7141, _7142, _7143, _7144, _7145, _7146, _7147, _7148, _7149, _7150, _7151, _7152, _7153, _7154, _7155, _7156, _7157, _7158, _7159 };\n        Surface param_12 = _7318;\n        float3 _6807 = lighting(param_11, param_12);\n        result = _6807;\n    }\n    float3 _6811 = result;\n    float3 _6812 = _6811 + _7140;\n    result = _6812;\n    float3 param_13 = _6812;\n    float3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _6821 = _498_fa_fog.w > 0.0f;\n    bool _6828;\n    if (!_6821)\n    {\n        _6828 = _498_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6828 = _6821;\n    }\n    if (_6828)\n    {\n        float3 _6837 = fa_world_pos - _498_fa_camera_pos.xyz;\n        float _6843 = dot(_6837, _498_fa_fog_c.xyz);\n        bool _6847 = _498_fa_fog_c.w > 0.5f;\n        float _6848;\n        if (_6847)\n        {\n            _6848 = _6843;\n        }\n        else\n        {\n            _6848 = length(_6837);\n        }\n        float _6860 = _6848 - _498_fa_fog_b.x;\n        if (_6860 > 0.0f)\n        {\n            float _6869 = _498_fa_fog.w * _6860;\n            float tau = _6869 * _6869;\n            if (_498_fa_fog_b.y > 0.0f)\n            {\n                float _6885;\n                if (_6847)\n                {\n                    _6885 = fa_world_pos.y - (_498_fa_fog_c.y * _6843);\n                }\n                else\n                {\n                    _6885 = _498_fa_camera_pos.y;\n                }\n                float _6906 = lerp(_6885, fa_world_pos.y, clamp(_498_fa_fog_b.x / _6848, 0.0f, 1.0f));\n                float _6910 = fa_world_pos.y - _6906;\n                float _6915 = _6906 - _498_fa_fog_b.z;\n                float _6920 = fa_world_pos.y - _498_fa_fog_b.z;\n                bool _6923 = _6915 <= 0.0f;\n                bool _6924 = !_6923;\n                bool _6930;\n                if (_6924)\n                {\n                    _6930 = _498_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6930 = _6923;\n                }\n                float _6931;\n                if (_6930)\n                {\n                    _6931 = _498_fa_fog_b.y;\n                }\n                else\n                {\n                    _6931 = _498_fa_fog_b.y * exp(-min(_498_fa_fog_b.w * _6915, 80.0f));\n                }\n                bool _6958;\n                if (_6924)\n                {\n                    _6958 = _498_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6958 = _6923;\n                }\n                float _6959;\n                if (_6958)\n                {\n                    _6959 = _498_fa_fog_b.y * _6915;\n                }\n                else\n                {\n                    _6959 = (_498_fa_fog_b.y * (1.0f - exp(-min(_498_fa_fog_b.w * _6915, 80.0f)))) / _498_fa_fog_b.w;\n                }\n                bool _6984 = _6920 <= 0.0f;\n                bool _6991;\n                if (!_6984)\n                {\n                    _6991 = _498_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6991 = _6984;\n                }\n                float _6992;\n                if (_6991)\n                {\n                    _6992 = _498_fa_fog_b.y * _6920;\n                }\n                else\n                {\n                    _6992 = (_498_fa_fog_b.y * (1.0f - exp(-min(_498_fa_fog_b.w * _6920, 80.0f)))) / _498_fa_fog_b.w;\n                }\n                float _7019;\n                if (abs(_6910) < 0.001000000047497451305389404296875f)\n                {\n                    _7019 = _6931;\n                }\n                else\n                {\n                    _7019 = (_6992 - _6959) / _6910;\n                }\n                tau += (_6860 * max(_7019, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_498_fa_retro.w > 0.5f)\n            {\n                f = clamp((_6848 - _498_fa_retro_b.x) / max(_498_fa_retro_b.y - _498_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _498_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_498_fa_retro.x > 0.0f)\n    {\n        float3 param_15 = result;\n        float3 _7089 = fa_retro_depth(param_15);\n        result = _7089;\n    }\n    fa_frag_color = float4(result, _7135);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_498",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2151",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5807",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n    float4 _82_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _331 = int(_328_fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexIndex >= _350)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexIndex) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _669 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _669;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0f;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / _115.xx) * _111) + 0.5f.xx) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _139;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _676 = _518.world_pos;\n    fa_world_pos = _676;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = mul(float4(_676, 1.0f), _82_fa_view_proj);\n    float4 _547 = fa_retro_snap(param_6);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_498",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2151",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5807",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _580 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _580;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _587 = _432.world_pos;\n    fa_world_pos = _587;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = mul(float4(_587, 1.0f), _69_fa_view_proj);\n    float4 _461 = fa_retro_snap(param_6);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_542, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_498",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2151",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5807",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n    float4 _88_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _456 = int(_328_fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexIndex >= _475)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexIndex) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_328_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _806 = { mul(float4(position, 1.0f), model).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _806;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _813 = _643.world_pos;\n    fa_world_pos = _813;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(float4(_813, 1.0f), _88_fa_view_proj);\n    float4 _672 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_773, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_498",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2151",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5807",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _600 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _600;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _607 = _362.world_pos;\n    float4 _373 = float4(_607, 1.0f);\n    fa_world_pos = _607;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = mul(_373, _75_fa_view_proj);\n    float4 _394 = fa_retro_snap(param_6);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_607 + mul(_454, fa_prev_model()).xyz) - mul(_454, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n    float4 _194_fa_weather : packoffset(c58);\n    float4 _194_fa_weather2 : packoffset(c59);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194_fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194_fa_layers_a.x;\n    float _937 = _194_fa_layers_a.y;\n    float _940 = _194_fa_layers_a.z;\n    float _939 = _194_fa_layers_b.w;\n    float _942 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    Surface _981 = { _269.xyz, _269.w, _931, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _936, _937, _194_fa_layers_b.xyz, _939, _940, _194_fa_layers_a.w, _942, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _954 };\n    return _981;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _815 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _815;\n    SurfaceInput _823 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _823;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n    float4 _105_fa_weather : packoffset(c12);\n    float4 _105_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _738_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _738_fa_vel_prev_vp : packoffset(c4);\n    float4 _738_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _105_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1011 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1011;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _112 = _105_fa_retro.x > 0.0f;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0f;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / _137.xx) * _133) + 0.5f.xx) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _161;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexIndex >= _548)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexIndex) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _632 = int(_354_fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _632;\n    int param_1 = int(_354_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1018 = _757.world_pos;\n    float4 _768 = float4(_1018, 1.0f);\n    fa_world_pos = _1018;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = mul(_768, _105_fa_view_proj);\n    float4 _789 = fa_retro_snap(param_6);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_768, _105_fa_light_vp).z;\n    fa_pre_r0 = float3(_105_fa_light_vp[0].x, _105_fa_light_vp[1].x, _105_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105_fa_light_vp[0].y, _105_fa_light_vp[1].y, _105_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105_fa_light_vp[0].z, _105_fa_light_vp[1].z, _105_fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_768, _738_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1018 + mul(_848, fa_prev_model()).xyz) - mul(_848, model).xyz, 1.0f), _738_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _624_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _624_fa_vel_prev_vp : packoffset(c4);\n    float4 _624_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _906 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _906;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_805, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _913 = _643.world_pos;\n    float4 _654 = float4(_913, 1.0f);\n    fa_world_pos = _913;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(_654, _95_fa_view_proj);\n    float4 _675 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_654, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_654, _624_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_913 + mul(_735, fa_prev_model()).xyz) - mul(_735, model).xyz, 1.0f), _624_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_865, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _362_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _985_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _985_fa_vel_prev_vp : packoffset(c4);\n    float4 _985_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _609 = int(_362_fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexIndex >= _628)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexIndex) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1284 = { mul(float4(position, 1.0f), model).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1284;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _119_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / _151.xx) * _147) + 0.5f.xx) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _175;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexIndex >= _800)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexIndex) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _884 = int(_362_fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _884;\n    int param_1 = int(_362_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1165, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1291 = _1004.world_pos;\n    float4 _1015 = float4(_1291, 1.0f);\n    fa_world_pos = _1291;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = mul(_1015, _119_fa_view_proj);\n    float4 _1036 = fa_retro_snap(param_6);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1015, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1015, _985_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1291 + mul(_1095, fa_prev_model()).xyz) - mul(_1095, model).xyz, 1.0f), _985_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1247, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 224,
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
            "size": 960,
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
