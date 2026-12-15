{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _420 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _420;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _427 = _278.world_pos;\n    fa_world_pos = _427;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = mul(float4(_427, 1.0f), _57_fa_view_proj);\n    float4 _307 = fa_retro_snap(param_6);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5017[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _675_fa_camera_pos : packoffset(c0);\n    float4 _675_fa_ambient : packoffset(c1);\n    float4 _675_fa_base_color : packoffset(c2);\n    float4 _675_fa_emissive : packoffset(c3);\n    float4 _675_fa_model_emissive : packoffset(c4);\n    float4 _675_fa_pbr : packoffset(c5);\n    float4 _675_fa_maps : packoffset(c6);\n    float4 _675_fa_fog : packoffset(c7);\n    float4 _675_fa_fog_b : packoffset(c8);\n    float4 _675_fa_fog_c : packoffset(c9);\n    float4 _675_fa_counts : packoffset(c10);\n    float4 _675_fa_env_sky : packoffset(c11);\n    float4 _675_fa_env_horizon : packoffset(c12);\n    float4 _675_fa_time : packoffset(c13);\n    float4 _675_fa_cl_vpx : packoffset(c14);\n    float4 _675_fa_cl_vpy : packoffset(c15);\n    float4 _675_fa_cl_vpw : packoffset(c16);\n    float4 _675_fa_cl_fwd : packoffset(c17);\n    float4 _675_fa_cl_grid : packoffset(c18);\n    float4 _675_fa_cl_info : packoffset(c19);\n    float4 _675_fa_layers_a : packoffset(c20);\n    float4 _675_fa_layers_b : packoffset(c21);\n    float4 _675_fa_layers_c : packoffset(c22);\n    float4 _675_fa_layers_d : packoffset(c23);\n    float4 _675_fa_ct_a : packoffset(c24);\n    float4 _675_fa_ct_b : packoffset(c25);\n    float4 _675_fa_ct_vpx : packoffset(c26);\n    float4 _675_fa_ct_vpy : packoffset(c27);\n    float4 _675_fa_ct_vpw : packoffset(c28);\n    float4 _675_fa_ct_fwd : packoffset(c29);\n    float4 _675_fa_tr_a : packoffset(c30);\n    float4 _675_fa_tr_b : packoffset(c31);\n    float4 _675_fa_probe_sh[9] : packoffset(c32);\n    float4 _675_fa_atlas : packoffset(c41);\n    float4 _675_fa_rpa_tile : packoffset(c42);\n    float4 _675_fa_rpa_pos : packoffset(c43);\n    float4 _675_fa_rpa_bx : packoffset(c44);\n    float4 _675_fa_rpa_by : packoffset(c45);\n    float4 _675_fa_rpa_bz : packoffset(c46);\n    float4 _675_fa_rpb_tile : packoffset(c47);\n    float4 _675_fa_rpb_pos : packoffset(c48);\n    float4 _675_fa_rpb_bx : packoffset(c49);\n    float4 _675_fa_rpb_by : packoffset(c50);\n    float4 _675_fa_rpb_bz : packoffset(c51);\n    float4 _675_fa_gi : packoffset(c52);\n    float4 _675_fa_gi_px : packoffset(c53);\n    float4 _675_fa_retro : packoffset(c54);\n    float4 _675_fa_retro_b : packoffset(c55);\n    float4 _675_fa_layers_e : packoffset(c56);\n    float4 _675_fa_layers_f : packoffset(c57);\n    float4 _675_fa_weather : packoffset(c58);\n    float4 _675_fa_weather2 : packoffset(c59);\n    float4 _675_fa_weather3 : packoffset(c60);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2407_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2407_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2407_fa_shadow_info[4] : packoffset(c20);\n    float4 _2407_fa_shadow_split : packoffset(c24);\n    float4 _2407_fa_shadow_cfg : packoffset(c25);\n    float4 _2407_fa_shadow_bias : packoffset(c26);\n    float4 _2407_fa_shadow_eye : packoffset(c27);\n    float4 _2407_fa_shadow_fwd : packoffset(c28);\n    float4 _2407_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8112_alphaCutoff : packoffset(c0);\n    float _8112_fa_pad0 : packoffset(c0.y);\n    float _8112_fa_pad1 : packoffset(c0.z);\n    float _8112_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8174;\n    if (_675_fa_retro_b.z > 0.5f)\n    {\n        _8174 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8174 = uv;\n    }\n    return _8174;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1689 = _675_fa_cl_info.x < 0.0f;\n    bool _1696;\n    if (!_1689)\n    {\n        _1696 = _675_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1696 = _1689;\n    }\n    bool _1704;\n    if (!_1696)\n    {\n        _1704 = _675_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1704 = _1696;\n    }\n    bool _1711;\n    if (!_1704)\n    {\n        _1711 = _675_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1711 = _1704;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _675_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    if (_1718)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1728 = float4(world_pos, 1.0f);\n    float _1734 = dot(_675_fa_cl_vpw, _1728);\n    if (!(_1734 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1756 = float2(dot(_675_fa_cl_vpx, _1728), dot(_675_fa_cl_vpy, _1728)) / _1734.xx;\n    int _1760 = int(_675_fa_cl_grid.x);\n    int _1764 = int(_675_fa_cl_grid.y);\n    int param = (int(_675_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_675_fa_cl_fwd.xyz, world_pos) + _675_fa_cl_fwd.w, _675_fa_cl_grid.w) / _675_fa_cl_grid.w) * _675_fa_cl_grid.z)), 0, int(_675_fa_cl_info.y) - 1) * _1764) + clamp(int(floor(((_1756.y * 0.5f) + 0.5f) * _675_fa_cl_grid.y)), 0, _1764 - 1)) * _1760)) + clamp(int(floor(((_1756.x * 0.5f) + 0.5f) * _675_fa_cl_grid.x)), 0, _1760 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1840 = fa_cluster_texel(param);\n    return int2(int(_1840.x), int(_1840.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6946 = dot(_675_fa_ct_fwd.xyz, world_pos) + _675_fa_ct_fwd.w;\n    float _6949 = fwidth(_6946);\n    bool _6952 = _675_fa_ct_b.y > 0.5f;\n    bool _6959;\n    if (!_6952)\n    {\n        _6959 = _675_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6959 = _6952;\n    }\n    if (_6959)\n    {\n        fa_rt_slope = min(1.5f * _6949, 0.100000001490116119384765625f * _6946);\n    }\n    fa_cl_ndir = int(_675_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6975 = fa_cluster_lookup(param);\n    fa_cl_slot = _6975.x;\n    fa_cl_local = _6975.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8158 = fa_linear_to_srgb(param);\n        c = _8158;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8166 = fa_srgb_to_linear(param_1);\n            c = _8166;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _675_fa_env_horizon.w);\n    float param = _675_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8306 = fa_tex_fix(param_2, param_3);\n    float4 _11519 = base_t;\n    _11519.x = _8306.x;\n    _11519.y = _8306.y;\n    _11519.z = _8306.z;\n    base_t = _11519;\n    float4 _8320 = (_11519 * _675_fa_base_color) * i.vertex_color;\n    float3 _11246 = i.world_normal;\n    float2 _11269 = 0.0f.xx;\n    if (_675_fa_maps.z > 0.5f)\n    {\n        float param_4 = _675_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _675_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8355 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8355 * 2.0f) - 1.0f.xxx;\n        bool _8362 = _675_fa_layers_f.w > 0.5f;\n        bool _8369;\n        if (_8362)\n        {\n            _8369 = _675_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8369 = _8362;\n        }\n        if (_8369)\n        {\n            _11269 = m.xy;\n        }\n        else\n        {\n            float3 _8378 = m;\n            float2 _8380 = _8378.xy * _675_fa_maps.x;\n            float3 _11527 = _8378;\n            _11527.x = _8380.x;\n            _11527.y = _8380.y;\n            m = _11527;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11527;\n            _11246 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _675_fa_env_horizon.w);\n    float param_10 = _675_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8410 = fa_tex_fix(param_12, param_13);\n    float4 _11530 = mrt;\n    _11530.x = _8410.x;\n    _11530.y = _8410.y;\n    _11530.z = _8410.z;\n    mrt = _11530;\n    float4 _8440 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _675_fa_env_horizon.w);\n    float param_14 = _675_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8440.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8451 = fa_tex_fix(param_16, param_17);\n    float param_18 = _675_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _675_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8483 = fa_tex_fix(param_20, param_21);\n    float _11251 = _675_fa_layers_a.x;\n    float _11252 = _675_fa_layers_a.y;\n    float _11255 = _675_fa_layers_a.z;\n    float _11254 = _675_fa_layers_b.w;\n    float _11257 = _675_fa_layers_c.x;\n    if (_675_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_675_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11251 *= _8451.y;\n            _11252 *= _8451.z;\n            _11254 *= _8440.w;\n        }\n        if (_675_fa_layers_c.z > 1.5f)\n        {\n            _11255 *= mrt.x;\n            _11257 *= mrt.w;\n        }\n    }\n    Surface _11296 = { _8320.xyz, _8320.w, _11246, clamp(_675_fa_pbr.x * _8410.z, 0.0f, 1.0f), clamp(_675_fa_pbr.y * _8410.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_675_fa_maps.y * (_8451.x - 1.0f)), _675_fa_emissive.xyz + (_675_fa_model_emissive.xyz * _8483), _11251, _11252, _675_fa_layers_b.xyz, _11254, _11255, _675_fa_layers_a.w, _11257, _675_fa_layers_c.y, _675_fa_layers_d.xyz, _675_fa_tr_a.x, _675_fa_tr_a.y, _675_fa_tr_b.xyz, _675_fa_tr_a.z, _675_fa_layers_e.x, _675_fa_layers_e.y, _675_fa_layers_e.z, _675_fa_layers_f.xyz, _675_fa_layers_e.w, _11269 };\n    return _11296;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1920 = rect.zw - rect.xy;\n    float2 _1924 = _1920 * atlas;\n    float2 _1928 = ddx * _1924;\n    float2 _1932 = ddy * _1924;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1920), clamp(0.5f * log2(max(max(dot(_1928, _1928), dot(_1932, _1932)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1965 = _675_fa_counts.y < 0.5f;\n    bool _1972;\n    if (!_1965)\n    {\n        _1972 = _675_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1972 = _1965;\n    }\n    if (_1972)\n    {\n        return;\n    }\n    float3 _1978 = ddx(world_pos);\n    float3 _1981 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1985 = fa_cluster_texel(param);\n    int _1989 = int(_1985.w);\n    if (_1989 < 1)\n    {\n        return;\n    }\n    int _1999 = int(_675_fa_counts.y + 0.5f);\n    int param_1 = _1999;\n    float4 _2003 = fa_light_texel(param_1);\n    float2 _2006 = _2003.yz;\n    int _2010 = int(_2003.w);\n    int param_2 = _1999 + 1;\n    float4 _2015 = fa_light_texel(param_2);\n    float _2016 = _2015.x;\n    int _2022 = int(_675_fa_counts.w + 0.5f) - 1;\n    int _2026 = int(_1985.z);\n    float3 _2291;\n    for (int k = 0; k < _1989; k++)\n    {\n        int _2039 = _2026 + k;\n        int param_3 = _2010 + (_2039 >> 2);\n        int _2056 = (_1999 + 2) + (int(fa_light_texel(param_3)[_2039 & 3]) * 7);\n        int param_4 = _2056 + 6;\n        float4 _2061 = fa_light_texel(param_4);\n        if (((int(_2061.w + 0.5f) >> _2022) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2056;\n        float4 _2076 = fa_light_texel(param_5);\n        int param_6 = _2056 + 1;\n        float4 _2081 = fa_light_texel(param_6);\n        int param_7 = _2056 + 2;\n        float4 _2086 = fa_light_texel(param_7);\n        float3 _2089 = _2076.xyz;\n        float _2094 = dot(_2089, world_pos) + _2076.w;\n        float3 _2096 = _2081.xyz;\n        float _2101 = dot(_2096, world_pos) + _2081.w;\n        float3 _2103 = _2086.xyz;\n        float _2108 = dot(_2103, world_pos) + _2086.w;\n        bool _2113 = abs(_2094) > 0.5f;\n        bool _2121;\n        if (!_2113)\n        {\n            _2121 = abs(_2101) > 0.5f;\n        }\n        else\n        {\n            _2121 = _2113;\n        }\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2108) > 0.5f;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        if (_2129)\n        {\n            continue;\n        }\n        float _2144 = clamp(dot(geo_normal, normalize(_2103)) * _2061.z, 0.0f, 1.0f);\n        if (_2144 <= 0.0f)\n        {\n            continue;\n        }\n        float _2164 = (clamp((0.5f - abs(_2108)) * 10.0f, 0.0f, 1.0f) * _2144) * _2061.x;\n        float2 _2172 = float2(_2094 + 0.5f, 0.5f - _2101);\n        float2 _2182 = float2(dot(_2089, _1978), dot(_2096, _1978));\n        float2 _2192 = float2(dot(_2089, _1981), dot(_2096, _1981));\n        int param_8 = _2056 + 5;\n        float4 _2197 = fa_light_texel(param_8);\n        int param_9 = _2056 + 3;\n        float4 _2202 = fa_light_texel(param_9);\n        int param_10 = _2056 + 4;\n        float4 _2207 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2197.xyz;\n        bool _2217 = _2202.z > _2202.x;\n        if (_2217)\n        {\n            float4 param_11 = _2202;\n            float2 param_12 = _2172;\n            float2 param_13 = _2006;\n            float2 param_14 = _2182;\n            float2 param_15 = _2192;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2016 > 0.5f) && (_2016 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2243 = fa_dc_to_linear(param_16);\n                float4 _11346 = tx;\n                _11346.x = _2243.x;\n                _11346.y = _2243.y;\n                _11346.z = _2243.z;\n                tx = _11346;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2164 * tex_a) * _2197.w, 0.0f, 1.0f).xxx);\n        if (_2207.z > _2207.x)\n        {\n            float4 param_17 = _2207;\n            float2 param_18 = _2172;\n            float2 param_19 = _2006;\n            float2 param_20 = _2182;\n            float2 param_21 = _2192;\n            float4 _2287 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2016 > 1.5f)\n            {\n                float3 param_22 = _2287.xyz;\n                float3 _2297 = fa_dc_to_srgb(param_22);\n                _2291 = _2297;\n            }\n            else\n            {\n                _2291 = _2287.xyz;\n            }\n            float3 _2306 = (_2291 * 2.0f) - 1.0f.xxx;\n            float2 _2311 = _2306.xy * _2061.y;\n            float3 _2333 = (normalize(_2089) * _2311.x) + (normalize(_2096) * _2311.y);\n            float3 _2336 = normalize(normal);\n            normal = normalize(lerp(_2336, normalize((_2336 * max(_2306.z, 0.0500000007450580596923828125f)) + (_2333 - (_2336 * dot(_2336, _2333)))), clamp(_2164 * (_2217 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8761 = ix < org.x;\n    bool _8770;\n    if (!_8761)\n    {\n        _8770 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8770 = _8761;\n    }\n    bool _8778;\n    if (!_8770)\n    {\n        _8778 = iz < org.y;\n    }\n    else\n    {\n        _8778 = _8770;\n    }\n    bool _8787;\n    if (!_8778)\n    {\n        _8787 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8787 = _8778;\n    }\n    if (_8787)\n    {\n        return 0.0f;\n    }\n    int _8797 = ((ix & 31) * 32) + (iz & 31);\n    int _8802 = base + (_8797 >> 2);\n    float4 _8813 = fa_light_tex.Load(int3(int2(_8802 & 1023, _8802 >> 10), 0));\n    int _8816 = _8797 & 3;\n    float _8820;\n    if (_8816 == 0)\n    {\n        _8820 = _8813.x;\n    }\n    else\n    {\n        float _8828;\n        if (_8816 == 1)\n        {\n            _8828 = _8813.y;\n        }\n        else\n        {\n            float _8836;\n            if (_8816 == 2)\n            {\n                _8836 = _8813.z;\n            }\n            else\n            {\n                _8836 = _8813.w;\n            }\n            _8828 = _8836;\n        }\n        _8820 = _8828;\n    }\n    return float(y < (_8820 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_675_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8866 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8871 = _8866.xz - 0.5f.xx;\n    float2 _8874 = floor(_8871);\n    float2 _8878 = _8871 - _8874;\n    int _8882 = int(_8874.x);\n    int _8886 = int(_8874.y);\n    int _8890 = int(_675_fa_weather3.x);\n    int2 _8898 = int2(int(_675_fa_weather3.y), int(_675_fa_weather3.z));\n    int param = _8882;\n    int param_1 = _8886;\n    float _8906 = _8866.y;\n    float param_2 = _8906;\n    int param_3 = _8890;\n    int2 param_4 = _8898;\n    int _8914 = _8882 + 1;\n    int param_5 = _8914;\n    int param_6 = _8886;\n    float param_7 = _8906;\n    int param_8 = _8890;\n    int2 param_9 = _8898;\n    int _8928 = _8886 + 1;\n    int param_10 = _8882;\n    int param_11 = _8928;\n    float param_12 = _8906;\n    int param_13 = _8890;\n    int2 param_14 = _8898;\n    int param_15 = _8914;\n    int param_16 = _8928;\n    float param_17 = _8906;\n    int param_18 = _8890;\n    int2 param_19 = _8898;\n    float _8958 = _8878.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8958), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8958), _8878.y));\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8599 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8609 = _8599 + dot(_8599, _8599.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8609.x + _8609.y) * _8609.z);\n}\n\nfloat fa_vnoise(float2 p)\n{\n    float2 _8623 = floor(p);\n    float2 _8626 = frac(p);\n    float2 _8634 = (_8626 * _8626) * (3.0f.xx - (_8626 * 2.0f));\n    float2 param = _8623;\n    float2 param_1 = _8623 + float2(1.0f, 0.0f);\n    float _8643 = _8634.x;\n    float2 param_2 = _8623 + float2(0.0f, 1.0f);\n    float2 param_3 = _8623 + 1.0f.xx;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8643), lerp(fa_hash21(param_2), fa_hash21(param_3), _8643), _8634.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain)\n{\n    float2 _8663 = xz * 3.0f;\n    float2 _8666 = floor(_8663);\n    float2 param = _8666 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8684 = frac(_8663) - 0.5f.xx;\n    float2 param_1 = _8666 + 3.0f.xx;\n    float2 param_2 = _8666 + 29.0f.xx;\n    float2 _8702 = _8684 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8666 + 17.0f.xx;\n    float _8714 = frac((_675_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8717 = length(_8702);\n    float _8722 = _8717 - (_8714 * 0.3499999940395355224609375f);\n    return (_8702 / max(_8717, 9.9999997473787516355514526367188e-05f).xx) * (sin(_8722 * 70.0f) * (((1.0f - _8714) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8722)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8684.x), abs(_8684.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8974 = clamp(_675_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8974;\n    float _8978 = clamp(_675_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8978;\n    float _8982 = clamp(_675_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8982;\n    if (((_8974 <= 0.0f) && (_8978 <= 0.0f)) && (_8982 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8998 = 1.0f - fa_shelter(param);\n    float _9000 = wet;\n    float _9001 = _9000 * _8998;\n    wet = _9001;\n    float _9003 = snow;\n    float _9004 = _9003 * _8998;\n    snow = _9004;\n    float _9006 = pud;\n    float _9007 = _9006 * _8998;\n    pud = _9007;\n    if (((_9001 <= 0.0f) && (_9004 <= 0.0f)) && (_9007 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9022 = s.normal;\n    float _9026 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9022).y);\n    float _9029 = s.metallic;\n    float _9031 = 1.0f - clamp(_9029, 0.0f, 1.0f);\n    float _9035 = 1.0f - _9026;\n    float _9036 = wet * _9035;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9036) * _9031));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9036);\n    float _9059 = (0.300000011920928955078125f * _9036) * _9031;\n    if (_9059 > s.clearcoat)\n    {\n        s.clearcoat = _9059;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9072;\n    if (pud > 0.0f)\n    {\n        _9072 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9072 = 0.0f;\n    }\n    if (_9072 > 0.0f)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625f;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float _9118 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1) * 0.64999997615814208984375f) + (fa_vnoise(param_2) * 0.3499999940395355224609375f))) * _9072) * _9035;\n        if (_9118 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9118.xxx);\n            float _9133 = clamp(_675_fa_weather2.x, 0.0f, 1.0f);\n            if (_9133 > 0.0f)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _9133;\n                float2 _9143 = fa_ripples(param_3, param_4);\n                n += (float3(_9143.x, 0.0f, _9143.y) * _9118);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9118));\n            s.metallic *= (1.0f - _9118);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9118);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9118);\n            s.clearcoat = max(s.clearcoat, _9118);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_675_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9026 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9035;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9026);\n    s.clearcoat *= _9035;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8112_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_675_fa_gi.w != 0.0f)\n    {\n        float _685 = fa_dither_noise();\n        bool _688;\n        if (_675_fa_gi.w > 0.0f)\n        {\n            _688 = _685 >= _675_fa_gi.w;\n        }\n        else\n        {\n            _688 = _685 < (-_675_fa_gi.w);\n        }\n        if (_688)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4942 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4950 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4953 = int(_4942);\n    int _4956 = int(_4950);\n    float _4966 = _4950 - float(_4956);\n    int _5021 = (_4953 * 9) + _4956;\n    int _5041 = ((_4953 + 1) * 9) + _4956;\n    return lerp(lerp(_5017[_5021], _5017[_5021 + 1], _4966), lerp(_5017[_5041], _5017[_5041 + 1], _4966), _4942 - float(_4953));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11155 = false;\n    float _11156 = 1.0f;\n    float _11157 = 1.0f;\n    float _11158 = 1.0f;\n    float _11159 = 0.0f;\n    float _11160 = 0.0f;\n    float _11161 = 0.0f;\n    float _11162 = 0.0f;\n    float _11164 = 1.0f;\n    bool _11165 = false;\n    float3 _11166 = 0.0f.xxx;\n    float _11167 = 1.0f;\n    float _11168 = 1.0f;\n    float _11169 = 1.0f;\n    float _11170 = 0.0f;\n    float _11171 = 0.0f;\n    float3 _11172 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11173 = float3(0.0f, 0.0f, 1.0f);\n    float _11174 = 1.0f;\n    float _11175 = 1.0f;\n    bool _11176 = false;\n    float _11177 = 0.0f;\n    float3 _11178 = float3(1.0f, 0.0f, 0.0f);\n    float _11179 = 0.0f;\n    float _11180 = 0.0f;\n    float3 _11181 = 1.0f.xxx;\n    float _11182 = 0.0f;\n    float _5101 = clamp(s.specular, 0.0f, 1.0f);\n    float _5105 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5110 = (_5101 != 1.0f) || (_5105 != 1.5f);\n    bool _5119;\n    if (!_5110)\n    {\n        _5119 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5119 = _5110;\n    }\n    if (_5119)\n    {\n        float _5127 = (_5105 - 1.0f) / (_5105 + 1.0f);\n        f0 = lerp(min((_5127 * _5127).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5101, s.albedo, metallic.xxx);\n        _11156 = lerp(_5101, 1.0f, metallic);\n        _11155 = true;\n    }\n    float _5154 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5154 > 0.0f)\n    {\n        float _5162 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11159 = _5154;\n        _11160 = _5162;\n        float _5169 = _5162 * _5162;\n        _11161 = _5169;\n        _11162 = _5169 * _5169;\n        float _5181 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11164 = _5181;\n        _11157 = 1.0f - (_5154 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5181, 0.0f, 1.0f), 5.0f))));\n        _11155 = true;\n    }\n    float3 _5200 = max(s.sheen_color, 0.0f.xxx);\n    float _5209 = max(_5200.x, max(_5200.y, _5200.z));\n    if (_5209 > 0.0f)\n    {\n        float _5217 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11165 = true;\n        _11166 = _5200;\n        _11167 = _5217;\n        _11168 = _5217 * _5217;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5217;\n        float _5234 = fa_sheen_albedo(param, param_1);\n        _11170 = _5234;\n        _11169 = 1.0f - min(_5209 * _5234, 1.0f);\n        _11155 = true;\n    }\n    _11158 = _11157 * _11169;\n    float _5253 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5253 != 0.0f)\n    {\n        float3 _5268 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5268;\n        if (dot(_5268, _5268) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5280 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5280.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5280.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5280.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5284 = t;\n        float3 _5285 = normalize(_5284);\n        t = _5285;\n        float3 _5310 = normalize((_5285 * cos(s.anisotropy_rotation)) + ((cross(n, _5285) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11172 = _5310;\n        _11173 = cross(n, _5310);\n        float _5320 = roughness * roughness;\n        float _5326 = lerp(_5320, 1.0f, _5253 * _5253);\n        bool _5328 = _5253 > 0.0f;\n        _11174 = _5328 ? _5326 : _5320;\n        _11175 = _5328 ? _5320 : _5326;\n        _11171 = _5253;\n        _11155 = true;\n    }\n    float _5345 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5345 > 0.0f)\n    {\n        float3 _5360 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5360;\n        if (dot(_5360, _5360) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5371 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5371.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5371.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5371.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5375 = t_1;\n        float3 _5376 = normalize(_5375);\n        t_1 = _5376;\n        float3 _5385 = cross(n, _5376) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11178 = normalize((t_1 * s.hair_flow.x) + (_5385 * s.hair_flow.y));\n        }\n        else\n        {\n            _11178 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5385 * sin(s.anisotropy_rotation)));\n        }\n        _11176 = true;\n        _11177 = _5345;\n        _11179 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11180 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11181 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11182 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5345;\n        _11155 = true;\n    }\n    FaLayers _11211 = { _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, i.world_normal, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182 };\n    return _11211;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4156_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4156_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_675_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4097 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4097;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_675_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4753 = (1.0f - _675_fa_rpa_tile.w) - _675_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4758 = _675_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4753 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4758)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _675_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4753;\n            }\n        }\n        else\n        {\n            amb = _675_fa_ambient.xyz * _4753;\n        }\n    }\n    bool _4809 = _675_fa_rpa_tile.w > 0.0f;\n    if (_4809)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _675_fa_rpa_tile.xy;\n            float param_4 = _675_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _675_fa_rpa_tile.w);\n        }\n    }\n    bool _4840 = _675_fa_rpb_tile.w > 0.0f;\n    if (_4840)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _675_fa_rpb_tile.xy;\n            float param_7 = _675_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _675_fa_rpb_tile.w);\n        }\n    }\n    if ((_4758 || _4809) || _4840)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4117 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4120 = _4117.x;\n    float _4122 = _4117.z;\n    float2 e = float2(_4120, _4122);\n    if (_4117.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4122)) * ((_4120 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4120)) * ((_4122 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9232 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9237 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9242 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9247 = fa_light_texel(param_3);\n    bool _9250 = _9247.z < 0.5f;\n    bool _9258;\n    if (!_9250)\n    {\n        _9258 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9258 = _9250;\n    }\n    if (_9258)\n    {\n        return 0.0f.xxx;\n    }\n    float _9265 = max(_9232.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9268 = _9237.xyz;\n    float3 _9272 = _9232.xyz;\n    float3 _9276 = (fa_world_pos - _9272) / _9265.xxx;\n    float3 _9285 = min(_9276 + 0.5f.xxx, (_9268 - 0.5f.xxx) - _9276);\n    float _9294 = min(_9285.x, min(_9285.y, _9285.z));\n    if (!(_9294 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9309 = _9268 - 1.0f.xxx;\n    float3 _9310 = clamp(_9276, 0.0f.xxx, _9309);\n    float3 _9318 = min(floor(_9310), max(_9268 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9322 = _9310 - _9318;\n    float3 _9333 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9265));\n    int _9338 = int(_9242.y + 0.5f);\n    float _9343 = 0.3257350027561187744140625f * n.y;\n    float _9347 = 0.3257350027561187744140625f * n.z;\n    float _9351 = 0.3257350027561187744140625f * n.x;\n    float _9358 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9365 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9374 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9381 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9394 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9401 = 8 + int(_9247.w);\n    float _9428;\n    float _9441;\n    float _9455;\n    for (int k = 0; k < _9401; k++)\n    {\n        float _9414 = float(k & 1);\n        float _9418 = float((k >> 1) & 1);\n        float _9422 = float((k >> 2) & 1);\n        if (_9414 > 0.5f)\n        {\n            _9428 = _9322.x;\n        }\n        else\n        {\n            _9428 = 1.0f - _9322.x;\n        }\n        if (_9418 > 0.5f)\n        {\n            _9441 = _9322.y;\n        }\n        else\n        {\n            _9441 = 1.0f - _9322.y;\n        }\n        if (_9422 > 0.5f)\n        {\n            _9455 = _9322.z;\n        }\n        else\n        {\n            _9455 = 1.0f - _9322.z;\n        }\n        float _9465 = (_9428 * _9441) * _9455;\n        if (!(_9465 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9478 = min(_9318 + float3(_9414, _9418, _9422), _9309);\n        int _9498 = int(((_9242.x + _9478.x) + (_9237.x * (_9478.y + (_9237.y * _9478.z)))) + 0.5f);\n        float2 _9513 = float2(float(_9498 % _9338) * 10.0f, 1024.0f + (float(_9498 / _9338) * 11.0f));\n        float2 param_4 = _9513 + float2(9.5f, 10.5f);\n        float4 _9521 = fa_gi_fetch(param_4);\n        bool _9524 = _9521.y < 0.5f;\n        bool _9533;\n        if (!_9524)\n        {\n            _9533 = _9521.x > _9247.y;\n        }\n        else\n        {\n            _9533 = _9524;\n        }\n        if (_9533)\n        {\n            continue;\n        }\n        float3 _9545 = _9333 - (_9272 + (_9478 * _9265));\n        float _9548 = length(_9545);\n        float3 _9554 = _9545 / max(_9548, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9564 = max(9.9999997473787516355514526367188e-05f, (dot(-_9554, n) + 1.0f) * 0.5f);\n        float w = _9465 * (_9564 * _9564);\n        float3 param_5 = _9554;\n        float2 param_6 = (_9513 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9583 = fa_gi_fetch(param_6);\n        float _9590 = _9548 / max(_9242.z, 9.9999997473787516355514526367188e-05f);\n        float _9593 = _9583.x;\n        if (_9590 > _9593)\n        {\n            float _9606 = max(_9583.y - (_9593 * _9593), 0.0f);\n            float _9611 = _9590 - _9593;\n            float _9620 = _9606 / max(_9606 + (_9611 * _9611), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9620 * _9620) * _9620);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9513 + float2(0.5f, 10.5f);\n        float2 param_8 = _9513 + float2(1.5f, 10.5f);\n        float2 param_9 = _9513 + float2(2.5f, 10.5f);\n        float2 param_10 = _9513 + float2(3.5f, 10.5f);\n        float2 param_11 = _9513 + float2(4.5f, 10.5f);\n        float2 param_12 = _9513 + float2(5.5f, 10.5f);\n        float2 param_13 = _9513 + float2(6.5f, 10.5f);\n        float2 param_14 = _9513 + float2(7.5f, 10.5f);\n        float2 param_15 = _9513 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9343)) + (fa_gi_fetch(param_9).xyz * _9347)) + (fa_gi_fetch(param_10).xyz * _9351)) + (fa_gi_fetch(param_11).xyz * _9358)) + (fa_gi_fetch(param_12).xyz * _9365)) + (fa_gi_fetch(param_13).xyz * _9374)) + (fa_gi_fetch(param_14).xyz * _9381)) + (fa_gi_fetch(param_15).xyz * _9394)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9294 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9743;\n    if (_675_fa_gi.z > 0.5f)\n    {\n        _9743 = _9247.x;\n    }\n    else\n    {\n        _9743 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9242.w * _9743);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9767 = normalize(_675_fa_camera_pos.xyz - fa_world_pos);\n    int _9772 = int(_675_fa_gi.x + 0.5f);\n    int _9777 = int(_675_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9777) && (k < 8); k++)\n    {\n        int param = _9772 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9767;\n        float3 _9802 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9807 = param_3 * left;\n        acc += (_9802 * _9807);\n        left -= _9807;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_675_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9836 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9836;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_675_fa_gi_px.x > 0.5f)\n    {\n        float4 _9878 = float4(fa_world_pos, 1.0f);\n        float2 _9897 = float2(dot(_675_fa_ct_vpx, _9878), dot(_675_fa_ct_vpy, _9878)) / max(dot(_675_fa_ct_vpw, _9878), 9.9999997473787516355514526367188e-05f).xx;\n        float _9906;\n        if (_675_fa_ct_a.y > 0.5f)\n        {\n            _9906 = (_9897.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9906 = 0.5f - (_9897.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9897.x * 0.5f) + 0.5f, _9906) * _675_fa_ct_a.zw), int2(0, 0), int2(_675_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_675_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _675_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_675_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_675_fa_cl_info.x) + int(_675_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_675_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6916;\n    if (fa_lm.z > 0.5f)\n    {\n        _6916 = 0.0f;\n    }\n    else\n    {\n        _6916 = 1.0f - clamp(_675_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6927 = _6916 < 1.0f;\n    bool _6933;\n    if (_6927)\n    {\n        int param = li;\n        _6933 = fa_light_baked(param);\n    }\n    else\n    {\n        _6933 = _6927;\n    }\n    return _6933 ? _6916 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _819_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _819_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _938 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _951 = (c - (ru * hx)) - p;\n        float3 _957 = ru * (2.0f * hx);\n        float _963 = max(dot(_957, _957), 9.9999999392252902907785028219223e-09f);\n        float _967 = dot(_951, _957);\n        float t = clamp((-_967) / _963, 0.0f, 1.0f);\n        if (_938)\n        {\n            float _982 = dot(r, _957);\n            float _988 = _963 - (_982 * _982);\n            if (abs(_988) > (9.9999997473787516355514526367188e-06f * _963))\n            {\n                t = clamp(((dot(r, _951) * _982) - _967) / _988, 0.0f, 1.0f);\n            }\n        }\n        return (p + _951) + (_957 * t);\n    }\n    float3 q = p;\n    float _1020 = dot(r, axis);\n    bool _1028;\n    if (_938)\n    {\n        _1028 = abs(_1020) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1028 = _938;\n    }\n    if (_1028)\n    {\n        float _1038 = dot(c - p, axis) / _1020;\n        if (_1038 > 0.0f)\n        {\n            q = p + (r * _1038);\n        }\n    }\n    float3 _1051 = q - c;\n    float2 xy = float2(dot(_1051, ru), dot(_1051, uu));\n    if (shape > 0.5f)\n    {\n        float _1066 = length(xy);\n        if (_1066 > hx)\n        {\n            xy *= (hx / _1066);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _705 = abs(d);\n    float _707 = _705.x;\n    float _709 = _705.y;\n    bool _710 = _707 >= _709;\n    bool _718;\n    if (_710)\n    {\n        _718 = _707 >= _705.z;\n    }\n    else\n    {\n        _718 = _710;\n    }\n    int _719;\n    if (_718)\n    {\n        _719 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _733;\n        if (_709 >= _705.z)\n        {\n            _733 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _733 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _719 = _733;\n    }\n    return _719;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _858 = dot(d, right);\n    float _862 = dot(d, up);\n    float _873;\n    if (((_858 * _858) + (_862 * _862)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _873 = atan2(_862, _858) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _873 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_873 - floor(_873)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1104 = fa_light_base(param);\n    bool _1108 = _675_fa_ambient.w > 4.5f;\n    int param_1 = _1104;\n    float4 _1112 = fa_light_texel(param_1);\n    int param_2 = _1104 + 1;\n    float4 _1117 = fa_light_texel(param_2);\n    float _1120 = _1117.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1132 = _1108 && (_1120 > 2.5f);\n    fa_light_is_area = _1132;\n    bool _1134 = _1120 < 0.5f;\n    float3 l;\n    if (_1134)\n    {\n        l = normalize(_1112.xyz);\n        if (_1108)\n        {\n            int param_3 = _1104 + 6;\n            float4 _1148 = fa_light_texel(param_3);\n            if (_1148.z > 0.5f)\n            {\n                int param_4 = _1104 + 4;\n                float4 _1158 = fa_light_texel(param_4);\n                int param_5 = _1104 + 5;\n                float4 _1163 = fa_light_texel(param_5);\n                float2 param_6 = _1148.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1158.xyz) * _1158.w, (-dot(world_pos, _1163.xyz)) * _1163.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1193 = _1112.xyz;\n        float3 _1195 = _1193 - world_pos;\n        float3 to_light = _1195;\n        float _1198 = length(_1195);\n        float reach = _1198;\n        bool front = true;\n        if (_1132)\n        {\n            int param_8 = _1104 + 7;\n            reach = max(_1198 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1104 + 4;\n            float4 _1222 = fa_light_texel(param_9);\n            int param_10 = _1104 + 5;\n            float4 _1227 = fa_light_texel(param_10);\n            int param_11 = _1104 + 6;\n            float4 _1232 = fa_light_texel(param_11);\n            float _1233 = _1232.w;\n            int param_12 = _1104 + 2;\n            float3 _1240 = normalize(fa_light_texel(param_12).xyz);\n            bool _1242 = _1233 > 1.5f;\n            bool _1250;\n            if (!_1242)\n            {\n                _1250 = dot(_1240, to_light) < 0.0f;\n            }\n            else\n            {\n                _1250 = _1242;\n            }\n            front = _1250;\n            float3 r = 0.0f.xxx;\n            float3 _1259 = _675_fa_camera_pos.xyz - world_pos;\n            bool _1263 = dot(n, n) > 0.5f;\n            bool _1271;\n            if (_1263)\n            {\n                _1271 = dot(_1259, _1259) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1271 = _1263;\n            }\n            if (_1271)\n            {\n                r = reflect(-normalize(_1259), normalize(n));\n            }\n            float3 param_13 = _1193;\n            float3 param_14 = _1240;\n            float3 param_15 = _1222.xyz;\n            float3 param_16 = _1227.xyz;\n            float param_17 = _1222.w;\n            float param_18 = _1227.w;\n            float param_19 = _1233;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1307 = length(to_light);\n        dist = _1307;\n        l = to_light / max(_1307, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1321 = reach / max(_1112.w, 0.001000000047497451305389404296875f);\n        float _1327 = clamp(1.0f - (_1321 * _1321), 0.0f, 1.0f);\n        float _1329;\n        if (front)\n        {\n            _1329 = _1327 * _1327;\n        }\n        else\n        {\n            _1329 = 0.0f;\n        }\n        atten = _1329;\n        bool _1340 = _1120 < 2.5f;\n        if ((_1120 > 1.5f) && _1340)\n        {\n            int param_22 = _1104 + 2;\n            float4 _1348 = fa_light_texel(param_22);\n            float _1358 = _1348.w;\n            int param_23 = _1104 + 3;\n            float4 _1363 = fa_light_texel(param_23);\n            float _1364 = _1363.x;\n            float cos_inner = _1364;\n            if (_1364 > 1.5f)\n            {\n                cos_inner = lerp(_1358, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1358, cos_inner, dot(-l, normalize(_1348.xyz)));\n        }\n        if (_1108 && (_1120 < 1.5f))\n        {\n            int param_24 = _1104 + 6;\n            float4 _1388 = fa_light_texel(param_24);\n            if (_1388.z > 0.5f)\n            {\n                float3 _1396 = -to_light;\n                int param_25 = _1104 + 4;\n                int param_26 = _1104 + 5;\n                float3 _1410 = fa_light_texel(param_25).xyz;\n                float3 _1414 = fa_light_texel(param_26).xyz;\n                float3 _1423 = float3(dot(_1396, _1410), dot(_1396, _1414), dot(_1396, cross(_1410, _1414)));\n                float3 param_27 = _1423;\n                int _1427 = fa_cube_face(param_27);\n                int param_28 = _1427;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1454 = float2(dot(_1423, cross(param_29, param_30)), dot(_1423, param_30)) / max(dot(_1423, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1458 = _1427 / 3;\n                float2 param_31 = _1388.xy + (float2(float(_1427 - (_1458 * 3)), float(_1458)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1454.x), 0.5f - (0.5f * _1454.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1104 + 7;\n            float4 _1488 = fa_light_texel(param_33);\n            if (_1488.z > 0.5f)\n            {\n                int param_34 = _1104 + 2;\n                int param_35 = _1104 + 4;\n                int param_36 = _1104 + 5;\n                float2 param_37 = _1488.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1108 && _1340)\n            {\n                int param_42 = _1104 + 6;\n                float4 _1535 = fa_light_texel(param_42);\n                int param_43 = _1104 + 7;\n                float4 _1540 = fa_light_texel(param_43);\n                bool _1543 = _1535.z > 0.5f;\n                bool _1550;\n                if (!_1543)\n                {\n                    _1550 = _1540.z > 0.5f;\n                }\n                else\n                {\n                    _1550 = _1543;\n                }\n                if (_1550)\n                {\n                    int param_44 = _1104 + 2;\n                    float4 _1557 = fa_light_texel(param_44);\n                    float3 _1561 = normalize(_1557.xyz);\n                    int param_45 = _1104 + 4;\n                    float4 _1566 = fa_light_texel(param_45);\n                    int param_46 = _1104 + 5;\n                    float4 _1571 = fa_light_texel(param_46);\n                    if (_1543)\n                    {\n                        float3 _1579 = -to_light;\n                        float _1586 = _1557.w;\n                        float _1602 = 0.5f / max(dot(_1579, _1561) * (sqrt(max(1.0f - (_1586 * _1586), 0.0f)) / max(_1586, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1535.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1579, _1566.xyz) * _1602), 0.5f - (dot(_1579, _1571.xyz) * _1602));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1540.z > 0.5f)\n                    {\n                        float2 param_49 = _1540.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1561;\n                        float3 param_52 = _1566.xyz;\n                        float3 param_53 = _1571.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11143 = _1117.xyz * atten;\n    if (_1108)\n    {\n        _11143 *= fa_light_tint;\n    }\n    int _1671;\n    if (_1134)\n    {\n        _1671 = 0;\n    }\n    else\n    {\n        _1671 = ((_1120 > 1.5f) && (_1120 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11154 = { l, _11143, atten, 1.0f, dist, _1671 };\n    return _11154;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2397;\n    if (i == 0)\n    {\n        _2397 = _2407_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2413;\n        if (i == 1)\n        {\n            _2413 = _2407_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2421;\n            if (i == 2)\n            {\n                _2421 = _2407_fa_shadow_split.z;\n            }\n            else\n            {\n                _2421 = _2407_fa_shadow_split.w;\n            }\n            _2413 = _2421;\n        }\n        _2397 = _2413;\n    }\n    return _2397;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2454 = fa_shadow_depth(param, param_1);\n    float _2458;\n    if (conv.x < 0.5f)\n    {\n        _2458 = _2454;\n    }\n    else\n    {\n        _2458 = (conv.y * conv.z) / (conv.z - (_2454 * (conv.z - conv.y)));\n    }\n    return _2458;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2504 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2510 = float2(cos(_2504), sin(_2504));\n    float2 dir = _2510;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2519;\n        if (k < 0.0f)\n        {\n            _2519 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2519 = k;\n        }\n        float _2538 = clamp((_2519 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2557 = sqrt((float(i) + 0.5f) * 0.0625f) * _2538;\n            float2 param_3 = uv + (dir * (_2407_fa_shadow_bias.zw * _2557));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2571 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2571 < (zr - (_2557 * plane)))\n            {\n                sum += _2571;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2599 = sum / cnt;\n        float _2609;\n        if (k < 0.0f)\n        {\n            _2609 = (-k) / max(_2599, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2609 = k;\n        }\n        radius = clamp(((max(zr - _2599, 0.0f) * unit) * _2609) / texel_m, 1.5f, 16.0f);\n        dir = _2510;\n    }\n    float lit = 0.0f;\n    int _2635 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2635; i_1++)\n    {\n        float _2654 = sqrt((float(i_1) + 0.5f) / float(_2635)) * radius;\n        float2 param_7 = uv + (dir * (_2407_fa_shadow_bias.zw * _2654));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2654 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2635);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2700 = max(_2407_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2705 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2711 = sqrt(1.0f - (_2705 * _2705));\n    float _2719 = min(_2711 / max(_2705, 0.20000000298023223876953125f), 4.0f);\n    float _2724;\n    if (_2407_fa_shadow_bias.y > 0.0f)\n    {\n        _2724 = _2407_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2724 = 1.5f * _2407_fa_shadow_info[ci].x;\n    }\n    float4 _2749 = mul(float4(world + (n * (_2724 * _2711)), 1.0f), _2407_fa_shadow_mat[ci]);\n    float _2756 = _2749.x;\n    bool _2759 = _2756 < _2407_fa_shadow_rect[ci].x;\n    bool _2768;\n    if (!_2759)\n    {\n        _2768 = _2756 > _2407_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2768 = _2759;\n    }\n    bool _2777;\n    if (!_2768)\n    {\n        _2777 = _2749.y < _2407_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2777 = _2768;\n    }\n    bool _2786;\n    if (!_2777)\n    {\n        _2786 = _2749.y > _2407_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2786 = _2777;\n    }\n    bool _2793;\n    if (!_2786)\n    {\n        _2793 = _2749.z > 1.0f;\n    }\n    else\n    {\n        _2793 = _2786;\n    }\n    if (_2793)\n    {\n        return -1.0f;\n    }\n    float _2801;\n    if (_2407_fa_shadow_bias.x > 0.0f)\n    {\n        _2801 = _2407_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2801 = 1.5f * _2407_fa_shadow_info[ci].x;\n    }\n    float2 param = _2749.xy;\n    float4 param_1 = _2407_fa_shadow_rect[ci];\n    float param_2 = _2749.z - ((_2801 * (1.0f + (0.5f * _2719))) / _2700);\n    float param_3 = _2407_fa_shadow_info[ci].x;\n    float param_4 = _2700;\n    float param_5 = _2700 * 0.25f;\n    float param_6 = ((_2407_fa_shadow_info[ci].x * min(_2719, 3.0f)) * 0.5f) / _2700;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2407_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2407_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_675_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3179 = int(_2407_fa_shadow_cfg.x + 0.5f);\n    if (_3179 < 1)\n    {\n        return 1.0f;\n    }\n    float _3194 = dot(world - _2407_fa_shadow_eye.xyz, _2407_fa_shadow_fwd.xyz);\n    int param = _3179 - 1;\n    if (_3194 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3206 = _3179 > 1;\n    bool _3213;\n    if (_3206)\n    {\n        _3213 = _3194 > _2407_fa_shadow_split.x;\n    }\n    else\n    {\n        _3213 = _3206;\n    }\n    if (_3213)\n    {\n        ci = 1;\n    }\n    bool _3217 = _3179 > 2;\n    bool _3224;\n    if (_3217)\n    {\n        _3224 = _3194 > _2407_fa_shadow_split.y;\n    }\n    else\n    {\n        _3224 = _3217;\n    }\n    if (_3224)\n    {\n        ci = 2;\n    }\n    bool _3228 = _3179 > 3;\n    bool _3235;\n    if (_3228)\n    {\n        _3235 = _3194 > _2407_fa_shadow_split.z;\n    }\n    else\n    {\n        _3235 = _3228;\n    }\n    if (_3235)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3246 = min(_3179, 4);\n    float _3287;\n    for (int c = ci; c < _3246; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3266 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3266;\n            break;\n        }\n        if (_3266 < 0.0f)\n        {\n            continue;\n        }\n        s = _3266;\n        ci = c;\n        if (_2407_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3287 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3287 = _2407_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3306 = _2407_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3287, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3194 - (fa_shadow_split_at(param_7) - _3306)) / _3306, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3338;\n        if ((ci + 1) < _3179)\n        {\n            _3338 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3338 = 1.0f;\n        }\n        s = lerp(s, _3338, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3446 = _675_fa_ct_b.y > 0.5f;\n    bool _3452;\n    if (_3446)\n    {\n        _3452 = _675_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3452 = _3446;\n    }\n    if (_3452)\n    {\n        float _3466 = dot(_675_fa_ct_fwd.xyz, fa_world_pos) + _675_fa_ct_fwd.w;\n        float4 _3474 = float4(fa_world_pos, 1.0f);\n        float _3480 = dot(_675_fa_ct_vpw, _3474);\n        if (_3480 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3499 = float2(dot(_675_fa_ct_vpx, _3474), dot(_675_fa_ct_vpy, _3474)) / _3480.xx;\n            float _3504 = (_3499.x * 0.5f) + 0.5f;\n            float _3508;\n            if (_675_fa_ct_a.y > 0.5f)\n            {\n                _3508 = (_3499.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3508 = 0.5f - (_3499.y * 0.5f);\n            }\n            bool _3524 = _3504 >= 0.0f;\n            bool _3530;\n            if (_3524)\n            {\n                _3530 = _3504 < 1.0f;\n            }\n            else\n            {\n                _3530 = _3524;\n            }\n            bool _3536;\n            if (_3530)\n            {\n                _3536 = _3508 >= 0.0f;\n            }\n            else\n            {\n                _3536 = _3530;\n            }\n            bool _3542;\n            if (_3536)\n            {\n                _3542 = _3508 < 1.0f;\n            }\n            else\n            {\n                _3542 = _3536;\n            }\n            if (_3542)\n            {\n                float4 _3567 = fa_screen_tex.Load(int3(clamp(int2(float2(_3504, _3508) * _675_fa_ct_a.zw), int2(0, 0), int2(_675_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3570 = _3567.w > 0.5f;\n                bool _3586;\n                if (_3570)\n                {\n                    _3586 = abs(_3466 - _3567.x) <= (((0.00200000009499490261077880859375f * _3466) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3586 = _3570;\n                }\n                if (_3586)\n                {\n                    rt_hit = true;\n                    rt_vis = _3567.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3593 = !rt_hit;\n    bool _3600;\n    if (!_3593)\n    {\n        _3600 = _675_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3600 = _3593;\n    }\n    if (_3600)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3616;\n        if (_675_fa_ct_b.z > 0.5f)\n        {\n            _3616 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3616 = rt_vis;\n        }\n        return _3616;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3639 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3642 = _3639.w > 0.5f;\n    bool _3652;\n    if (_3642)\n    {\n        _3652 = abs(d - _3639.x) <= tol;\n    }\n    else\n    {\n        _3652 = _3642;\n    }\n    if (_3652)\n    {\n        best = min(best, mod(floor(_3639.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2859 = _675_fa_pbr.z < 0.5f;\n    bool _2866;\n    if (!_2859)\n    {\n        _2866 = _2407_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2866 = _2859;\n    }\n    if (_2866)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2407_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2879 = fa_light_texel(param);\n    float _2880 = _2879.x;\n    if (_2880 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2889 = int(_2880 + 0.5f);\n    int param_1 = _2889;\n    float4 _2893 = fa_light_texel(param_1);\n    int param_2 = _2889 + 1;\n    float4 _2898 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2901 = _2893.y;\n    if (_2901 > 0.0f)\n    {\n        float _2918 = 1.0f - smoothstep(0.75f * _2901, _2901, length(world - _2407_fa_shadow_eye.xyz));\n        fade = _2918;\n        if (_2918 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2893.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2942 = (_2889 + 2) + (face * 6);\n    int param_4 = _2942;\n    int param_5 = _2942 + 1;\n    int param_6 = _2942 + 3;\n    float4 _2956 = fa_light_texel(param_6);\n    int param_7 = _2942 + 4;\n    float4 _2961 = fa_light_texel(param_7);\n    int param_8 = _2942 + 5;\n    float4 _2966 = fa_light_texel(param_8);\n    float _2978 = _2966.x * max(dot(_2956, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2983 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3006 = clamp(dot(n, _2956.xyz), -1.0f, 1.0f);\n    float _3025 = min(sqrt(1.0f - (_3006 * _3006)) / max(abs(dot(n, world - lpos)) / max(dot(_2956, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3028 = _2898.y;\n    float _3030;\n    if (_3028 > 0.0f)\n    {\n        _3030 = _3028;\n    }\n    else\n    {\n        _3030 = 1.5f * _2978;\n    }\n    float4 _3050 = float4(world + (n * (_3030 * sqrt(1.0f - (_2983 * _2983)))), 1.0f);\n    float _3054 = dot(_2956, _3050);\n    float _3057 = _2966.y;\n    if (_3054 < _3057)\n    {\n        return 1.0f;\n    }\n    float2 _3072 = float2(dot(fa_light_texel(param_4), _3050), dot(fa_light_texel(param_5), _3050)) / _3054.xx;\n    float _3074 = _3072.x;\n    bool _3077 = _3074 < _2961.x;\n    bool _3086;\n    if (!_3077)\n    {\n        _3086 = _3074 > _2961.z;\n    }\n    else\n    {\n        _3086 = _3077;\n    }\n    bool _3095;\n    if (!_3086)\n    {\n        _3095 = _3072.y < _2961.y;\n    }\n    else\n    {\n        _3095 = _3086;\n    }\n    bool _3104;\n    if (!_3095)\n    {\n        _3104 = _3072.y > _2961.w;\n    }\n    else\n    {\n        _3104 = _3095;\n    }\n    if (_3104)\n    {\n        return 1.0f;\n    }\n    float _3110 = _2898.x;\n    float _3112;\n    if (_3110 > 0.0f)\n    {\n        _3112 = _3110;\n    }\n    else\n    {\n        _3112 = 1.5f * _2978;\n    }\n    float2 param_9 = _3072;\n    float4 param_10 = _2961;\n    float param_11 = _3054 - (_3112 * (1.0f + (0.5f * _3025)));\n    float param_12 = _2978;\n    float param_13 = 1.0f;\n    float param_14 = _2966.z * 0.25f;\n    float param_15 = (_2978 * min(_3025, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3057, _2966.z);\n    int param_17 = int(_2893.z + 0.5f);\n    float param_18 = _2893.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3672 = _675_fa_ct_b.w > 0.5f;\n    bool _3678;\n    if (_3672)\n    {\n        _3678 = _675_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3678 = _3672;\n    }\n    bool _3684;\n    if (_3678)\n    {\n        _3684 = _2407_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3684 = _3678;\n    }\n    if (_3684)\n    {\n        int param = (int(_2407_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3696 = fa_light_texel(param);\n        float _3697 = _3696.z;\n        if (_3697 > 0.5f)\n        {\n            traced = true;\n            float _3710 = dot(_675_fa_ct_fwd.xyz, world) + _675_fa_ct_fwd.w;\n            float _3716 = ((0.00200000009499490261077880859375f * _3710) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3722 = float4(world, 1.0f);\n            float _3727 = dot(_675_fa_ct_vpw, _3722);\n            if (_3727 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3744 = float2(dot(_675_fa_ct_vpx, _3722), dot(_675_fa_ct_vpy, _3722)) / _3727.xx;\n                float _3749 = (_3744.x * 0.5f) + 0.5f;\n                float _3753;\n                if (_675_fa_ct_a.y > 0.5f)\n                {\n                    _3753 = (_3744.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3753 = 0.5f - (_3744.y * 0.5f);\n                }\n                bool _3769 = _3749 >= 0.0f;\n                bool _3775;\n                if (_3769)\n                {\n                    _3775 = _3749 < 1.0f;\n                }\n                else\n                {\n                    _3775 = _3769;\n                }\n                bool _3781;\n                if (_3775)\n                {\n                    _3781 = _3753 >= 0.0f;\n                }\n                else\n                {\n                    _3781 = _3775;\n                }\n                bool _3787;\n                if (_3781)\n                {\n                    _3787 = _3753 < 1.0f;\n                }\n                else\n                {\n                    _3787 = _3781;\n                }\n                if (_3787)\n                {\n                    int2 _3794 = int2(_675_fa_ct_a.zw);\n                    int2 _3805 = clamp(int2(float2(_3749, _3753) * _675_fa_ct_a.zw), int2(0, 0), _3794 - int2(1, 1));\n                    float _3809;\n                    if (_3697 < 1.5f)\n                    {\n                        _3809 = 1.0f;\n                    }\n                    else\n                    {\n                        _3809 = (_3697 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3824 = fa_screen_tex.Load(int3(_3805, 0));\n                    bool _3827 = _3824.w > 0.5f;\n                    bool _3837;\n                    if (_3827)\n                    {\n                        _3837 = abs(_3710 - _3824.x) <= _3716;\n                    }\n                    else\n                    {\n                        _3837 = _3827;\n                    }\n                    if (_3837)\n                    {\n                        best = mod(floor(_3824.z / _3809), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3805 + int2(-1, -1);\n                        int2 param_2 = _3794;\n                        float param_3 = _3710;\n                        float param_4 = _3716;\n                        float param_5 = _3809;\n                        float param_6 = best;\n                        float _3863 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3863;\n                        int2 param_7 = _3805 + int2(0, -1);\n                        int2 param_8 = _3794;\n                        float param_9 = _3710;\n                        float param_10 = _3716;\n                        float param_11 = _3809;\n                        float param_12 = _3863;\n                        float _3878 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3878;\n                        int2 param_13 = _3805 + int2(1, -1);\n                        int2 param_14 = _3794;\n                        float param_15 = _3710;\n                        float param_16 = _3716;\n                        float param_17 = _3809;\n                        float param_18 = _3878;\n                        float _3893 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3893;\n                        int2 param_19 = _3805 + int2(-1, 0);\n                        int2 param_20 = _3794;\n                        float param_21 = _3710;\n                        float param_22 = _3716;\n                        float param_23 = _3809;\n                        float param_24 = _3893;\n                        float _3908 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3908;\n                        int2 param_25 = _3805 + int2(1, 0);\n                        int2 param_26 = _3794;\n                        float param_27 = _3710;\n                        float param_28 = _3716;\n                        float param_29 = _3809;\n                        float param_30 = _3908;\n                        float _3923 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3923;\n                        int2 param_31 = _3805 + int2(-1, 1);\n                        int2 param_32 = _3794;\n                        float param_33 = _3710;\n                        float param_34 = _3716;\n                        float param_35 = _3809;\n                        float param_36 = _3923;\n                        float _3938 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3938;\n                        int2 param_37 = _3805 + int2(0, 1);\n                        int2 param_38 = _3794;\n                        float param_39 = _3710;\n                        float param_40 = _3716;\n                        float param_41 = _3809;\n                        float param_42 = _3938;\n                        float _3953 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3953;\n                        int2 param_43 = _3805 + int2(1, 1);\n                        int2 param_44 = _3794;\n                        float param_45 = _3710;\n                        float param_46 = _3716;\n                        float param_47 = _3809;\n                        float param_48 = _3953;\n                        float _3968 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3968;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3971 = !traced;\n    bool _3978;\n    if (!_3971)\n    {\n        _3978 = _675_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3978 = _3971;\n    }\n    if (_3978)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6130 = _675_fa_ct_a.x < 0.5f;\n    bool _6137;\n    if (!_6130)\n    {\n        _6137 = _2407_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6137 = _6130;\n    }\n    if (_6137)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2407_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6150 = fa_light_texel(param);\n    float _6151 = _6150.y;\n    float len = _6151;\n    if (_6151 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6163 = length(world - _675_fa_camera_pos.xyz);\n    float _6172 = 1.0f - smoothstep(0.5f * _675_fa_ct_b.x, _675_fa_ct_b.x, _6163);\n    if (_6172 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6178 = len;\n    float _6181 = min(_6178, 0.89999997615814208984375f * dist);\n    len = _6181;\n    float _6186 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6163);\n    float _6191 = _6186 + (0.5f * _6181);\n    float3 _6197 = world + (gn * _6186);\n    float _6199 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6260;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6214 = (float(k) + _6199) * 0.083333335816860198974609375f;\n        float3 _6222 = _6197 + (l * (_6214 * len));\n        float4 _6228 = float4(_6222, 1.0f);\n        float _6233 = dot(_675_fa_ct_vpw, _6228);\n        if (_6233 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6251 = float2(dot(_675_fa_ct_vpx, _6228), dot(_675_fa_ct_vpy, _6228)) / _6233.xx;\n        float _6255 = _6251.x * 0.5f;\n        float _6256 = _6255 + 0.5f;\n        if (_675_fa_ct_a.y > 0.5f)\n        {\n            _6260 = (_6251.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6260 = 0.5f - (_6251.y * 0.5f);\n        }\n        bool _6276 = _6256 < 0.0f;\n        bool _6283;\n        if (!_6276)\n        {\n            _6283 = _6256 >= 1.0f;\n        }\n        else\n        {\n            _6283 = _6276;\n        }\n        bool _6290;\n        if (!_6283)\n        {\n            _6290 = _6260 < 0.0f;\n        }\n        else\n        {\n            _6290 = _6283;\n        }\n        bool _6297;\n        if (!_6290)\n        {\n            _6297 = _6260 >= 1.0f;\n        }\n        else\n        {\n            _6297 = _6290;\n        }\n        if (_6297)\n        {\n            break;\n        }\n        float4 _6321 = fa_screen_tex.Load(int3(clamp(int2(float2(_6256, _6260) * _675_fa_ct_a.zw), int2(0, 0), int2(_675_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6321.w < 0.5f)\n        {\n            continue;\n        }\n        float _6339 = (dot(_675_fa_ct_fwd.xyz, _6222) + _675_fa_ct_fwd.w) - _6321.x;\n        if ((_6339 > _6186) && (_6339 < _6191))\n        {\n            occ = max(occ, (1.0f - (_6214 * _6214)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6256, 0.5f - _6255), min(_6260, 1.0f - _6260))));\n        }\n    }\n    return 1.0f - (occ * _6172);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7001 = fa_baked_keep(param);\n    if (_7001 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11224 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11224;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7027 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11226 = _7027.color;\n    float _11227 = _7027.attenuation;\n    float _11228 = _7027.shadow;\n    bool _7030 = _7027.type == 0;\n    if (_7030 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7027.direction;\n        float _7041 = fa_shadow_factor(param_5, param_6);\n        _11228 = _7041;\n        _11226 *= _7041;\n    }\n    else\n    {\n        bool _7052 = _7027.type != 0;\n        bool _7058;\n        if (_7052)\n        {\n            _7058 = _11227 > 0.0f;\n        }\n        else\n        {\n            _7058 = _7052;\n        }\n        if (_7058)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7027.direction;\n            float _7077 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11228 = _7077;\n            _11226 *= _7077;\n        }\n    }\n    bool _7087 = _675_fa_ct_a.x > 0.5f;\n    bool _7093;\n    if (_7087)\n    {\n        _7093 = _11227 > 0.0f;\n    }\n    else\n    {\n        _7093 = _7087;\n    }\n    if (_7093)\n    {\n        float _7100;\n        if (_7030)\n        {\n            _7100 = 1000000000.0f;\n        }\n        else\n        {\n            _7100 = _7027._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7027.direction;\n        float param_18 = _7100;\n        float _7118 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11228 *= _7118;\n        _11226 *= _7118;\n    }\n    float _7131 = _11227;\n    float _7132 = _7131 * _7001;\n    _11227 = _7132;\n    float3 _7136 = _11226;\n    float3 _7137 = _7136 * _7001;\n    _11226 = _7137;\n    LightSample _11243 = { _7027.direction, _7137, _7132, _11228, _7027._distance, _7027.type };\n    return _11243;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7171 = v - (n * dot(v, n));\n    float3 t = _7171;\n    float _7175 = dot(_7171, _7171);\n    float l2 = _7175;\n    if (_7175 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7185;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7185 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7185 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7185;\n        l2 = dot(_7185, _7185);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7572;\n    if ((j == 0) || (j == 7))\n    {\n        _7572 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7582;\n        if ((j == 3) || (j == 4))\n        {\n            _7582 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7582 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7572 = _7582;\n    }\n    float _7603;\n    if ((j == 1) || (j == 2))\n    {\n        _7603 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7612;\n        if ((j == 5) || (j == 6))\n        {\n            _7612 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7612 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7603 = _7612;\n    }\n    return (pc + (ex * _7572)) + (ey * _7603);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7220 = dot(a, a);\n    float _7224 = dot(b, b);\n    if ((_7220 < 1.0000000195414813782625560981111e-24f) || (_7224 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7238 = a * rsqrt(_7220);\n    float3 _7243 = b * rsqrt(_7224);\n    float _7247 = dot(_7238, _7243);\n    float _7250 = abs(_7247);\n    float g = (((((((((((0.0416471660137176513671875f * _7250) - 0.1924748718738555908203125f) * _7250) + 0.4179156124591827392578125f) * _7250) - 0.616057217121124267578125f) * _7250) + 0.777722418308258056640625f) * _7250) - 0.999542415142059326171875f) * _7250) + 1.570791721343994140625f;\n    if (_7247 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7247 * _7247), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7238, _7243) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7307 = a.z > 0.0f;\n    bool _7311 = b.z > 0.0f;\n    if (_7307 && _7311)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7307 != _7311)\n        {\n            float3 _7346 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7346.z = 0.0f;\n            if (_7307)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7346;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7346;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7346;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7346;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7395 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7421 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7447 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7473 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7395;\n    float3 param_1 = _7421;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7421;\n    float3 param_7 = _7447;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7447;\n    float3 param_13 = _7473;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7473;\n    float3 param_19 = _7395;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7641 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7659;\n    for (int k = 0; k < (2 * _7641); k++)\n    {\n        bool _7656 = k >= _7641;\n        if (_7656)\n        {\n            _7659 = k - _7641;\n        }\n        else\n        {\n            _7659 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7641 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7705 = 2 * _7659;\n            int param_4 = _7705 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7705 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7705 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7742 = _7656.xxxx;\n        float4 param_16 = float4(_7742.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7742.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7742.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7742.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7753 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7656)\n        {\n            float2 _11496 = sum;\n            _11496.y = _11496.y + _7753;\n            sum = _11496;\n        }\n        else\n        {\n            float2 _11499 = sum;\n            _11499.x = _11499.x + _7753;\n            sum = _11499;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7777 = fa_light_base(param);\n    int param_1 = _7777;\n    int param_2 = _7777 + 1;\n    int param_3 = _7777 + 2;\n    int param_4 = _7777 + 4;\n    float4 _7799 = fa_light_texel(param_4);\n    int param_5 = _7777 + 5;\n    float4 _7804 = fa_light_texel(param_5);\n    int param_6 = _7777 + 6;\n    float4 _7809 = fa_light_texel(param_6);\n    float _7810 = _7809.w;\n    float3 _7815 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7817 = _7810 < 1.5f;\n    bool _7824;\n    if (_7817)\n    {\n        _7824 = dot(normalize(fa_light_texel(param_3).xyz), _7815) >= 0.0f;\n    }\n    else\n    {\n        _7824 = _7817;\n    }\n    if (_7824)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7833 = (_7810 > 0.5f) && _7817;\n    float _7837 = _7833 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7840 = _7799.xyz;\n    float _7842 = _7799.w;\n    float3 _7848 = _7804.xyz;\n    float _7850 = _7804.w;\n    float3 up = _7848 * (_7850 * _7837);\n    float _7856;\n    if (_7833)\n    {\n        _7856 = (3.1415927410125732421875f * _7842) * _7842;\n    }\n    else\n    {\n        _7856 = (4.0f * _7842) * _7850;\n    }\n    if (_7810 > 1.5f)\n    {\n        float3 _7882 = cross(_7840, -_7815);\n        float3 perp = _7882;\n        float _7886 = dot(_7882, _7882);\n        float3 _7889;\n        if (_7886 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7889 = perp * rsqrt(_7886);\n        }\n        else\n        {\n            _7889 = _7848;\n        }\n        perp = _7889;\n        up = _7889 * _7850;\n    }\n    float _7910 = max(_7856, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7920 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7920;\n    float3 param_10 = n;\n    float3 param_11 = _7815;\n    float3 param_12 = _7920;\n    float3 param_13 = n;\n    float3 param_14 = _7840 * (_7842 * _7837);\n    float3 param_15 = _7920;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7951 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7951;\n    float2 param_21 = _7951 + float2(64.0f, 0.0f);\n    float4 _7961 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7810;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7973 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7973.x) + (((f0 * _7961.x) + ((f90.xxx - f0) * _7961.y)) * _7973.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7815, _7815)) + _7910) / _7910) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5741 = 1.0f / alpha;\n    return ((2.0f + _5741) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5741)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5776 = max(dot(L.nc, l), 0.0f);\n    float _5782 = max(dot(L.nc, h), 0.0f);\n    float _5791 = ((_5782 * _5782) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5791) * _5791)) * (0.5f / max(lerp((2.0f * _5776) * L.coat_ndv, _5776 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5776)) * _5776;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8010;\n    if (L.sheen_on)\n    {\n        _8010 = L.sheen_scale;\n    }\n    else\n    {\n        _8010 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8010);\n    float3 _8023 = normalize(l + v);\n    int param = li;\n    float3 _8034 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8043 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8023), 0.0f);\n        float param_3 = _8043;\n        float param_4 = ndv;\n        result += ((L.sheen * _8034) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8043)) * _8043) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8023;\n        float param_8 = max(dot(v, _8023), 0.0f);\n        result += (_8034 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5644 = tdh / at;\n    float _5648 = bdh / ab;\n    float _5660 = ((_5644 * _5644) + (_5648 * _5648)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5660) * _5660);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5844 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5848 = max(_5844 * 0.25f, 1.0f);\n    float _5870 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5874 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5870) * pow(sqrt(max(1.0f - (_5870 * _5870), 0.0f)), _5844)) * (_5844 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5874) * pow(sqrt(max(1.0f - (_5874 * _5874), 0.0f)), _5848)) * (_5848 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5921 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5934 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6000 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6000) * _6000);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5934 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5921);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5934;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5934 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5921, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5921));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4906 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4909 = _4906.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4909 * _4909, exp2((-9.27999973297119140625f) * ndv)) * _4909) + _4906.y)) + _4906.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4337 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4344 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4351 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4357 = dot(bx.xyz, d);\n    float _4361 = dot(by.xyz, d);\n    float _4365 = dot(bz.xyz, d);\n    float _4371;\n    if (_4357 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4371 = (1.0f - _4337) / _4357;\n    }\n    else\n    {\n        float _4385;\n        if (_4357 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4385 = ((-1.0f) - _4337) / _4357;\n        }\n        else\n        {\n            _4385 = 1000000015047466219876688855040.0f;\n        }\n        _4371 = _4385;\n    }\n    float tx = _4371;\n    float _4402;\n    if (_4361 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4402 = (1.0f - _4344) / _4361;\n    }\n    else\n    {\n        float _4415;\n        if (_4361 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4415 = ((-1.0f) - _4344) / _4361;\n        }\n        else\n        {\n            _4415 = 1000000015047466219876688855040.0f;\n        }\n        _4402 = _4415;\n    }\n    float ty = _4402;\n    float _4431;\n    if (_4365 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4431 = (1.0f - _4351) / _4365;\n    }\n    else\n    {\n        float _4444;\n        if (_4365 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4444 = ((-1.0f) - _4351) / _4365;\n        }\n        else\n        {\n            _4444 = 1000000015047466219876688855040.0f;\n        }\n        _4431 = _4444;\n    }\n    float _4456 = tx;\n    float _4459 = (_4456 > 0.0f) ? _4456 : 1000000015047466219876688855040.0f;\n    tx = _4459;\n    float _4460 = ty;\n    float _4463 = (_4460 > 0.0f) ? _4460 : 1000000015047466219876688855040.0f;\n    ty = _4463;\n    float _4473 = min(_4459, min(_4463, (_4431 > 0.0f) ? _4431 : 1000000015047466219876688855040.0f));\n    if (_4473 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4489 = (fa_world_pos + (d * _4473)) - posw.xyz;\n    float3 _4494;\n    if (dot(_4489, _4489) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4494 = normalize(_4489);\n    }\n    else\n    {\n        _4494 = d;\n    }\n    return _4494;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4169;\n    if (lv == 0)\n    {\n        _4169 = 0.0f;\n    }\n    else\n    {\n        _4169 = res + 2.0f;\n    }\n    float _4179;\n    if (lv == 0)\n    {\n        _4179 = 0.0f;\n    }\n    else\n    {\n        _4179 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4169, _4179)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4225;\n    if (res > 64.5f)\n    {\n        _4225 = 5.0f;\n    }\n    else\n    {\n        _4225 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4240 = clamp(rough, 0.0f, 1.0f) * (_4225 - 1.0f);\n    int _4247 = int(min(floor(_4240), _4225 - 2.0f));\n    float _4252 = _4240 - float(_4247);\n    float3 param = d;\n    float2 _4256 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4247;\n    float2 param_4 = _4256;\n    float3 _4266 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4252 < 0.00200000009499490261077880859375f)\n    {\n        return _4266;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4247 + 1;\n    float2 param_8 = _4256;\n    return lerp(_4266, fa_probe_level(param_5, param_6, param_7, param_8), _4252.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4520 = (1.0f - _675_fa_rpa_tile.w) - _675_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4524 = _4520 > 0.0005000000237487256526947021484375f;\n    bool _4531;\n    if (_4524)\n    {\n        _4531 = _675_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4531 = _4524;\n    }\n    if (_4531)\n    {\n        float _4537 = rough * rough;\n        float _4568 = 0.60000002384185791015625f * _4537;\n        outc = lerp(lerp(_675_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_675_fa_env_horizon.xyz, _675_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4537)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4568, 0.0500000007450580596923828125f + _4568, d.y).xxx), ((_675_fa_env_sky.xyz + _675_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4537 * 0.60000002384185791015625f).xxx) * _4520;\n    }\n    float4 _4632;\n    float4 _4653;\n    float4 _4667;\n    float4 _4681;\n    float4 _4695;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _675_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4520;\n        bool _4622;\n        if (_4524)\n        {\n            _4622 = _675_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4622 = _4524;\n        }\n        bool run = _4622;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4632 = _675_fa_rpa_tile;\n            }\n            else\n            {\n                _4632 = _675_fa_rpb_tile;\n            }\n            origin = _4632.xy;\n            res = _4632.z;\n            wgt = _4632.w;\n            run = _4632.w > 0.0f;\n            if (t == 1)\n            {\n                _4653 = _675_fa_rpa_pos;\n            }\n            else\n            {\n                _4653 = _675_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4667 = _675_fa_rpa_bx;\n            }\n            else\n            {\n                _4667 = _675_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4681 = _675_fa_rpa_by;\n            }\n            else\n            {\n                _4681 = _675_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4695 = _675_fa_rpa_bz;\n            }\n            else\n            {\n                _4695 = _675_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4653;\n                float4 param_2 = _4667;\n                float4 param_3 = _4681;\n                float4 param_4 = _4695;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5464 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5464, _5464) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5464), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5492;\n            if (L.aniso >= 0.0f)\n            {\n                _5492 = L.b;\n            }\n            else\n            {\n                _5492 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5492, v), _5492), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5523 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5523.x) + (L.f90.xxx * _5523.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5593 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5593.x) + _5593.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_675_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_675_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6443 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6447 = fa_xm_origin(param_1);\n    float2 _6453 = (uv * _6443) - 0.5f.xx;\n    float2 _6456 = frac(_6453);\n    float2 _6459 = floor(_6453);\n    float2 param_2 = _6443;\n    float2 param_3 = _6447;\n    float2 param_4 = _6459;\n    float2 param_5 = _6443;\n    float2 param_6 = _6447;\n    float2 param_7 = _6459 + float2(1.0f, 0.0f);\n    float2 param_8 = _6443;\n    float2 param_9 = _6447;\n    float2 param_10 = _6459 + float2(0.0f, 1.0f);\n    float2 param_11 = _6443;\n    float2 param_12 = _6447;\n    float2 param_13 = _6459 + 1.0f.xx;\n    float3 _6501 = _6456.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6501), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6501), _6456.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6520 = max(_675_fa_tr_b.w - 1.0f, 0.0f);\n    float _6524 = clamp(lod, 0.0f, _6520);\n    int _6528 = int(floor(_6524));\n    int param = _6528;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6538 = float(_6528);\n    float _6539 = _6524 - _6538;\n    bool _6541 = _6539 > 0.001000000047497451305389404296875f;\n    bool _6548;\n    if (_6541)\n    {\n        _6548 = _6538 < _6520;\n    }\n    else\n    {\n        _6548 = _6541;\n    }\n    if (_6548)\n    {\n        int param_2 = _6528 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6539.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6574 = fa_env_brdf(param, param_1);\n    float3 _6598 = ((1.0f.xxx - clamp((f0 * _6574.x) + (f90.xxx * _6574.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6598;\n    float _6604 = max(s.thickness, 0.0f);\n    bool _6609 = _6604 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6609)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6604);\n    }\n    bool _6634 = _675_fa_tr_a.w > 1.5f;\n    bool _6640;\n    if (_6634)\n    {\n        _6640 = _675_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6640 = _6634;\n    }\n    bool _6647;\n    if (!_6640)\n    {\n        _6647 = _675_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6647 = _6640;\n    }\n    if (_6647)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6662 = float4(fa_world_pos, 1.0f);\n    float _6667 = dot(_675_fa_ct_vpw, _6662);\n    float2 uv0 = 0.5f.xx;\n    if (_6667 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6685 = float2(dot(_675_fa_ct_vpx, _6662), dot(_675_fa_ct_vpy, _6662)) / _6667.xx;\n        float _6693;\n        if (_675_fa_ct_a.y > 0.5f)\n        {\n            _6693 = (_6685.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6693 = 0.5f - (_6685.y * 0.5f);\n        }\n        uv0 = float2((_6685.x * 0.5f) + 0.5f, _6693);\n    }\n    if (_675_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6714 = fa_xm_size(param_2);\n        float2 _6722 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6714);\n        if (fa_screen_tex.Load(int3(int2(_6722), 0)).w > 0.5f)\n        {\n            int _6742 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6765 = abs(dx) > _6742;\n                    bool _6773;\n                    if (!_6765)\n                    {\n                        _6773 = abs(dy) > _6742;\n                    }\n                    else\n                    {\n                        _6773 = _6765;\n                    }\n                    if (_6773)\n                    {\n                        continue;\n                    }\n                    float4 _6794 = fa_screen_tex.Load(int3(int2(clamp(_6722 + float2(float(dx), float(dy)), 0.0f.xx, _6714 - 1.0f.xx)), 0));\n                    if (_6794.w > 0.5f)\n                    {\n                        acc += _6794.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6598 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6609)\n    {\n        float4 _6842 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6604), 1.0f);\n        float _6847 = dot(_675_fa_ct_vpw, _6842);\n        uv = 0.5f.xx;\n        if (_6847 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6864 = float2(dot(_675_fa_ct_vpx, _6842), dot(_675_fa_ct_vpy, _6842)) / _6847.xx;\n            float _6872;\n            if (_675_fa_ct_a.y > 0.5f)\n            {\n                _6872 = (_6864.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6872 = 0.5f - (_6864.y * 0.5f);\n            }\n            uv = float2((_6864.x * 0.5f) + 0.5f, _6872);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_675_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2407_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3366 = int(_2407_fa_shadow_cfg.x + 0.5f);\n    float _3376 = dot(world - _2407_fa_shadow_eye.xyz, _2407_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3381 = _3366 > 0;\n    bool _3390;\n    if (_3381)\n    {\n        int param = _3366 - 1;\n        _3390 = _3376 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3390 = _3381;\n    }\n    if (_3390)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3396 = _3366 > 1;\n        bool _3403;\n        if (_3396)\n        {\n            _3403 = _3376 > _2407_fa_shadow_split.x;\n        }\n        else\n        {\n            _3403 = _3396;\n        }\n        if (_3403)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3409 = _3366 > 2;\n        bool _3416;\n        if (_3409)\n        {\n            _3416 = _3376 > _2407_fa_shadow_split.y;\n        }\n        else\n        {\n            _3416 = _3409;\n        }\n        if (_3416)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3422 = _3366 > 3;\n        bool _3429;\n        if (_3422)\n        {\n            _3429 = _3376 > _2407_fa_shadow_split.z;\n        }\n        else\n        {\n            _3429 = _3422;\n        }\n        if (_3429)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8190 = int2(frag) & int2(3, 3);\n    int _8193 = _8190.x;\n    int _8196 = _8190.y;\n    int _8197 = _8196 & 1;\n    int _8210 = _8196 >> 1;\n    return (float((4 * ((2 * ((_8193 & 1) ^ _8197)) + _8197)) + ((2 * ((_8193 >> 1) ^ _8210)) + _8210)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8233 = _675_fa_retro.z > 0.5f;\n    if (_8233)\n    {\n        float3 param = c;\n        float3 _8238 = fa_linear_to_srgb(param);\n        c = _8238;\n    }\n    float _8243 = exp2(_675_fa_retro.x) - 1.0f;\n    float _8248;\n    if (_675_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8248 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8248 = 0.5f;\n    }\n    c = floor((c * _8243) + _8248.xxx) / _8243.xxx;\n    if (_8233)\n    {\n        float3 param_2 = c;\n        float3 _8274 = fa_srgb_to_linear(param_2);\n        c = _8274;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10747 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10747 = -_10747;\n    }\n    float2 param = fa_uv;\n    float2 _10011 = fa_retro_uv(param);\n    float3 _10021 = normalize(_675_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10760 = { fa_world_pos, _10747, fa_world_tangent, _10011, fa_vertex_color, _10021, gl_FrontFacing };\n    SurfaceInput param_2 = _10760;\n    Surface _10029 = fa_standard_surface(param_2);\n    float3 _10778 = _10029.albedo;\n    float _10779 = _10029.alpha;\n    float3 _10780 = _10029.normal;\n    float _10781 = _10029.metallic;\n    float _10782 = _10029.roughness;\n    float _10783 = _10029.occlusion;\n    float3 _10784 = _10029.emission;\n    float _10785 = _10029.clearcoat;\n    float _10786 = _10029.clearcoat_roughness;\n    float3 _10787 = _10029.sheen_color;\n    float _10788 = _10029.sheen_roughness;\n    float _10789 = _10029.anisotropy;\n    float _10790 = _10029.anisotropy_rotation;\n    float _10791 = _10029.specular;\n    float _10792 = _10029.ior;\n    float3 _10793 = _10029.specular_color;\n    float _10794 = _10029.transmission;\n    float _10795 = _10029.thickness;\n    float3 _10796 = _10029.attenuation_color;\n    float _10797 = _10029.attenuation_distance;\n    float _10798 = _10029.hair;\n    float _10799 = _10029.hair_shift;\n    float _10800 = _10029.hair_secondary_shift;\n    float3 _10801 = _10029.hair_secondary_color;\n    float _10802 = _10029.hair_wrap;\n    float2 _10803 = _10029.hair_flow;\n    SurfaceInput _10768 = { fa_world_pos, _10747, fa_world_tangent, _10011, fa_vertex_color, _10021, gl_FrontFacing };\n    SurfaceInput param_3 = _10768;\n    Surface param_4 = _10029;\n    surface(param_3, param_4);\n    _10778 = param_4.albedo;\n    _10779 = param_4.alpha;\n    _10780 = param_4.normal;\n    _10781 = param_4.metallic;\n    _10782 = param_4.roughness;\n    _10783 = param_4.occlusion;\n    _10784 = param_4.emission;\n    _10785 = param_4.clearcoat;\n    _10786 = param_4.clearcoat_roughness;\n    _10787 = param_4.sheen_color;\n    _10788 = param_4.sheen_roughness;\n    _10789 = param_4.anisotropy;\n    _10790 = param_4.anisotropy_rotation;\n    _10791 = param_4.specular;\n    _10792 = param_4.ior;\n    _10793 = param_4.specular_color;\n    _10794 = param_4.transmission;\n    _10795 = param_4.thickness;\n    _10796 = param_4.attenuation_color;\n    _10797 = param_4.attenuation_distance;\n    _10798 = param_4.hair;\n    _10799 = param_4.hair_shift;\n    _10800 = param_4.hair_secondary_shift;\n    _10801 = param_4.hair_secondary_color;\n    _10802 = param_4.hair_wrap;\n    _10803 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10747;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10778 = param_7;\n    _10780 = param_8;\n    if (_675_fa_emissive.w < 0.5f)\n    {\n        Surface _10909 = { _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803 };\n        Surface param_9 = _10909;\n        float3 param_10 = _10747;\n        fa_apply_weather(param_9, param_10);\n        _10778 = param_9.albedo;\n        _10779 = param_9.alpha;\n        _10780 = param_9.normal;\n        _10781 = param_9.metallic;\n        _10782 = param_9.roughness;\n        _10783 = param_9.occlusion;\n        _10784 = param_9.emission;\n        _10785 = param_9.clearcoat;\n        _10786 = param_9.clearcoat_roughness;\n        _10787 = param_9.sheen_color;\n        _10788 = param_9.sheen_roughness;\n        _10789 = param_9.anisotropy;\n        _10790 = param_9.anisotropy_rotation;\n        _10791 = param_9.specular;\n        _10792 = param_9.ior;\n        _10793 = param_9.specular_color;\n        _10794 = param_9.transmission;\n        _10795 = param_9.thickness;\n        _10796 = param_9.attenuation_color;\n        _10797 = param_9.attenuation_distance;\n        _10798 = param_9.hair;\n        _10799 = param_9.hair_shift;\n        _10800 = param_9.hair_secondary_shift;\n        _10801 = param_9.hair_secondary_color;\n        _10802 = param_9.hair_wrap;\n        _10803 = param_9.hair_flow;\n    }\n    float param_11 = _10779;\n    float _10068 = fa_alpha_clip(param_11);\n    _10779 = _10068;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_675_fa_emissive.w > 0.5f)\n    {\n        result = _10778;\n    }\n    else\n    {\n        float3 _10087 = normalize(_10780);\n        float _10094 = clamp(_10781, 0.0f, 1.0f);\n        float _10098 = clamp(_10782, 0.0500000007450580596923828125f, 1.0f);\n        float _10102 = _10098 * _10098;\n        float _10106 = _10102 * _10102;\n        float _10111 = max(dot(_10087, _10021), 9.9999997473787516355514526367188e-05f);\n        float _10117 = 1.0f - _10094;\n        float _10118 = clamp(_10794, 0.0f, 1.0f) * _10117;\n        float3 _10127 = (_10778 * _10117) * (1.0f - _10118);\n        float3 _10134 = lerp(0.039999999105930328369140625f.xxx, _10778, _10094.xxx);\n        float3 f0 = _10134;\n        SurfaceInput _10776 = { fa_world_pos, _10747, fa_world_tangent, _10011, fa_vertex_color, _10021, gl_FrontFacing };\n        SurfaceInput param_12 = _10776;\n        Surface _10962 = { _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803 };\n        Surface param_13 = _10962;\n        float3 param_14 = _10087;\n        float3 param_15 = _10021;\n        float param_16 = _10094;\n        float param_17 = _10098;\n        float3 param_18 = _10134;\n        FaLayers _10150 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10087;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10127) * _10783;\n        if (_10150.on)\n        {\n            lit *= _10150.base_scale;\n        }\n        int _10172 = fa_cl_ndir + fa_cl_local;\n        float _10237;\n        for (int ln = 0; ln < _10172; ln++)\n        {\n            int param_20 = ln;\n            int _10185 = fa_cl_light(param_20);\n            int param_21 = _10185;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            int param_22 = _10185;\n            float3 param_23 = fa_world_pos;\n            float3 param_24 = _10747;\n            LightSample _10201 = fa_light_shadowed(param_22, param_23, param_24);\n            float _10209 = max(dot(_10087, _10201.direction), 0.0f);\n            float _10215 = _10201.attenuation * _10201.shadow;\n            float3 _10220 = normalize(_10201.direction + _10021);\n            float _10225 = max(dot(_10087, _10220), 0.0f);\n            float _10230 = max(dot(_10021, _10220), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10150.on)\n                {\n                    _10237 = _10150.f90;\n                }\n                else\n                {\n                    _10237 = 1.0f;\n                }\n                int param_25 = _10185;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _10087;\n                float3 param_28 = _10021;\n                float3 param_29 = _10127;\n                float3 param_30 = f0;\n                float param_31 = _10237;\n                float param_32 = _10098;\n                float param_33 = _10111;\n                float param_34 = _10215;\n                float3 area = fa_area_shade(param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, param_34);\n                if (_10150.on)\n                {\n                    FaLayers param_35 = _10150;\n                    float3 param_36 = area;\n                    int param_37 = _10185;\n                    float3 param_38 = _10087;\n                    float3 param_39 = _10021;\n                    float3 param_40 = _10201.direction;\n                    float param_41 = _10111;\n                    float param_42 = _10215;\n                    area = fa_area_layers(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10150.on)\n                {\n                    FaLayers param_43 = _10150;\n                    float3 param_44 = _10127;\n                    float3 param_45 = f0;\n                    float3 param_46 = _10087;\n                    float3 param_47 = _10021;\n                    float3 param_48 = _10201.direction;\n                    float3 param_49 = _10220;\n                    float param_50 = _10209;\n                    float param_51 = _10111;\n                    float param_52 = _10225;\n                    float param_53 = _10230;\n                    float param_54 = _10102;\n                    float param_55 = _10106;\n                    int param_56 = _10185;\n                    lit += (fa_layers_light(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55) * ((fa_light_rgb(param_56) * fa_light_tint) * _10215));\n                }\n                else\n                {\n                    float _10339 = ((_10225 * _10225) * (_10106 - 1.0f)) + 1.0f;\n                    int param_57 = _10185;\n                    lit += (((_10127 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10230, 5.0f))) * (((_10106 / ((3.1415927410125732421875f * _10339) * _10339)) * (0.5f / max(lerp((2.0f * _10209) * _10111, _10209 + _10111, _10102), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10209))) * (fa_light_rgb(param_57) * fa_light_tint)) * (_10209 * _10215));\n                }\n            }\n        }\n        FaLayers param_58 = _10150;\n        float3 param_59 = _10087;\n        float3 param_60 = _10021;\n        float3 param_61 = f0;\n        float param_62 = _10098;\n        float param_63 = _10783;\n        lit += fa_layers_ibl(param_58, param_59, param_60, param_61, param_62, param_63);\n        if (_10118 > 0.0f)\n        {\n            float _10418;\n            if (_10150.on)\n            {\n                _10418 = _10150.f90;\n            }\n            else\n            {\n                _10418 = 1.0f;\n            }\n            float _10426;\n            if (_10150.on)\n            {\n                _10426 = _10150.base_scale;\n            }\n            else\n            {\n                _10426 = 1.0f;\n            }\n            Surface _10989 = { _10778, _10779, _10780, _10781, _10782, _10783, _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803 };\n            Surface param_64 = _10989;\n            float3 param_65 = _10087;\n            float3 param_66 = _10021;\n            float param_67 = _10098;\n            float3 param_68 = f0;\n            float param_69 = _10418;\n            float param_70 = _10426;\n            float param_71 = _10118;\n            float param_72 = fa_tr_blend;\n            float3 _10450 = fa_transmitted(param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, param_72);\n            fa_tr_blend = param_72;\n            lit += _10450;\n        }\n        result = lit;\n    }\n    float3 _10457 = result;\n    float3 _10458 = _10457 + _10784;\n    result = _10458;\n    float3 param_73 = _10458;\n    float3 param_74 = fa_world_pos;\n    result = fa_shadow_debug(param_73, param_74);\n    bool _10467 = _675_fa_fog.w > 0.0f;\n    bool _10474;\n    if (!_10467)\n    {\n        _10474 = _675_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10474 = _10467;\n    }\n    if (_10474)\n    {\n        float3 _10483 = fa_world_pos - _675_fa_camera_pos.xyz;\n        float _10489 = dot(_10483, _675_fa_fog_c.xyz);\n        bool _10493 = _675_fa_fog_c.w > 0.5f;\n        float _10494;\n        if (_10493)\n        {\n            _10494 = _10489;\n        }\n        else\n        {\n            _10494 = length(_10483);\n        }\n        float _10506 = _10494 - _675_fa_fog_b.x;\n        if (_10506 > 0.0f)\n        {\n            float _10515 = _675_fa_fog.w * _10506;\n            float tau = _10515 * _10515;\n            if (_675_fa_fog_b.y > 0.0f)\n            {\n                float _10531;\n                if (_10493)\n                {\n                    _10531 = fa_world_pos.y - (_675_fa_fog_c.y * _10489);\n                }\n                else\n                {\n                    _10531 = _675_fa_camera_pos.y;\n                }\n                float _10552 = lerp(_10531, fa_world_pos.y, clamp(_675_fa_fog_b.x / _10494, 0.0f, 1.0f));\n                float _10556 = fa_world_pos.y - _10552;\n                float _10561 = _10552 - _675_fa_fog_b.z;\n                float _10566 = fa_world_pos.y - _675_fa_fog_b.z;\n                bool _10569 = _10561 <= 0.0f;\n                bool _10570 = !_10569;\n                bool _10576;\n                if (_10570)\n                {\n                    _10576 = _675_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10576 = _10569;\n                }\n                float _10577;\n                if (_10576)\n                {\n                    _10577 = _675_fa_fog_b.y;\n                }\n                else\n                {\n                    _10577 = _675_fa_fog_b.y * exp(-min(_675_fa_fog_b.w * _10561, 80.0f));\n                }\n                bool _10604;\n                if (_10570)\n                {\n                    _10604 = _675_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10604 = _10569;\n                }\n                float _10605;\n                if (_10604)\n                {\n                    _10605 = _675_fa_fog_b.y * _10561;\n                }\n                else\n                {\n                    _10605 = (_675_fa_fog_b.y * (1.0f - exp(-min(_675_fa_fog_b.w * _10561, 80.0f)))) / _675_fa_fog_b.w;\n                }\n                bool _10630 = _10566 <= 0.0f;\n                bool _10637;\n                if (!_10630)\n                {\n                    _10637 = _675_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10637 = _10630;\n                }\n                float _10638;\n                if (_10637)\n                {\n                    _10638 = _675_fa_fog_b.y * _10566;\n                }\n                else\n                {\n                    _10638 = (_675_fa_fog_b.y * (1.0f - exp(-min(_675_fa_fog_b.w * _10566, 80.0f)))) / _675_fa_fog_b.w;\n                }\n                float _10665;\n                if (abs(_10556) < 0.001000000047497451305389404296875f)\n                {\n                    _10665 = _10577;\n                }\n                else\n                {\n                    _10665 = (_10638 - _10605) / _10556;\n                }\n                tau += (_10506 * max(_10665, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_675_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10494 - _675_fa_retro_b.x) / max(_675_fa_retro_b.y - _675_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _675_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10718 = 1.0f - fa_tr_blend;\n        result /= _10718.xxx;\n        _10779 *= _10718;\n    }\n    if (_675_fa_retro.x > 0.0f)\n    {\n        float3 param_75 = result;\n        float3 _10735 = fa_retro_depth(param_75);\n        result = _10735;\n    }\n    fa_frag_color = float4(result, _10779);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2407",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8112",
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _82_fa_view_proj : packoffset(c0);\n    row_major float4x4 _82_fa_light_vp : packoffset(c4);\n    float4 _82_fa_uv_scale : packoffset(c8);\n    float4 _82_fa_time : packoffset(c9);\n    float4 _82_fa_lm_so : packoffset(c10);\n    float4 _82_fa_retro : packoffset(c11);\n    float4 _82_fa_weather : packoffset(c12);\n    float4 _82_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _331 = int(_328_fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexIndex >= _350)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + gl_VertexIndex) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _671 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _671;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _90 = _82_fa_retro.x > 0.0f;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0f;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82_fa_retro.x * _82_fa_retro.y, _82_fa_retro.x) * 0.5f;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / _115.xx) * _111) + 0.5f.xx) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _139;\n    if (_82_fa_retro.z > 0.5f)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _678 = _518.world_pos;\n    fa_world_pos = _678;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = mul(float4(_678, 1.0f), _82_fa_view_proj);\n    float4 _547 = fa_retro_snap(param_6);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _547;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2407",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8112",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _582 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _582;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _589 = _432.world_pos;\n    fa_world_pos = _589;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = mul(float4(_589, 1.0f), _69_fa_view_proj);\n    float4 _461 = fa_retro_snap(param_6);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _461;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_542, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2407",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8112",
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _88_fa_view_proj : packoffset(c0);\n    row_major float4x4 _88_fa_light_vp : packoffset(c4);\n    float4 _88_fa_uv_scale : packoffset(c8);\n    float4 _88_fa_time : packoffset(c9);\n    float4 _88_fa_lm_so : packoffset(c10);\n    float4 _88_fa_retro : packoffset(c11);\n    float4 _88_fa_weather : packoffset(c12);\n    float4 _88_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _328_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _456 = int(_328_fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (gl_VertexIndex >= _475)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + gl_VertexIndex) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_328_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _808 = { mul(float4(position, 1.0f), model).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _808;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _96 = _88_fa_retro.x > 0.0f;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0f;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88_fa_retro.x * _88_fa_retro.y, _88_fa_retro.x) * 0.5f;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / _121.xx) * _117) + 0.5f.xx) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _145;\n    if (_88_fa_retro.z > 0.5f)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _815 = _643.world_pos;\n    fa_world_pos = _815;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(float4(_815, 1.0f), _88_fa_view_proj);\n    float4 _672 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _672;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_773, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_675",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2407",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8112",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _606 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _606;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _613 = _362.world_pos;\n    float4 _373 = float4(_613, 1.0f);\n    fa_world_pos = _613;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = mul(_373, _75_fa_view_proj);\n    float4 _394 = fa_retro_snap(param_6);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_613 + mul(_454, fa_prev_model()).xyz) - mul(_454, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _157_fa_camera_pos : packoffset(c0);\n    float4 _157_fa_ambient : packoffset(c1);\n    float4 _157_fa_base_color : packoffset(c2);\n    float4 _157_fa_emissive : packoffset(c3);\n    float4 _157_fa_model_emissive : packoffset(c4);\n    float4 _157_fa_pbr : packoffset(c5);\n    float4 _157_fa_maps : packoffset(c6);\n    float4 _157_fa_fog : packoffset(c7);\n    float4 _157_fa_fog_b : packoffset(c8);\n    float4 _157_fa_fog_c : packoffset(c9);\n    float4 _157_fa_counts : packoffset(c10);\n    float4 _157_fa_env_sky : packoffset(c11);\n    float4 _157_fa_env_horizon : packoffset(c12);\n    float4 _157_fa_time : packoffset(c13);\n    float4 _157_fa_cl_vpx : packoffset(c14);\n    float4 _157_fa_cl_vpy : packoffset(c15);\n    float4 _157_fa_cl_vpw : packoffset(c16);\n    float4 _157_fa_cl_fwd : packoffset(c17);\n    float4 _157_fa_cl_grid : packoffset(c18);\n    float4 _157_fa_cl_info : packoffset(c19);\n    float4 _157_fa_layers_a : packoffset(c20);\n    float4 _157_fa_layers_b : packoffset(c21);\n    float4 _157_fa_layers_c : packoffset(c22);\n    float4 _157_fa_layers_d : packoffset(c23);\n    float4 _157_fa_ct_a : packoffset(c24);\n    float4 _157_fa_ct_b : packoffset(c25);\n    float4 _157_fa_ct_vpx : packoffset(c26);\n    float4 _157_fa_ct_vpy : packoffset(c27);\n    float4 _157_fa_ct_vpw : packoffset(c28);\n    float4 _157_fa_ct_fwd : packoffset(c29);\n    float4 _157_fa_tr_a : packoffset(c30);\n    float4 _157_fa_tr_b : packoffset(c31);\n    float4 _157_fa_probe_sh[9] : packoffset(c32);\n    float4 _157_fa_atlas : packoffset(c41);\n    float4 _157_fa_rpa_tile : packoffset(c42);\n    float4 _157_fa_rpa_pos : packoffset(c43);\n    float4 _157_fa_rpa_bx : packoffset(c44);\n    float4 _157_fa_rpa_by : packoffset(c45);\n    float4 _157_fa_rpa_bz : packoffset(c46);\n    float4 _157_fa_rpb_tile : packoffset(c47);\n    float4 _157_fa_rpb_pos : packoffset(c48);\n    float4 _157_fa_rpb_bx : packoffset(c49);\n    float4 _157_fa_rpb_by : packoffset(c50);\n    float4 _157_fa_rpb_bz : packoffset(c51);\n    float4 _157_fa_gi : packoffset(c52);\n    float4 _157_fa_gi_px : packoffset(c53);\n    float4 _157_fa_retro : packoffset(c54);\n    float4 _157_fa_retro_b : packoffset(c55);\n    float4 _157_fa_layers_e : packoffset(c56);\n    float4 _157_fa_layers_f : packoffset(c57);\n    float4 _157_fa_weather : packoffset(c58);\n    float4 _157_fa_weather2 : packoffset(c59);\n    float4 _157_fa_weather3 : packoffset(c60);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _207_alphaCutoff : packoffset(c0);\n    float _207_fa_pad0 : packoffset(c0.y);\n    float _207_fa_pad1 : packoffset(c0.z);\n    float _207_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _284;\n    if (_157_fa_retro_b.z > 0.5f)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _70;\n    if (i.front_facing)\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    float3 _95 = normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    float3 _123 = normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    float3 _126;\n    if (i.front_facing)\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _157_fa_env_horizon.w);\n    float param = _157_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _329 = fa_tex_fix(param_2, param_3);\n    float4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    float4 _345 = (_1015 * _157_fa_base_color) * i.vertex_color;\n    float3 _958 = i.world_normal;\n    float2 _981 = 0.0f.xx;\n    if (_157_fa_maps.z > 0.5f)\n    {\n        float param_4 = _157_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _157_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _383 = fa_tex_fix(param_6, param_7);\n        float3 m = (_383 * 2.0f) - 1.0f.xxx;\n        bool _390 = _157_fa_layers_f.w > 0.5f;\n        bool _397;\n        if (_390)\n        {\n            _397 = _157_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            float3 _406 = m;\n            float2 _408 = _406.xy * _157_fa_maps.x;\n            float3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _157_fa_env_horizon.w);\n    float param_10 = _157_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _439 = fa_tex_fix(param_12, param_13);\n    float4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    float4 _471 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _157_fa_env_horizon.w);\n    float param_14 = _157_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = _157_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _157_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = _157_fa_layers_a.x;\n    float _964 = _157_fa_layers_a.y;\n    float _967 = _157_fa_layers_a.z;\n    float _966 = _157_fa_layers_b.w;\n    float _969 = _157_fa_layers_c.x;\n    if (_157_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_157_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (_157_fa_layers_c.z > 1.5f)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    Surface _1008 = { _345.xyz, _345.w, _958, clamp(_157_fa_pbr.x * _439.z, 0.0f, 1.0f), clamp(_157_fa_pbr.y * _439.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_157_fa_maps.y * (_483.x - 1.0f)), _157_fa_emissive.xyz + (_157_fa_model_emissive.xyz * _515), _963, _964, _157_fa_layers_b.xyz, _966, _967, _157_fa_layers_a.w, _969, _157_fa_layers_c.y, _157_fa_layers_d.xyz, _157_fa_tr_a.x, _157_fa_tr_a.y, _157_fa_tr_b.xyz, _157_fa_tr_a.z, _157_fa_layers_e.x, _157_fa_layers_e.y, _157_fa_layers_e.z, _157_fa_layers_f.xyz, _157_fa_layers_e.w, _981 };\n    return _1008;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _207_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_157_fa_gi.w != 0.0f)\n    {\n        float _168 = fa_dither_noise();\n        bool _171;\n        if (_157_fa_gi.w > 0.0f)\n        {\n            _171 = _168 >= _157_fa_gi.w;\n        }\n        else\n        {\n            _171 = _168 < (-_157_fa_gi.w);\n        }\n        if (_171)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _829 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    float2 param = fa_uv;\n    float2 _675 = fa_retro_uv(param);\n    float3 _685 = normalize(_157_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _842 = { fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing };\n    SurfaceInput param_1 = _842;\n    Surface _690 = fa_standard_surface(param_1);\n    float3 _853 = _690.normal;\n    SurfaceInput _850 = { fa_world_pos, _829, fa_world_tangent, _675, fa_vertex_color, _685, gl_FrontFacing };\n    SurfaceInput param_2 = _850;\n    Surface param_3 = _690;\n    surface(param_2, param_3);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _706 = normalize(_853);\n    float3 _721 = normalize(float3(dot(fa_pre_r0, _706), dot(fa_pre_r1, _706), dot(fa_pre_r2, _706)));\n    float _733 = _721.z;\n    float2 e = _721.xy / ((abs(_721.x) + abs(_721.y)) + abs(_733)).xx;\n    if (_733 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _776 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _783;\n    if (_776)\n    {\n        _783 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n    float4 _105_fa_weather : packoffset(c12);\n    float4 _105_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _354_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _738_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _738_fa_vel_prev_vp : packoffset(c4);\n    float4 _738_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _357 = int(_354_fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (gl_VertexIndex >= _376)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + gl_VertexIndex) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _105_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1013 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1013;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _112 = _105_fa_retro.x > 0.0f;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0f;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / _137.xx) * _133) + 0.5f.xx) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _161;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (gl_VertexIndex >= _548)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + gl_VertexIndex) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _596.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _632 = int(_354_fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _632;\n    int param_1 = int(_354_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1020 = _757.world_pos;\n    float4 _768 = float4(_1020, 1.0f);\n    fa_world_pos = _1020;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = mul(_768, _105_fa_view_proj);\n    float4 _789 = fa_retro_snap(param_6);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_768, _105_fa_light_vp).z;\n    fa_pre_r0 = float3(_105_fa_light_vp[0].x, _105_fa_light_vp[1].x, _105_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105_fa_light_vp[0].y, _105_fa_light_vp[1].y, _105_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105_fa_light_vp[0].z, _105_fa_light_vp[1].z, _105_fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_768, _738_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1020 + mul(_848, fa_prev_model()).xyz) - mul(_848, model).xyz, 1.0f), _738_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _624_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _624_fa_vel_prev_vp : packoffset(c4);\n    float4 _624_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _908 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _908;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_805, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _915 = _643.world_pos;\n    float4 _654 = float4(_915, 1.0f);\n    fa_world_pos = _915;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = mul(_654, _95_fa_view_proj);\n    float4 _675 = fa_retro_snap(param_6);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_654, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_654, _624_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_915 + mul(_735, fa_prev_model()).xyz) - mul(_735, model).xyz, 1.0f), _624_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_865, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _362_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _985_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _985_fa_vel_prev_vp : packoffset(c4);\n    float4 _985_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _609 = int(_362_fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (gl_VertexIndex >= _628)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + gl_VertexIndex) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1286 = { mul(float4(position, 1.0f), model).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1286;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _126 = _119_fa_retro.x > 0.0f;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0f;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / _151.xx) * _147) + 0.5f.xx) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _175;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_362_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (gl_VertexIndex >= _800)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + gl_VertexIndex) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _848.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _884 = int(_362_fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _884;\n    int param_1 = int(_362_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1165, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1293 = _1004.world_pos;\n    float4 _1015 = float4(_1293, 1.0f);\n    fa_world_pos = _1293;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = mul(_1015, _119_fa_view_proj);\n    float4 _1036 = fa_retro_snap(param_6);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1015, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1015, _985_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1293 + mul(_1095, fa_prev_model()).xyz) - mul(_1095, model).xyz, 1.0f), _985_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1247, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _330 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _330;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_313, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _226_fa_camera_pos : packoffset(c0);\n    float4 _226_fa_ambient : packoffset(c1);\n    float4 _226_fa_base_color : packoffset(c2);\n    float4 _226_fa_emissive : packoffset(c3);\n    float4 _226_fa_model_emissive : packoffset(c4);\n    float4 _226_fa_pbr : packoffset(c5);\n    float4 _226_fa_maps : packoffset(c6);\n    float4 _226_fa_fog : packoffset(c7);\n    float4 _226_fa_fog_b : packoffset(c8);\n    float4 _226_fa_fog_c : packoffset(c9);\n    float4 _226_fa_counts : packoffset(c10);\n    float4 _226_fa_env_sky : packoffset(c11);\n    float4 _226_fa_env_horizon : packoffset(c12);\n    float4 _226_fa_time : packoffset(c13);\n    float4 _226_fa_cl_vpx : packoffset(c14);\n    float4 _226_fa_cl_vpy : packoffset(c15);\n    float4 _226_fa_cl_vpw : packoffset(c16);\n    float4 _226_fa_cl_fwd : packoffset(c17);\n    float4 _226_fa_cl_grid : packoffset(c18);\n    float4 _226_fa_cl_info : packoffset(c19);\n    float4 _226_fa_layers_a : packoffset(c20);\n    float4 _226_fa_layers_b : packoffset(c21);\n    float4 _226_fa_layers_c : packoffset(c22);\n    float4 _226_fa_layers_d : packoffset(c23);\n    float4 _226_fa_ct_a : packoffset(c24);\n    float4 _226_fa_ct_b : packoffset(c25);\n    float4 _226_fa_ct_vpx : packoffset(c26);\n    float4 _226_fa_ct_vpy : packoffset(c27);\n    float4 _226_fa_ct_vpw : packoffset(c28);\n    float4 _226_fa_ct_fwd : packoffset(c29);\n    float4 _226_fa_tr_a : packoffset(c30);\n    float4 _226_fa_tr_b : packoffset(c31);\n    float4 _226_fa_probe_sh[9] : packoffset(c32);\n    float4 _226_fa_atlas : packoffset(c41);\n    float4 _226_fa_rpa_tile : packoffset(c42);\n    float4 _226_fa_rpa_pos : packoffset(c43);\n    float4 _226_fa_rpa_bx : packoffset(c44);\n    float4 _226_fa_rpa_by : packoffset(c45);\n    float4 _226_fa_rpa_bz : packoffset(c46);\n    float4 _226_fa_rpb_tile : packoffset(c47);\n    float4 _226_fa_rpb_pos : packoffset(c48);\n    float4 _226_fa_rpb_bx : packoffset(c49);\n    float4 _226_fa_rpb_by : packoffset(c50);\n    float4 _226_fa_rpb_bz : packoffset(c51);\n    float4 _226_fa_gi : packoffset(c52);\n    float4 _226_fa_gi_px : packoffset(c53);\n    float4 _226_fa_retro : packoffset(c54);\n    float4 _226_fa_retro_b : packoffset(c55);\n    float4 _226_fa_layers_e : packoffset(c56);\n    float4 _226_fa_layers_f : packoffset(c57);\n    float4 _226_fa_weather : packoffset(c58);\n    float4 _226_fa_weather2 : packoffset(c59);\n    float4 _226_fa_weather3 : packoffset(c60);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _614_alphaCutoff : packoffset(c0);\n    float _614_fa_pad0 : packoffset(c0.y);\n    float _614_fa_pad1 : packoffset(c0.z);\n    float _614_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _56;\n    if (i.front_facing)\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    float3 _81 = normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    float3 _109 = normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    float3 _112;\n    if (i.front_facing)\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _226_fa_env_horizon.w);\n    float param = _226_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _242 = fa_tex_fix(param_2, param_3);\n    float4 _817 = base_t;\n    _817.x = _242.x;\n    _817.y = _242.y;\n    _817.z = _242.z;\n    base_t = _817;\n    float4 _258 = (_817 * _226_fa_base_color) * i.vertex_color;\n    float3 _766 = i.world_normal;\n    float2 _789 = 0.0f.xx;\n    if (_226_fa_maps.z > 0.5f)\n    {\n        float param_4 = _226_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _226_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _297 = fa_tex_fix(param_6, param_7);\n        float3 m = (_297 * 2.0f) - 1.0f.xxx;\n        bool _304 = _226_fa_layers_f.w > 0.5f;\n        bool _311;\n        if (_304)\n        {\n            _311 = _226_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _311 = _304;\n        }\n        if (_311)\n        {\n            _789 = m.xy;\n        }\n        else\n        {\n            float3 _320 = m;\n            float2 _322 = _320.xy * _226_fa_maps.x;\n            float3 _825 = _320;\n            _825.x = _322.x;\n            _825.y = _322.y;\n            m = _825;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _825;\n            _766 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _226_fa_env_horizon.w);\n    float param_10 = _226_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _353 = fa_tex_fix(param_12, param_13);\n    float4 _828 = mrt;\n    _828.x = _353.x;\n    _828.y = _353.y;\n    _828.z = _353.z;\n    mrt = _828;\n    float4 _385 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _226_fa_env_horizon.w);\n    float param_14 = _226_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _397 = fa_tex_fix(param_16, param_17);\n    float param_18 = _226_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _226_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _429 = fa_tex_fix(param_20, param_21);\n    float _771 = _226_fa_layers_a.x;\n    float _772 = _226_fa_layers_a.y;\n    float _775 = _226_fa_layers_a.z;\n    float _774 = _226_fa_layers_b.w;\n    float _777 = _226_fa_layers_c.x;\n    if (_226_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_226_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _771 *= _397.y;\n            _772 *= _397.z;\n            _774 *= _385.w;\n        }\n        if (_226_fa_layers_c.z > 1.5f)\n        {\n            _775 *= mrt.x;\n            _777 *= mrt.w;\n        }\n    }\n    Surface _816 = { _258.xyz, _258.w, _766, clamp(_226_fa_pbr.x * _353.z, 0.0f, 1.0f), clamp(_226_fa_pbr.y * _353.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_226_fa_maps.y * (_397.x - 1.0f)), _226_fa_emissive.xyz + (_226_fa_model_emissive.xyz * _429), _771, _772, _226_fa_layers_b.xyz, _774, _775, _226_fa_layers_a.w, _777, _226_fa_layers_c.y, _226_fa_layers_d.xyz, _226_fa_tr_a.x, _226_fa_tr_a.y, _226_fa_tr_b.xyz, _226_fa_tr_a.z, _226_fa_layers_e.x, _226_fa_layers_e.y, _226_fa_layers_e.z, _226_fa_layers_f.xyz, _226_fa_layers_e.w, _789 };\n    return _816;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _637 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _637 = -_637;\n    }\n    float3 _598 = normalize(_226_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _650 = { fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing };\n    SurfaceInput param = _650;\n    SurfaceInput _658 = { fa_world_pos, _637, fa_world_tangent, fa_uv, fa_vertex_color, _598, gl_FrontFacing };\n    SurfaceInput param_1 = _658;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _614_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _185_fa_view_proj : packoffset(c0);\n    row_major float4x4 _185_fa_light_vp : packoffset(c4);\n    float4 _185_fa_uv_scale : packoffset(c8);\n    float4 _185_fa_time : packoffset(c9);\n    float4 _185_fa_lm_so : packoffset(c10);\n    float4 _185_fa_retro : packoffset(c11);\n    float4 _185_fa_weather : packoffset(c12);\n    float4 _185_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _250_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _74 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_74 >> 16) & 255), float((_74 >> 8) & 255), float(_74 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _254 = int(_250_fa_skin_info.y);\n    if (_254 < 0)\n    {\n        return;\n    }\n    int param = _254;\n    float4 _263 = fa_pal_texel(param);\n    int _269 = min(int(_263.x), 64);\n    int _273 = int(_263.y);\n    int _278 = max(int(_263.z), 1);\n    int _282 = int(_263.w);\n    int _285 = _282 & 1;\n    int _286 = 1 + _285;\n    int _290 = _286 + ((_282 >> 1) & 1);\n    if (gl_VertexIndex >= _273)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _330;\n    for (int i = 0; i < _269; i++)\n    {\n        int param_1 = (_254 + 1) + (i >> 1);\n        float4 _325 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _330 = _325.xy;\n        }\n        else\n        {\n            _330 = _325.zw;\n        }\n        int _348 = ((int(_330.x) * _273) + gl_VertexIndex) * _290;\n        int param_2 = _348;\n        int param_3 = _278;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _330.y);\n        if (shading)\n        {\n            if (_285 != 0)\n            {\n                int param_4 = _348 + 1;\n                int param_5 = _278;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _330.y);\n            }\n            if ((_282 & 2) != 0)\n            {\n                int param_6 = _348 + _286;\n                int param_7 = _278;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _330.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _407 = tangent;\n    float3 _409 = _407.xyz + dt;\n    tangent.x = _409.x;\n    tangent.y = _409.y;\n    tangent.z = _409.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _583 = { mul(float4(position, 1.0f), model).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _185_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _583;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _521 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _566 = _521.world_pos;\n    fa_world_pos = _566;\n    fa_world_normal = _521.world_normal;\n    fa_world_tangent = _521.world_tangent;\n    fa_uv = _521.uv;\n    fa_vertex_color = _521.color;\n    gl_Position = mul(float4(_566, 1.0f), _185_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_185",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_250",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _172_fa_view_proj : packoffset(c0);\n    row_major float4x4 _172_fa_light_vp : packoffset(c4);\n    float4 _172_fa_uv_scale : packoffset(c8);\n    float4 _172_fa_time : packoffset(c9);\n    float4 _172_fa_lm_so : packoffset(c10);\n    float4 _172_fa_retro : packoffset(c11);\n    float4 _172_fa_weather : packoffset(c12);\n    float4 _172_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _231_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_231_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _261 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _261;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _261 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _261 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _61 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_61 >> 16) & 255), float((_61 >> 8) & 255), float(_61 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _111 = cross(model[1].xyz, model[2].xyz);\n    float _116 = (dot(model[0].xyz, _111) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _493 = { mul(float4(position, 1.0f), model).xyz, (((_111 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _116, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _116), texcoord0 * _172_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _493;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _408 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_408, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _431 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _476 = _431.world_pos;\n    fa_world_pos = _476;\n    fa_world_normal = _431.world_normal;\n    fa_world_tangent = _431.world_tangent;\n    fa_uv = _431.uv;\n    fa_vertex_color = _431.color;\n    gl_Position = mul(float4(_476, 1.0f), _172_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_172",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_231",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _191_fa_view_proj : packoffset(c0);\n    row_major float4x4 _191_fa_light_vp : packoffset(c4);\n    float4 _191_fa_uv_scale : packoffset(c8);\n    float4 _191_fa_time : packoffset(c9);\n    float4 _191_fa_lm_so : packoffset(c10);\n    float4 _191_fa_retro : packoffset(c11);\n    float4 _191_fa_weather : packoffset(c12);\n    float4 _191_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _250_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_250_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _280 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _280;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _280 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _280 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _80 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_80 >> 16) & 255), float((_80 >> 8) & 255), float(_80 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _379 = int(_250_fa_skin_info.y);\n    if (_379 < 0)\n    {\n        return;\n    }\n    int param = _379;\n    float4 _388 = fa_pal_texel(param);\n    int _394 = min(int(_388.x), 64);\n    int _398 = int(_388.y);\n    int _403 = max(int(_388.z), 1);\n    int _407 = int(_388.w);\n    int _410 = _407 & 1;\n    int _411 = 1 + _410;\n    int _415 = _411 + ((_407 >> 1) & 1);\n    if (gl_VertexIndex >= _398)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _455;\n    for (int i = 0; i < _394; i++)\n    {\n        int param_1 = (_379 + 1) + (i >> 1);\n        float4 _450 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _455 = _450.xy;\n        }\n        else\n        {\n            _455 = _450.zw;\n        }\n        int _473 = ((int(_455.x) * _398) + gl_VertexIndex) * _415;\n        int param_2 = _473;\n        int param_3 = _403;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _455.y);\n        if (shading)\n        {\n            if (_410 != 0)\n            {\n                int param_4 = _473 + 1;\n                int param_5 = _403;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _455.y);\n            }\n            if ((_407 & 2) != 0)\n            {\n                int param_6 = _473 + _411;\n                int param_7 = _403;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _455.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _532 = tangent;\n    float3 _534 = _532.xyz + dt;\n    tangent.x = _534.x;\n    tangent.y = _534.y;\n    tangent.z = _534.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _720 = { mul(float4(position, 1.0f), model).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * _191_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _720;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _619 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_619, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _658 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _703 = _658.world_pos;\n    fa_world_pos = _703;\n    fa_world_normal = _658.world_normal;\n    fa_world_tangent = _658.world_tangent;\n    fa_uv = _658.uv;\n    fa_vertex_color = _658.color;\n    gl_Position = mul(float4(_703, 1.0f), _191_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_250",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
