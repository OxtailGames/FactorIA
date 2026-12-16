{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5025[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _683_fa_camera_pos : packoffset(c0);\n    float4 _683_fa_ambient : packoffset(c1);\n    float4 _683_fa_base_color : packoffset(c2);\n    float4 _683_fa_emissive : packoffset(c3);\n    float4 _683_fa_model_emissive : packoffset(c4);\n    float4 _683_fa_pbr : packoffset(c5);\n    float4 _683_fa_maps : packoffset(c6);\n    float4 _683_fa_fog : packoffset(c7);\n    float4 _683_fa_fog_b : packoffset(c8);\n    float4 _683_fa_fog_c : packoffset(c9);\n    float4 _683_fa_counts : packoffset(c10);\n    float4 _683_fa_env_sky : packoffset(c11);\n    float4 _683_fa_env_horizon : packoffset(c12);\n    float4 _683_fa_time : packoffset(c13);\n    float4 _683_fa_cl_vpx : packoffset(c14);\n    float4 _683_fa_cl_vpy : packoffset(c15);\n    float4 _683_fa_cl_vpw : packoffset(c16);\n    float4 _683_fa_cl_fwd : packoffset(c17);\n    float4 _683_fa_cl_grid : packoffset(c18);\n    float4 _683_fa_cl_info : packoffset(c19);\n    float4 _683_fa_layers_a : packoffset(c20);\n    float4 _683_fa_layers_b : packoffset(c21);\n    float4 _683_fa_layers_c : packoffset(c22);\n    float4 _683_fa_layers_d : packoffset(c23);\n    float4 _683_fa_ct_a : packoffset(c24);\n    float4 _683_fa_ct_b : packoffset(c25);\n    float4 _683_fa_ct_vpx : packoffset(c26);\n    float4 _683_fa_ct_vpy : packoffset(c27);\n    float4 _683_fa_ct_vpw : packoffset(c28);\n    float4 _683_fa_ct_fwd : packoffset(c29);\n    float4 _683_fa_tr_a : packoffset(c30);\n    float4 _683_fa_tr_b : packoffset(c31);\n    float4 _683_fa_probe_sh[9] : packoffset(c32);\n    float4 _683_fa_atlas : packoffset(c41);\n    float4 _683_fa_rpa_tile : packoffset(c42);\n    float4 _683_fa_rpa_pos : packoffset(c43);\n    float4 _683_fa_rpa_bx : packoffset(c44);\n    float4 _683_fa_rpa_by : packoffset(c45);\n    float4 _683_fa_rpa_bz : packoffset(c46);\n    float4 _683_fa_rpb_tile : packoffset(c47);\n    float4 _683_fa_rpb_pos : packoffset(c48);\n    float4 _683_fa_rpb_bx : packoffset(c49);\n    float4 _683_fa_rpb_by : packoffset(c50);\n    float4 _683_fa_rpb_bz : packoffset(c51);\n    float4 _683_fa_gi : packoffset(c52);\n    float4 _683_fa_gi_px : packoffset(c53);\n    float4 _683_fa_retro : packoffset(c54);\n    float4 _683_fa_retro_b : packoffset(c55);\n    float4 _683_fa_layers_e : packoffset(c56);\n    float4 _683_fa_layers_f : packoffset(c57);\n    float4 _683_fa_weather : packoffset(c58);\n    float4 _683_fa_weather2 : packoffset(c59);\n    float4 _683_fa_weather3 : packoffset(c60);\n    float4 _683_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2415_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2415_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2415_fa_shadow_info[4] : packoffset(c20);\n    float4 _2415_fa_shadow_split : packoffset(c24);\n    float4 _2415_fa_shadow_cfg : packoffset(c25);\n    float4 _2415_fa_shadow_bias : packoffset(c26);\n    float4 _2415_fa_shadow_eye : packoffset(c27);\n    float4 _2415_fa_shadow_fwd : packoffset(c28);\n    float4 _2415_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8120_alphaCutoff : packoffset(c0);\n    float _8120_fa_pad0 : packoffset(c0.y);\n    float _8120_fa_pad1 : packoffset(c0.z);\n    float _8120_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8182;\n    if (_683_fa_retro_b.z > 0.5f)\n    {\n        _8182 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8182 = uv;\n    }\n    return _8182;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1697 = _683_fa_cl_info.x < 0.0f;\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = _683_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    bool _1712;\n    if (!_1704)\n    {\n        _1712 = _683_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1712 = _1704;\n    }\n    bool _1719;\n    if (!_1712)\n    {\n        _1719 = _683_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1719 = _1712;\n    }\n    bool _1726;\n    if (!_1719)\n    {\n        _1726 = _683_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1726 = _1719;\n    }\n    if (_1726)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1736 = float4(world_pos, 1.0f);\n    float _1742 = dot(_683_fa_cl_vpw, _1736);\n    if (!(_1742 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1764 = float2(dot(_683_fa_cl_vpx, _1736), dot(_683_fa_cl_vpy, _1736)) / _1742.xx;\n    int _1768 = int(_683_fa_cl_grid.x);\n    int _1772 = int(_683_fa_cl_grid.y);\n    int param = (int(_683_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_683_fa_cl_fwd.xyz, world_pos) + _683_fa_cl_fwd.w, _683_fa_cl_grid.w) / _683_fa_cl_grid.w) * _683_fa_cl_grid.z)), 0, int(_683_fa_cl_info.y) - 1) * _1772) + clamp(int(floor(((_1764.y * 0.5f) + 0.5f) * _683_fa_cl_grid.y)), 0, _1772 - 1)) * _1768)) + clamp(int(floor(((_1764.x * 0.5f) + 0.5f) * _683_fa_cl_grid.x)), 0, _1768 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1848 = fa_cluster_texel(param);\n    return int2(int(_1848.x), int(_1848.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6954 = dot(_683_fa_ct_fwd.xyz, world_pos) + _683_fa_ct_fwd.w;\n    float _6957 = fwidth(_6954);\n    bool _6960 = _683_fa_ct_b.y > 0.5f;\n    bool _6967;\n    if (!_6960)\n    {\n        _6967 = _683_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6967 = _6960;\n    }\n    if (_6967)\n    {\n        fa_rt_slope = min(1.5f * _6957, 0.100000001490116119384765625f * _6954);\n    }\n    fa_cl_ndir = int(_683_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6983 = fa_cluster_lookup(param);\n    fa_cl_slot = _6983.x;\n    fa_cl_local = _6983.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8166 = fa_linear_to_srgb(param);\n        c = _8166;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8174 = fa_srgb_to_linear(param_1);\n            c = _8174;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _599;\n    if (i.front_facing)\n    {\n        _599 = i.world_normal;\n    }\n    else\n    {\n        _599 = -i.world_normal;\n    }\n    float3 _623 = normalize(i.world_tangent.xyz - (_599 * dot(_599, i.world_tangent.xyz)));\n    float3 _650 = normalize(((_623 * m.x) + ((cross(_599, _623) * i.world_tangent.w) * m.y)) + (_599 * m.z));\n    float3 _653;\n    if (i.front_facing)\n    {\n        _653 = _650;\n    }\n    else\n    {\n        _653 = -_650;\n    }\n    return _653;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    float param = _683_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8314 = fa_tex_fix(param_2, param_3);\n    float4 _11588 = base_t;\n    _11588.x = _8314.x;\n    _11588.y = _8314.y;\n    _11588.z = _8314.z;\n    base_t = _11588;\n    float4 _8328 = (_11588 * _683_fa_base_color) * i.vertex_color;\n    float3 _11315 = i.world_normal;\n    float2 _11338 = 0.0f.xx;\n    if (_683_fa_maps.z > 0.5f)\n    {\n        float param_4 = _683_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8363 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8363 * 2.0f) - 1.0f.xxx;\n        bool _8370 = _683_fa_layers_f.w > 0.5f;\n        bool _8377;\n        if (_8370)\n        {\n            _8377 = _683_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8377 = _8370;\n        }\n        if (_8377)\n        {\n            _11338 = m.xy;\n        }\n        else\n        {\n            float3 _8386 = m;\n            float2 _8388 = _8386.xy * _683_fa_maps.x;\n            float3 _11596 = _8386;\n            _11596.x = _8388.x;\n            _11596.y = _8388.y;\n            m = _11596;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11596;\n            _11315 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    float param_10 = _683_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8418 = fa_tex_fix(param_12, param_13);\n    float4 _11599 = mrt;\n    _11599.x = _8418.x;\n    _11599.y = _8418.y;\n    _11599.z = _8418.z;\n    mrt = _11599;\n    float4 _8448 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    float param_14 = _683_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8448.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8459 = fa_tex_fix(param_16, param_17);\n    float param_18 = _683_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8491 = fa_tex_fix(param_20, param_21);\n    float _11320 = _683_fa_layers_a.x;\n    float _11321 = _683_fa_layers_a.y;\n    float _11324 = _683_fa_layers_a.z;\n    float _11323 = _683_fa_layers_b.w;\n    float _11326 = _683_fa_layers_c.x;\n    if (_683_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_683_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11320 *= _8459.y;\n            _11321 *= _8459.z;\n            _11323 *= _8448.w;\n        }\n        if (_683_fa_layers_c.z > 1.5f)\n        {\n            _11324 *= mrt.x;\n            _11326 *= mrt.w;\n        }\n    }\n    Surface _11365 = { _8328.xyz, _8328.w, _11315, clamp(_683_fa_pbr.x * _8418.z, 0.0f, 1.0f), clamp(_683_fa_pbr.y * _8418.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_683_fa_maps.y * (_8459.x - 1.0f)), _683_fa_emissive.xyz + (_683_fa_model_emissive.xyz * _8491), _11320, _11321, _683_fa_layers_b.xyz, _11323, _11324, _683_fa_layers_a.w, _11326, _683_fa_layers_c.y, _683_fa_layers_d.xyz, _683_fa_tr_a.x, _683_fa_tr_a.y, _683_fa_tr_b.xyz, _683_fa_tr_a.z, _683_fa_layers_e.x, _683_fa_layers_e.y, _683_fa_layers_e.z, _683_fa_layers_f.xyz, _683_fa_layers_e.w, _11338 };\n    return _11365;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1928 = rect.zw - rect.xy;\n    float2 _1932 = _1928 * atlas;\n    float2 _1936 = ddx * _1932;\n    float2 _1940 = ddy * _1932;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1928), clamp(0.5f * log2(max(max(dot(_1936, _1936), dot(_1940, _1940)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1973 = _683_fa_counts.y < 0.5f;\n    bool _1980;\n    if (!_1973)\n    {\n        _1980 = _683_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1980 = _1973;\n    }\n    if (_1980)\n    {\n        return;\n    }\n    float3 _1986 = ddx(world_pos);\n    float3 _1989 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1993 = fa_cluster_texel(param);\n    int _1997 = int(_1993.w);\n    if (_1997 < 1)\n    {\n        return;\n    }\n    int _2007 = int(_683_fa_counts.y + 0.5f);\n    int param_1 = _2007;\n    float4 _2011 = fa_light_texel(param_1);\n    float2 _2014 = _2011.yz;\n    int _2018 = int(_2011.w);\n    int param_2 = _2007 + 1;\n    float4 _2023 = fa_light_texel(param_2);\n    float _2024 = _2023.x;\n    int _2030 = int(_683_fa_counts.w + 0.5f) - 1;\n    int _2034 = int(_1993.z);\n    float3 _2299;\n    for (int k = 0; k < _1997; k++)\n    {\n        int _2047 = _2034 + k;\n        int param_3 = _2018 + (_2047 >> 2);\n        int _2064 = (_2007 + 2) + (int(fa_light_texel(param_3)[_2047 & 3]) * 7);\n        int param_4 = _2064 + 6;\n        float4 _2069 = fa_light_texel(param_4);\n        if (((int(_2069.w + 0.5f) >> _2030) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2064;\n        float4 _2084 = fa_light_texel(param_5);\n        int param_6 = _2064 + 1;\n        float4 _2089 = fa_light_texel(param_6);\n        int param_7 = _2064 + 2;\n        float4 _2094 = fa_light_texel(param_7);\n        float3 _2097 = _2084.xyz;\n        float _2102 = dot(_2097, world_pos) + _2084.w;\n        float3 _2104 = _2089.xyz;\n        float _2109 = dot(_2104, world_pos) + _2089.w;\n        float3 _2111 = _2094.xyz;\n        float _2116 = dot(_2111, world_pos) + _2094.w;\n        bool _2121 = abs(_2102) > 0.5f;\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2109) > 0.5f;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        bool _2137;\n        if (!_2129)\n        {\n            _2137 = abs(_2116) > 0.5f;\n        }\n        else\n        {\n            _2137 = _2129;\n        }\n        if (_2137)\n        {\n            continue;\n        }\n        float _2152 = clamp(dot(geo_normal, normalize(_2111)) * _2069.z, 0.0f, 1.0f);\n        if (_2152 <= 0.0f)\n        {\n            continue;\n        }\n        float _2172 = (clamp((0.5f - abs(_2116)) * 10.0f, 0.0f, 1.0f) * _2152) * _2069.x;\n        float2 _2180 = float2(_2102 + 0.5f, 0.5f - _2109);\n        float2 _2190 = float2(dot(_2097, _1986), dot(_2104, _1986));\n        float2 _2200 = float2(dot(_2097, _1989), dot(_2104, _1989));\n        int param_8 = _2064 + 5;\n        float4 _2205 = fa_light_texel(param_8);\n        int param_9 = _2064 + 3;\n        float4 _2210 = fa_light_texel(param_9);\n        int param_10 = _2064 + 4;\n        float4 _2215 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2205.xyz;\n        bool _2225 = _2210.z > _2210.x;\n        if (_2225)\n        {\n            float4 param_11 = _2210;\n            float2 param_12 = _2180;\n            float2 param_13 = _2014;\n            float2 param_14 = _2190;\n            float2 param_15 = _2200;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2024 > 0.5f) && (_2024 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2251 = fa_dc_to_linear(param_16);\n                float4 _11415 = tx;\n                _11415.x = _2251.x;\n                _11415.y = _2251.y;\n                _11415.z = _2251.z;\n                tx = _11415;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2172 * tex_a) * _2205.w, 0.0f, 1.0f).xxx);\n        if (_2215.z > _2215.x)\n        {\n            float4 param_17 = _2215;\n            float2 param_18 = _2180;\n            float2 param_19 = _2014;\n            float2 param_20 = _2190;\n            float2 param_21 = _2200;\n            float4 _2295 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2024 > 1.5f)\n            {\n                float3 param_22 = _2295.xyz;\n                float3 _2305 = fa_dc_to_srgb(param_22);\n                _2299 = _2305;\n            }\n            else\n            {\n                _2299 = _2295.xyz;\n            }\n            float3 _2314 = (_2299 * 2.0f) - 1.0f.xxx;\n            float2 _2319 = _2314.xy * _2069.y;\n            float3 _2341 = (normalize(_2097) * _2319.x) + (normalize(_2104) * _2319.y);\n            float3 _2344 = normalize(normal);\n            normal = normalize(lerp(_2344, normalize((_2344 * max(_2314.z, 0.0500000007450580596923828125f)) + (_2341 - (_2344 * dot(_2344, _2341)))), clamp(_2172 * (_2225 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8820 = ix < org.x;\n    bool _8829;\n    if (!_8820)\n    {\n        _8829 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8829 = _8820;\n    }\n    bool _8837;\n    if (!_8829)\n    {\n        _8837 = iz < org.y;\n    }\n    else\n    {\n        _8837 = _8829;\n    }\n    bool _8846;\n    if (!_8837)\n    {\n        _8846 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8846 = _8837;\n    }\n    if (_8846)\n    {\n        return 0.0f;\n    }\n    int _8856 = ((ix & 31) * 32) + (iz & 31);\n    int _8861 = base + (_8856 >> 2);\n    float4 _8872 = fa_light_tex.Load(int3(int2(_8861 & 1023, _8861 >> 10), 0));\n    int _8875 = _8856 & 3;\n    float _8879;\n    if (_8875 == 0)\n    {\n        _8879 = _8872.x;\n    }\n    else\n    {\n        float _8887;\n        if (_8875 == 1)\n        {\n            _8887 = _8872.y;\n        }\n        else\n        {\n            float _8895;\n            if (_8875 == 2)\n            {\n                _8895 = _8872.z;\n            }\n            else\n            {\n                _8895 = _8872.w;\n            }\n            _8887 = _8895;\n        }\n        _8879 = _8887;\n    }\n    return float(y < (_8879 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_683_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8925 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8930 = _8925.xz - 0.5f.xx;\n    float2 _8933 = floor(_8930);\n    float2 _8937 = _8930 - _8933;\n    int _8941 = int(_8933.x);\n    int _8945 = int(_8933.y);\n    int _8949 = int(_683_fa_weather3.x);\n    int2 _8957 = int2(int(_683_fa_weather3.y), int(_683_fa_weather3.z));\n    int param = _8941;\n    int param_1 = _8945;\n    float _8965 = _8925.y;\n    float param_2 = _8965;\n    int param_3 = _8949;\n    int2 param_4 = _8957;\n    int _8973 = _8941 + 1;\n    int param_5 = _8973;\n    int param_6 = _8945;\n    float param_7 = _8965;\n    int param_8 = _8949;\n    int2 param_9 = _8957;\n    int _8987 = _8945 + 1;\n    int param_10 = _8941;\n    int param_11 = _8987;\n    float param_12 = _8965;\n    int param_13 = _8949;\n    int2 param_14 = _8957;\n    int param_15 = _8973;\n    int param_16 = _8987;\n    float param_17 = _8965;\n    int param_18 = _8949;\n    int2 param_19 = _8957;\n    float _9017 = _8937.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9017), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9017), _8937.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _683_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8607 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8617 = _8607 + dot(_8607, _8607.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8617.x + _8617.y) * _8617.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8631 = floor(p);\n    float2 _8634 = frac(p);\n    float2 _8642 = (_8634 * _8634) * (3.0f.xx - (_8634 * 2.0f));\n    float2 _8647 = mod(_8631, period.xx);\n    float2 _8654 = mod(_8631 + 1.0f.xx, period.xx);\n    float2 param = _8647;\n    float2 param_1 = float2(_8654.x, _8647.y);\n    float _8666 = _8642.x;\n    float2 param_2 = float2(_8647.x, _8654.y);\n    float2 param_3 = _8654;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8666), lerp(fa_hash21(param_2), fa_hash21(param_3), _8666), _8642.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8709 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8709 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8717 = xz * 3.0f;\n    float2 _8723 = mod(floor(_8717), 3840.0f.xx);\n    float2 param = _8723 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8741 = frac(_8717) - 0.5f.xx;\n    float2 param_1 = _8723 + 3.0f.xx;\n    float2 param_2 = _8723 + 29.0f.xx;\n    float2 _8759 = _8741 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8723 + 17.0f.xx;\n    float _8771 = frac((_683_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8774 = length(_8759);\n    float _8779 = _8774 - (_8771 * 0.3499999940395355224609375f);\n    return (_8759 / max(_8774, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8779 * 70.0f) * (((1.0f - _8771) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8779)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8741.x), abs(_8741.y))))) * _8709);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9033 = clamp(_683_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9033;\n    float _9037 = clamp(_683_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9037;\n    float _9041 = clamp(_683_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9041;\n    if (((_9033 <= 0.0f) && (_9037 <= 0.0f)) && (_9041 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9059 = 1.0f - fa_shelter(param);\n    float _9061 = wet;\n    float _9062 = _9061 * _9059;\n    wet = _9062;\n    float _9064 = snow;\n    float _9065 = _9064 * _9059;\n    snow = _9065;\n    float _9067 = pud;\n    float _9068 = _9067 * _9059;\n    pud = _9068;\n    if (((_9062 <= 0.0f) && (_9065 <= 0.0f)) && (_9068 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9083 = s.normal;\n    float _9087 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9083).y);\n    float _9090 = s.metallic;\n    float _9092 = 1.0f - clamp(_9090, 0.0f, 1.0f);\n    float _9096 = 1.0f - _9087;\n    float _9097 = wet * _9096;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9097) * _9092));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9097);\n    float _9120 = (0.300000011920928955078125f * _9097) * _9092;\n    if (_9120 > s.clearcoat)\n    {\n        s.clearcoat = _9120;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9133;\n    if (pud > 0.0f)\n    {\n        _9133 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9133 = 0.0f;\n    }\n    if (_9133 > 0.0f)\n    {\n        float2 _9151 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9151 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9151 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9184 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9133) * _9096;\n        if (_9184 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9184.xxx);\n            float _9199 = clamp(_683_fa_weather2.x, 0.0f, 1.0f);\n            if (_9199 > 0.0f)\n            {\n                float2 param_5 = _9151;\n                float param_6 = _9199;\n                float param_7 = fa_footprint;\n                float2 _9211 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9211.x, 0.0f, _9211.y) * _9184);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9184));\n            s.metallic *= (1.0f - _9184);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9184);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9184);\n            s.clearcoat = max(s.clearcoat, _9184);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_683_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9087 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9096;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9087);\n    s.clearcoat *= _9096;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8120_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_683_fa_gi.w != 0.0f)\n    {\n        float _693 = fa_dither_noise();\n        bool _696;\n        if (_683_fa_gi.w > 0.0f)\n        {\n            _696 = _693 >= _683_fa_gi.w;\n        }\n        else\n        {\n            _696 = _693 < (-_683_fa_gi.w);\n        }\n        if (_696)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4950 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4958 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4961 = int(_4950);\n    int _4964 = int(_4958);\n    float _4974 = _4958 - float(_4964);\n    int _5029 = (_4961 * 9) + _4964;\n    int _5049 = ((_4961 + 1) * 9) + _4964;\n    return lerp(lerp(_5025[_5029], _5025[_5029 + 1], _4974), lerp(_5025[_5049], _5025[_5049 + 1], _4974), _4950 - float(_4961));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11224 = false;\n    float _11225 = 1.0f;\n    float _11226 = 1.0f;\n    float _11227 = 1.0f;\n    float _11228 = 0.0f;\n    float _11229 = 0.0f;\n    float _11230 = 0.0f;\n    float _11231 = 0.0f;\n    float _11233 = 1.0f;\n    bool _11234 = false;\n    float3 _11235 = 0.0f.xxx;\n    float _11236 = 1.0f;\n    float _11237 = 1.0f;\n    float _11238 = 1.0f;\n    float _11239 = 0.0f;\n    float _11240 = 0.0f;\n    float3 _11241 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11242 = float3(0.0f, 0.0f, 1.0f);\n    float _11243 = 1.0f;\n    float _11244 = 1.0f;\n    bool _11245 = false;\n    float _11246 = 0.0f;\n    float3 _11247 = float3(1.0f, 0.0f, 0.0f);\n    float _11248 = 0.0f;\n    float _11249 = 0.0f;\n    float3 _11250 = 1.0f.xxx;\n    float _11251 = 0.0f;\n    float _5109 = clamp(s.specular, 0.0f, 1.0f);\n    float _5113 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5118 = (_5109 != 1.0f) || (_5113 != 1.5f);\n    bool _5127;\n    if (!_5118)\n    {\n        _5127 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5127 = _5118;\n    }\n    if (_5127)\n    {\n        float _5135 = (_5113 - 1.0f) / (_5113 + 1.0f);\n        f0 = lerp(min((_5135 * _5135).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5109, s.albedo, metallic.xxx);\n        _11225 = lerp(_5109, 1.0f, metallic);\n        _11224 = true;\n    }\n    float _5162 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5162 > 0.0f)\n    {\n        float _5170 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11228 = _5162;\n        _11229 = _5170;\n        float _5177 = _5170 * _5170;\n        _11230 = _5177;\n        _11231 = _5177 * _5177;\n        float _5189 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11233 = _5189;\n        _11226 = 1.0f - (_5162 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5189, 0.0f, 1.0f), 5.0f))));\n        _11224 = true;\n    }\n    float3 _5208 = max(s.sheen_color, 0.0f.xxx);\n    float _5217 = max(_5208.x, max(_5208.y, _5208.z));\n    if (_5217 > 0.0f)\n    {\n        float _5225 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11234 = true;\n        _11235 = _5208;\n        _11236 = _5225;\n        _11237 = _5225 * _5225;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5225;\n        float _5242 = fa_sheen_albedo(param, param_1);\n        _11239 = _5242;\n        _11238 = 1.0f - min(_5217 * _5242, 1.0f);\n        _11224 = true;\n    }\n    _11227 = _11226 * _11238;\n    float _5261 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5261 != 0.0f)\n    {\n        float3 _5276 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5276;\n        if (dot(_5276, _5276) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5288 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5288.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5288.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5288.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5292 = t;\n        float3 _5293 = normalize(_5292);\n        t = _5293;\n        float3 _5318 = normalize((_5293 * cos(s.anisotropy_rotation)) + ((cross(n, _5293) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11241 = _5318;\n        _11242 = cross(n, _5318);\n        float _5328 = roughness * roughness;\n        float _5334 = lerp(_5328, 1.0f, _5261 * _5261);\n        bool _5336 = _5261 > 0.0f;\n        _11243 = _5336 ? _5334 : _5328;\n        _11244 = _5336 ? _5328 : _5334;\n        _11240 = _5261;\n        _11224 = true;\n    }\n    float _5353 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5353 > 0.0f)\n    {\n        float3 _5368 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5368;\n        if (dot(_5368, _5368) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5379 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5379.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5379.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5379.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5383 = t_1;\n        float3 _5384 = normalize(_5383);\n        t_1 = _5384;\n        float3 _5393 = cross(n, _5384) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11247 = normalize((t_1 * s.hair_flow.x) + (_5393 * s.hair_flow.y));\n        }\n        else\n        {\n            _11247 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5393 * sin(s.anisotropy_rotation)));\n        }\n        _11245 = true;\n        _11246 = _5353;\n        _11248 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11249 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11250 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11251 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5353;\n        _11224 = true;\n    }\n    FaLayers _11280 = { _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, i.world_normal, _11233, _11234, _11235, _11236, _11237, _11238, _11239, _11240, _11241, _11242, _11243, _11244, _11245, _11246, _11247, _11248, _11249, _11250, _11251 };\n    return _11280;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4164_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4164_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_683_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4105 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4105;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_683_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4761 = (1.0f - _683_fa_rpa_tile.w) - _683_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4766 = _683_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4761 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4766)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _683_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4761;\n            }\n        }\n        else\n        {\n            amb = _683_fa_ambient.xyz * _4761;\n        }\n    }\n    bool _4817 = _683_fa_rpa_tile.w > 0.0f;\n    if (_4817)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _683_fa_rpa_tile.xy;\n            float param_4 = _683_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _683_fa_rpa_tile.w);\n        }\n    }\n    bool _4848 = _683_fa_rpb_tile.w > 0.0f;\n    if (_4848)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _683_fa_rpb_tile.xy;\n            float param_7 = _683_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _683_fa_rpb_tile.w);\n        }\n    }\n    if ((_4766 || _4817) || _4848)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4125 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4128 = _4125.x;\n    float _4130 = _4125.z;\n    float2 e = float2(_4128, _4130);\n    if (_4125.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4130)) * ((_4128 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4128)) * ((_4130 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9300 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9305 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9310 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9315 = fa_light_texel(param_3);\n    bool _9318 = _9315.z < 0.5f;\n    bool _9326;\n    if (!_9318)\n    {\n        _9326 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9326 = _9318;\n    }\n    if (_9326)\n    {\n        return 0.0f.xxx;\n    }\n    float _9333 = max(_9300.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9336 = _9305.xyz;\n    float3 _9340 = _9300.xyz;\n    float3 _9344 = (fa_world_pos - _9340) / _9333.xxx;\n    float3 _9353 = min(_9344 + 0.5f.xxx, (_9336 - 0.5f.xxx) - _9344);\n    float _9362 = min(_9353.x, min(_9353.y, _9353.z));\n    if (!(_9362 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9377 = _9336 - 1.0f.xxx;\n    float3 _9378 = clamp(_9344, 0.0f.xxx, _9377);\n    float3 _9386 = min(floor(_9378), max(_9336 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9390 = _9378 - _9386;\n    float3 _9401 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9333));\n    int _9406 = int(_9310.y + 0.5f);\n    float _9411 = 0.3257350027561187744140625f * n.y;\n    float _9415 = 0.3257350027561187744140625f * n.z;\n    float _9419 = 0.3257350027561187744140625f * n.x;\n    float _9426 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9433 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9442 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9449 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9462 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9469 = 8 + int(_9315.w);\n    float _9496;\n    float _9509;\n    float _9523;\n    for (int k = 0; k < _9469; k++)\n    {\n        float _9482 = float(k & 1);\n        float _9486 = float((k >> 1) & 1);\n        float _9490 = float((k >> 2) & 1);\n        if (_9482 > 0.5f)\n        {\n            _9496 = _9390.x;\n        }\n        else\n        {\n            _9496 = 1.0f - _9390.x;\n        }\n        if (_9486 > 0.5f)\n        {\n            _9509 = _9390.y;\n        }\n        else\n        {\n            _9509 = 1.0f - _9390.y;\n        }\n        if (_9490 > 0.5f)\n        {\n            _9523 = _9390.z;\n        }\n        else\n        {\n            _9523 = 1.0f - _9390.z;\n        }\n        float _9533 = (_9496 * _9509) * _9523;\n        if (!(_9533 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9546 = min(_9386 + float3(_9482, _9486, _9490), _9377);\n        int _9566 = int(((_9310.x + _9546.x) + (_9305.x * (_9546.y + (_9305.y * _9546.z)))) + 0.5f);\n        float2 _9581 = float2(float(_9566 % _9406) * 10.0f, 1024.0f + (float(_9566 / _9406) * 11.0f));\n        float2 param_4 = _9581 + float2(9.5f, 10.5f);\n        float4 _9589 = fa_gi_fetch(param_4);\n        bool _9592 = _9589.y < 0.5f;\n        bool _9601;\n        if (!_9592)\n        {\n            _9601 = _9589.x > _9315.y;\n        }\n        else\n        {\n            _9601 = _9592;\n        }\n        if (_9601)\n        {\n            continue;\n        }\n        float3 _9613 = _9401 - (_9340 + (_9546 * _9333));\n        float _9616 = length(_9613);\n        float3 _9622 = _9613 / max(_9616, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9632 = max(9.9999997473787516355514526367188e-05f, (dot(-_9622, n) + 1.0f) * 0.5f);\n        float w = _9533 * (_9632 * _9632);\n        float3 param_5 = _9622;\n        float2 param_6 = (_9581 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9651 = fa_gi_fetch(param_6);\n        float _9658 = _9616 / max(_9310.z, 9.9999997473787516355514526367188e-05f);\n        float _9661 = _9651.x;\n        if (_9658 > _9661)\n        {\n            float _9674 = max(_9651.y - (_9661 * _9661), 0.0f);\n            float _9679 = _9658 - _9661;\n            float _9688 = _9674 / max(_9674 + (_9679 * _9679), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9688 * _9688) * _9688);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9581 + float2(0.5f, 10.5f);\n        float2 param_8 = _9581 + float2(1.5f, 10.5f);\n        float2 param_9 = _9581 + float2(2.5f, 10.5f);\n        float2 param_10 = _9581 + float2(3.5f, 10.5f);\n        float2 param_11 = _9581 + float2(4.5f, 10.5f);\n        float2 param_12 = _9581 + float2(5.5f, 10.5f);\n        float2 param_13 = _9581 + float2(6.5f, 10.5f);\n        float2 param_14 = _9581 + float2(7.5f, 10.5f);\n        float2 param_15 = _9581 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9411)) + (fa_gi_fetch(param_9).xyz * _9415)) + (fa_gi_fetch(param_10).xyz * _9419)) + (fa_gi_fetch(param_11).xyz * _9426)) + (fa_gi_fetch(param_12).xyz * _9433)) + (fa_gi_fetch(param_13).xyz * _9442)) + (fa_gi_fetch(param_14).xyz * _9449)) + (fa_gi_fetch(param_15).xyz * _9462)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9362 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9811;\n    if (_683_fa_gi.z > 0.5f)\n    {\n        _9811 = _9315.x;\n    }\n    else\n    {\n        _9811 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9310.w * _9811);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9835 = normalize(_683_fa_camera_pos.xyz - fa_world_pos);\n    int _9840 = int(_683_fa_gi.x + 0.5f);\n    int _9845 = int(_683_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9845) && (k < 8); k++)\n    {\n        int param = _9840 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9835;\n        float3 _9870 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9875 = param_3 * left;\n        acc += (_9870 * _9875);\n        left -= _9875;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_683_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9904 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9904;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_683_fa_gi_px.x > 0.5f)\n    {\n        float4 _9946 = float4(fa_world_pos, 1.0f);\n        float2 _9965 = float2(dot(_683_fa_ct_vpx, _9946), dot(_683_fa_ct_vpy, _9946)) / max(dot(_683_fa_ct_vpw, _9946), 9.9999997473787516355514526367188e-05f).xx;\n        float _9974;\n        if (_683_fa_ct_a.y > 0.5f)\n        {\n            _9974 = (_9965.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9974 = 0.5f - (_9965.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9965.x * 0.5f) + 0.5f, _9974) * _683_fa_ct_a.zw), int2(0, 0), int2(_683_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_683_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _683_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_683_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_683_fa_cl_info.x) + int(_683_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_683_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6924;\n    if (fa_lm.z > 0.5f)\n    {\n        _6924 = 0.0f;\n    }\n    else\n    {\n        _6924 = 1.0f - clamp(_683_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6935 = _6924 < 1.0f;\n    bool _6941;\n    if (_6935)\n    {\n        int param = li;\n        _6941 = fa_light_baked(param);\n    }\n    else\n    {\n        _6941 = _6935;\n    }\n    return _6941 ? _6924 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _827_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _827_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _946 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _959 = (c - (ru * hx)) - p;\n        float3 _965 = ru * (2.0f * hx);\n        float _971 = max(dot(_965, _965), 9.9999999392252902907785028219223e-09f);\n        float _975 = dot(_959, _965);\n        float t = clamp((-_975) / _971, 0.0f, 1.0f);\n        if (_946)\n        {\n            float _990 = dot(r, _965);\n            float _996 = _971 - (_990 * _990);\n            if (abs(_996) > (9.9999997473787516355514526367188e-06f * _971))\n            {\n                t = clamp(((dot(r, _959) * _990) - _975) / _996, 0.0f, 1.0f);\n            }\n        }\n        return (p + _959) + (_965 * t);\n    }\n    float3 q = p;\n    float _1028 = dot(r, axis);\n    bool _1036;\n    if (_946)\n    {\n        _1036 = abs(_1028) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1036 = _946;\n    }\n    if (_1036)\n    {\n        float _1046 = dot(c - p, axis) / _1028;\n        if (_1046 > 0.0f)\n        {\n            q = p + (r * _1046);\n        }\n    }\n    float3 _1059 = q - c;\n    float2 xy = float2(dot(_1059, ru), dot(_1059, uu));\n    if (shape > 0.5f)\n    {\n        float _1074 = length(xy);\n        if (_1074 > hx)\n        {\n            xy *= (hx / _1074);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _713 = abs(d);\n    float _715 = _713.x;\n    float _717 = _713.y;\n    bool _718 = _715 >= _717;\n    bool _726;\n    if (_718)\n    {\n        _726 = _715 >= _713.z;\n    }\n    else\n    {\n        _726 = _718;\n    }\n    int _727;\n    if (_726)\n    {\n        _727 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _741;\n        if (_717 >= _713.z)\n        {\n            _741 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _741 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _727 = _741;\n    }\n    return _727;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _866 = dot(d, right);\n    float _870 = dot(d, up);\n    float _881;\n    if (((_866 * _866) + (_870 * _870)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _881 = atan2(_870, _866) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _881 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_881 - floor(_881)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1112 = fa_light_base(param);\n    bool _1116 = _683_fa_ambient.w > 4.5f;\n    int param_1 = _1112;\n    float4 _1120 = fa_light_texel(param_1);\n    int param_2 = _1112 + 1;\n    float4 _1125 = fa_light_texel(param_2);\n    float _1128 = _1125.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1140 = _1116 && (_1128 > 2.5f);\n    fa_light_is_area = _1140;\n    bool _1142 = _1128 < 0.5f;\n    float3 l;\n    if (_1142)\n    {\n        l = normalize(_1120.xyz);\n        if (_1116)\n        {\n            int param_3 = _1112 + 6;\n            float4 _1156 = fa_light_texel(param_3);\n            if (_1156.z > 0.5f)\n            {\n                int param_4 = _1112 + 4;\n                float4 _1166 = fa_light_texel(param_4);\n                int param_5 = _1112 + 5;\n                float4 _1171 = fa_light_texel(param_5);\n                float2 param_6 = _1156.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1166.xyz) * _1166.w, (-dot(world_pos, _1171.xyz)) * _1171.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1201 = _1120.xyz;\n        float3 _1203 = _1201 - world_pos;\n        float3 to_light = _1203;\n        float _1206 = length(_1203);\n        float reach = _1206;\n        bool front = true;\n        if (_1140)\n        {\n            int param_8 = _1112 + 7;\n            reach = max(_1206 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1112 + 4;\n            float4 _1230 = fa_light_texel(param_9);\n            int param_10 = _1112 + 5;\n            float4 _1235 = fa_light_texel(param_10);\n            int param_11 = _1112 + 6;\n            float4 _1240 = fa_light_texel(param_11);\n            float _1241 = _1240.w;\n            int param_12 = _1112 + 2;\n            float3 _1248 = normalize(fa_light_texel(param_12).xyz);\n            bool _1250 = _1241 > 1.5f;\n            bool _1258;\n            if (!_1250)\n            {\n                _1258 = dot(_1248, to_light) < 0.0f;\n            }\n            else\n            {\n                _1258 = _1250;\n            }\n            front = _1258;\n            float3 r = 0.0f.xxx;\n            float3 _1267 = _683_fa_camera_pos.xyz - world_pos;\n            bool _1271 = dot(n, n) > 0.5f;\n            bool _1279;\n            if (_1271)\n            {\n                _1279 = dot(_1267, _1267) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1279 = _1271;\n            }\n            if (_1279)\n            {\n                r = reflect(-normalize(_1267), normalize(n));\n            }\n            float3 param_13 = _1201;\n            float3 param_14 = _1248;\n            float3 param_15 = _1230.xyz;\n            float3 param_16 = _1235.xyz;\n            float param_17 = _1230.w;\n            float param_18 = _1235.w;\n            float param_19 = _1241;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1315 = length(to_light);\n        dist = _1315;\n        l = to_light / max(_1315, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1329 = reach / max(_1120.w, 0.001000000047497451305389404296875f);\n        float _1335 = clamp(1.0f - (_1329 * _1329), 0.0f, 1.0f);\n        float _1337;\n        if (front)\n        {\n            _1337 = _1335 * _1335;\n        }\n        else\n        {\n            _1337 = 0.0f;\n        }\n        atten = _1337;\n        bool _1348 = _1128 < 2.5f;\n        if ((_1128 > 1.5f) && _1348)\n        {\n            int param_22 = _1112 + 2;\n            float4 _1356 = fa_light_texel(param_22);\n            float _1366 = _1356.w;\n            int param_23 = _1112 + 3;\n            float4 _1371 = fa_light_texel(param_23);\n            float _1372 = _1371.x;\n            float cos_inner = _1372;\n            if (_1372 > 1.5f)\n            {\n                cos_inner = lerp(_1366, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1366, cos_inner, dot(-l, normalize(_1356.xyz)));\n        }\n        if (_1116 && (_1128 < 1.5f))\n        {\n            int param_24 = _1112 + 6;\n            float4 _1396 = fa_light_texel(param_24);\n            if (_1396.z > 0.5f)\n            {\n                float3 _1404 = -to_light;\n                int param_25 = _1112 + 4;\n                int param_26 = _1112 + 5;\n                float3 _1418 = fa_light_texel(param_25).xyz;\n                float3 _1422 = fa_light_texel(param_26).xyz;\n                float3 _1431 = float3(dot(_1404, _1418), dot(_1404, _1422), dot(_1404, cross(_1418, _1422)));\n                float3 param_27 = _1431;\n                int _1435 = fa_cube_face(param_27);\n                int param_28 = _1435;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1462 = float2(dot(_1431, cross(param_29, param_30)), dot(_1431, param_30)) / max(dot(_1431, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1466 = _1435 / 3;\n                float2 param_31 = _1396.xy + (float2(float(_1435 - (_1466 * 3)), float(_1466)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1462.x), 0.5f - (0.5f * _1462.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1112 + 7;\n            float4 _1496 = fa_light_texel(param_33);\n            if (_1496.z > 0.5f)\n            {\n                int param_34 = _1112 + 2;\n                int param_35 = _1112 + 4;\n                int param_36 = _1112 + 5;\n                float2 param_37 = _1496.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1116 && _1348)\n            {\n                int param_42 = _1112 + 6;\n                float4 _1543 = fa_light_texel(param_42);\n                int param_43 = _1112 + 7;\n                float4 _1548 = fa_light_texel(param_43);\n                bool _1551 = _1543.z > 0.5f;\n                bool _1558;\n                if (!_1551)\n                {\n                    _1558 = _1548.z > 0.5f;\n                }\n                else\n                {\n                    _1558 = _1551;\n                }\n                if (_1558)\n                {\n                    int param_44 = _1112 + 2;\n                    float4 _1565 = fa_light_texel(param_44);\n                    float3 _1569 = normalize(_1565.xyz);\n                    int param_45 = _1112 + 4;\n                    float4 _1574 = fa_light_texel(param_45);\n                    int param_46 = _1112 + 5;\n                    float4 _1579 = fa_light_texel(param_46);\n                    if (_1551)\n                    {\n                        float3 _1587 = -to_light;\n                        float _1594 = _1565.w;\n                        float _1610 = 0.5f / max(dot(_1587, _1569) * (sqrt(max(1.0f - (_1594 * _1594), 0.0f)) / max(_1594, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1543.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1587, _1574.xyz) * _1610), 0.5f - (dot(_1587, _1579.xyz) * _1610));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1548.z > 0.5f)\n                    {\n                        float2 param_49 = _1548.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1569;\n                        float3 param_52 = _1574.xyz;\n                        float3 param_53 = _1579.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11212 = _1125.xyz * atten;\n    if (_1116)\n    {\n        _11212 *= fa_light_tint;\n    }\n    int _1679;\n    if (_1142)\n    {\n        _1679 = 0;\n    }\n    else\n    {\n        _1679 = ((_1128 > 1.5f) && (_1128 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11223 = { l, _11212, atten, 1.0f, dist, _1679 };\n    return _11223;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2405;\n    if (i == 0)\n    {\n        _2405 = _2415_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2421;\n        if (i == 1)\n        {\n            _2421 = _2415_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2429;\n            if (i == 2)\n            {\n                _2429 = _2415_fa_shadow_split.z;\n            }\n            else\n            {\n                _2429 = _2415_fa_shadow_split.w;\n            }\n            _2421 = _2429;\n        }\n        _2405 = _2421;\n    }\n    return _2405;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2462 = fa_shadow_depth(param, param_1);\n    float _2466;\n    if (conv.x < 0.5f)\n    {\n        _2466 = _2462;\n    }\n    else\n    {\n        _2466 = (conv.y * conv.z) / (conv.z - (_2462 * (conv.z - conv.y)));\n    }\n    return _2466;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2512 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2518 = float2(cos(_2512), sin(_2512));\n    float2 dir = _2518;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2527;\n        if (k < 0.0f)\n        {\n            _2527 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2527 = k;\n        }\n        float _2546 = clamp((_2527 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2565 = sqrt((float(i) + 0.5f) * 0.0625f) * _2546;\n            float2 param_3 = uv + (dir * (_2415_fa_shadow_bias.zw * _2565));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2579 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2579 < (zr - (_2565 * plane)))\n            {\n                sum += _2579;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2607 = sum / cnt;\n        float _2617;\n        if (k < 0.0f)\n        {\n            _2617 = (-k) / max(_2607, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2617 = k;\n        }\n        radius = clamp(((max(zr - _2607, 0.0f) * unit) * _2617) / texel_m, 1.5f, 16.0f);\n        dir = _2518;\n    }\n    float lit = 0.0f;\n    int _2643 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2643; i_1++)\n    {\n        float _2662 = sqrt((float(i_1) + 0.5f) / float(_2643)) * radius;\n        float2 param_7 = uv + (dir * (_2415_fa_shadow_bias.zw * _2662));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2662 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2643);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2708 = max(_2415_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2713 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2719 = sqrt(1.0f - (_2713 * _2713));\n    float _2727 = min(_2719 / max(_2713, 0.20000000298023223876953125f), 4.0f);\n    float _2732;\n    if (_2415_fa_shadow_bias.y > 0.0f)\n    {\n        _2732 = _2415_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2732 = 1.5f * _2415_fa_shadow_info[ci].x;\n    }\n    float4 _2757 = mul(float4(world + (n * (_2732 * _2719)), 1.0f), _2415_fa_shadow_mat[ci]);\n    float _2764 = _2757.x;\n    bool _2767 = _2764 < _2415_fa_shadow_rect[ci].x;\n    bool _2776;\n    if (!_2767)\n    {\n        _2776 = _2764 > _2415_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2776 = _2767;\n    }\n    bool _2785;\n    if (!_2776)\n    {\n        _2785 = _2757.y < _2415_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2785 = _2776;\n    }\n    bool _2794;\n    if (!_2785)\n    {\n        _2794 = _2757.y > _2415_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2794 = _2785;\n    }\n    bool _2801;\n    if (!_2794)\n    {\n        _2801 = _2757.z > 1.0f;\n    }\n    else\n    {\n        _2801 = _2794;\n    }\n    if (_2801)\n    {\n        return -1.0f;\n    }\n    float _2809;\n    if (_2415_fa_shadow_bias.x > 0.0f)\n    {\n        _2809 = _2415_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2809 = 1.5f * _2415_fa_shadow_info[ci].x;\n    }\n    float2 param = _2757.xy;\n    float4 param_1 = _2415_fa_shadow_rect[ci];\n    float param_2 = _2757.z - ((_2809 * (1.0f + (0.5f * _2727))) / _2708);\n    float param_3 = _2415_fa_shadow_info[ci].x;\n    float param_4 = _2708;\n    float param_5 = _2708 * 0.25f;\n    float param_6 = ((_2415_fa_shadow_info[ci].x * min(_2727, 3.0f)) * 0.5f) / _2708;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2415_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2415_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_683_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3187 = int(_2415_fa_shadow_cfg.x + 0.5f);\n    if (_3187 < 1)\n    {\n        return 1.0f;\n    }\n    float _3202 = dot(world - _2415_fa_shadow_eye.xyz, _2415_fa_shadow_fwd.xyz);\n    int param = _3187 - 1;\n    if (_3202 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3214 = _3187 > 1;\n    bool _3221;\n    if (_3214)\n    {\n        _3221 = _3202 > _2415_fa_shadow_split.x;\n    }\n    else\n    {\n        _3221 = _3214;\n    }\n    if (_3221)\n    {\n        ci = 1;\n    }\n    bool _3225 = _3187 > 2;\n    bool _3232;\n    if (_3225)\n    {\n        _3232 = _3202 > _2415_fa_shadow_split.y;\n    }\n    else\n    {\n        _3232 = _3225;\n    }\n    if (_3232)\n    {\n        ci = 2;\n    }\n    bool _3236 = _3187 > 3;\n    bool _3243;\n    if (_3236)\n    {\n        _3243 = _3202 > _2415_fa_shadow_split.z;\n    }\n    else\n    {\n        _3243 = _3236;\n    }\n    if (_3243)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3254 = min(_3187, 4);\n    float _3295;\n    for (int c = ci; c < _3254; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3274 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3274;\n            break;\n        }\n        if (_3274 < 0.0f)\n        {\n            continue;\n        }\n        s = _3274;\n        ci = c;\n        if (_2415_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3295 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3295 = _2415_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3314 = _2415_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3295, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3202 - (fa_shadow_split_at(param_7) - _3314)) / _3314, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3346;\n        if ((ci + 1) < _3187)\n        {\n            _3346 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3346 = 1.0f;\n        }\n        s = lerp(s, _3346, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3454 = _683_fa_ct_b.y > 0.5f;\n    bool _3460;\n    if (_3454)\n    {\n        _3460 = _683_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3460 = _3454;\n    }\n    if (_3460)\n    {\n        float _3474 = dot(_683_fa_ct_fwd.xyz, fa_world_pos) + _683_fa_ct_fwd.w;\n        float4 _3482 = float4(fa_world_pos, 1.0f);\n        float _3488 = dot(_683_fa_ct_vpw, _3482);\n        if (_3488 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3507 = float2(dot(_683_fa_ct_vpx, _3482), dot(_683_fa_ct_vpy, _3482)) / _3488.xx;\n            float _3512 = (_3507.x * 0.5f) + 0.5f;\n            float _3516;\n            if (_683_fa_ct_a.y > 0.5f)\n            {\n                _3516 = (_3507.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3516 = 0.5f - (_3507.y * 0.5f);\n            }\n            bool _3532 = _3512 >= 0.0f;\n            bool _3538;\n            if (_3532)\n            {\n                _3538 = _3512 < 1.0f;\n            }\n            else\n            {\n                _3538 = _3532;\n            }\n            bool _3544;\n            if (_3538)\n            {\n                _3544 = _3516 >= 0.0f;\n            }\n            else\n            {\n                _3544 = _3538;\n            }\n            bool _3550;\n            if (_3544)\n            {\n                _3550 = _3516 < 1.0f;\n            }\n            else\n            {\n                _3550 = _3544;\n            }\n            if (_3550)\n            {\n                float4 _3575 = fa_screen_tex.Load(int3(clamp(int2(float2(_3512, _3516) * _683_fa_ct_a.zw), int2(0, 0), int2(_683_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3578 = _3575.w > 0.5f;\n                bool _3594;\n                if (_3578)\n                {\n                    _3594 = abs(_3474 - _3575.x) <= (((0.00200000009499490261077880859375f * _3474) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3594 = _3578;\n                }\n                if (_3594)\n                {\n                    rt_hit = true;\n                    rt_vis = _3575.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3601 = !rt_hit;\n    bool _3608;\n    if (!_3601)\n    {\n        _3608 = _683_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3608 = _3601;\n    }\n    if (_3608)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3624;\n        if (_683_fa_ct_b.z > 0.5f)\n        {\n            _3624 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3624 = rt_vis;\n        }\n        return _3624;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3647 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3650 = _3647.w > 0.5f;\n    bool _3660;\n    if (_3650)\n    {\n        _3660 = abs(d - _3647.x) <= tol;\n    }\n    else\n    {\n        _3660 = _3650;\n    }\n    if (_3660)\n    {\n        best = min(best, mod(floor(_3647.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2867 = _683_fa_pbr.z < 0.5f;\n    bool _2874;\n    if (!_2867)\n    {\n        _2874 = _2415_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2874 = _2867;\n    }\n    if (_2874)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2415_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2887 = fa_light_texel(param);\n    float _2888 = _2887.x;\n    if (_2888 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2897 = int(_2888 + 0.5f);\n    int param_1 = _2897;\n    float4 _2901 = fa_light_texel(param_1);\n    int param_2 = _2897 + 1;\n    float4 _2906 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2909 = _2901.y;\n    if (_2909 > 0.0f)\n    {\n        float _2926 = 1.0f - smoothstep(0.75f * _2909, _2909, length(world - _2415_fa_shadow_eye.xyz));\n        fade = _2926;\n        if (_2926 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2901.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2950 = (_2897 + 2) + (face * 6);\n    int param_4 = _2950;\n    int param_5 = _2950 + 1;\n    int param_6 = _2950 + 3;\n    float4 _2964 = fa_light_texel(param_6);\n    int param_7 = _2950 + 4;\n    float4 _2969 = fa_light_texel(param_7);\n    int param_8 = _2950 + 5;\n    float4 _2974 = fa_light_texel(param_8);\n    float _2986 = _2974.x * max(dot(_2964, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2991 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3014 = clamp(dot(n, _2964.xyz), -1.0f, 1.0f);\n    float _3033 = min(sqrt(1.0f - (_3014 * _3014)) / max(abs(dot(n, world - lpos)) / max(dot(_2964, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3036 = _2906.y;\n    float _3038;\n    if (_3036 > 0.0f)\n    {\n        _3038 = _3036;\n    }\n    else\n    {\n        _3038 = 1.5f * _2986;\n    }\n    float4 _3058 = float4(world + (n * (_3038 * sqrt(1.0f - (_2991 * _2991)))), 1.0f);\n    float _3062 = dot(_2964, _3058);\n    float _3065 = _2974.y;\n    if (_3062 < _3065)\n    {\n        return 1.0f;\n    }\n    float2 _3080 = float2(dot(fa_light_texel(param_4), _3058), dot(fa_light_texel(param_5), _3058)) / _3062.xx;\n    float _3082 = _3080.x;\n    bool _3085 = _3082 < _2969.x;\n    bool _3094;\n    if (!_3085)\n    {\n        _3094 = _3082 > _2969.z;\n    }\n    else\n    {\n        _3094 = _3085;\n    }\n    bool _3103;\n    if (!_3094)\n    {\n        _3103 = _3080.y < _2969.y;\n    }\n    else\n    {\n        _3103 = _3094;\n    }\n    bool _3112;\n    if (!_3103)\n    {\n        _3112 = _3080.y > _2969.w;\n    }\n    else\n    {\n        _3112 = _3103;\n    }\n    if (_3112)\n    {\n        return 1.0f;\n    }\n    float _3118 = _2906.x;\n    float _3120;\n    if (_3118 > 0.0f)\n    {\n        _3120 = _3118;\n    }\n    else\n    {\n        _3120 = 1.5f * _2986;\n    }\n    float2 param_9 = _3080;\n    float4 param_10 = _2969;\n    float param_11 = _3062 - (_3120 * (1.0f + (0.5f * _3033)));\n    float param_12 = _2986;\n    float param_13 = 1.0f;\n    float param_14 = _2974.z * 0.25f;\n    float param_15 = (_2986 * min(_3033, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3065, _2974.z);\n    int param_17 = int(_2901.z + 0.5f);\n    float param_18 = _2901.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3680 = _683_fa_ct_b.w > 0.5f;\n    bool _3686;\n    if (_3680)\n    {\n        _3686 = _683_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3686 = _3680;\n    }\n    bool _3692;\n    if (_3686)\n    {\n        _3692 = _2415_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3692 = _3686;\n    }\n    if (_3692)\n    {\n        int param = (int(_2415_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3704 = fa_light_texel(param);\n        float _3705 = _3704.z;\n        if (_3705 > 0.5f)\n        {\n            traced = true;\n            float _3718 = dot(_683_fa_ct_fwd.xyz, world) + _683_fa_ct_fwd.w;\n            float _3724 = ((0.00200000009499490261077880859375f * _3718) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3730 = float4(world, 1.0f);\n            float _3735 = dot(_683_fa_ct_vpw, _3730);\n            if (_3735 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3752 = float2(dot(_683_fa_ct_vpx, _3730), dot(_683_fa_ct_vpy, _3730)) / _3735.xx;\n                float _3757 = (_3752.x * 0.5f) + 0.5f;\n                float _3761;\n                if (_683_fa_ct_a.y > 0.5f)\n                {\n                    _3761 = (_3752.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3761 = 0.5f - (_3752.y * 0.5f);\n                }\n                bool _3777 = _3757 >= 0.0f;\n                bool _3783;\n                if (_3777)\n                {\n                    _3783 = _3757 < 1.0f;\n                }\n                else\n                {\n                    _3783 = _3777;\n                }\n                bool _3789;\n                if (_3783)\n                {\n                    _3789 = _3761 >= 0.0f;\n                }\n                else\n                {\n                    _3789 = _3783;\n                }\n                bool _3795;\n                if (_3789)\n                {\n                    _3795 = _3761 < 1.0f;\n                }\n                else\n                {\n                    _3795 = _3789;\n                }\n                if (_3795)\n                {\n                    int2 _3802 = int2(_683_fa_ct_a.zw);\n                    int2 _3813 = clamp(int2(float2(_3757, _3761) * _683_fa_ct_a.zw), int2(0, 0), _3802 - int2(1, 1));\n                    float _3817;\n                    if (_3705 < 1.5f)\n                    {\n                        _3817 = 1.0f;\n                    }\n                    else\n                    {\n                        _3817 = (_3705 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3832 = fa_screen_tex.Load(int3(_3813, 0));\n                    bool _3835 = _3832.w > 0.5f;\n                    bool _3845;\n                    if (_3835)\n                    {\n                        _3845 = abs(_3718 - _3832.x) <= _3724;\n                    }\n                    else\n                    {\n                        _3845 = _3835;\n                    }\n                    if (_3845)\n                    {\n                        best = mod(floor(_3832.z / _3817), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3813 + int2(-1, -1);\n                        int2 param_2 = _3802;\n                        float param_3 = _3718;\n                        float param_4 = _3724;\n                        float param_5 = _3817;\n                        float param_6 = best;\n                        float _3871 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3871;\n                        int2 param_7 = _3813 + int2(0, -1);\n                        int2 param_8 = _3802;\n                        float param_9 = _3718;\n                        float param_10 = _3724;\n                        float param_11 = _3817;\n                        float param_12 = _3871;\n                        float _3886 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3886;\n                        int2 param_13 = _3813 + int2(1, -1);\n                        int2 param_14 = _3802;\n                        float param_15 = _3718;\n                        float param_16 = _3724;\n                        float param_17 = _3817;\n                        float param_18 = _3886;\n                        float _3901 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3901;\n                        int2 param_19 = _3813 + int2(-1, 0);\n                        int2 param_20 = _3802;\n                        float param_21 = _3718;\n                        float param_22 = _3724;\n                        float param_23 = _3817;\n                        float param_24 = _3901;\n                        float _3916 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3916;\n                        int2 param_25 = _3813 + int2(1, 0);\n                        int2 param_26 = _3802;\n                        float param_27 = _3718;\n                        float param_28 = _3724;\n                        float param_29 = _3817;\n                        float param_30 = _3916;\n                        float _3931 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3931;\n                        int2 param_31 = _3813 + int2(-1, 1);\n                        int2 param_32 = _3802;\n                        float param_33 = _3718;\n                        float param_34 = _3724;\n                        float param_35 = _3817;\n                        float param_36 = _3931;\n                        float _3946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3946;\n                        int2 param_37 = _3813 + int2(0, 1);\n                        int2 param_38 = _3802;\n                        float param_39 = _3718;\n                        float param_40 = _3724;\n                        float param_41 = _3817;\n                        float param_42 = _3946;\n                        float _3961 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3961;\n                        int2 param_43 = _3813 + int2(1, 1);\n                        int2 param_44 = _3802;\n                        float param_45 = _3718;\n                        float param_46 = _3724;\n                        float param_47 = _3817;\n                        float param_48 = _3961;\n                        float _3976 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3976;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3979 = !traced;\n    bool _3986;\n    if (!_3979)\n    {\n        _3986 = _683_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3986 = _3979;\n    }\n    if (_3986)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6138 = _683_fa_ct_a.x < 0.5f;\n    bool _6145;\n    if (!_6138)\n    {\n        _6145 = _2415_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6145 = _6138;\n    }\n    if (_6145)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2415_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6158 = fa_light_texel(param);\n    float _6159 = _6158.y;\n    float len = _6159;\n    if (_6159 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6171 = length(world - _683_fa_camera_pos.xyz);\n    float _6180 = 1.0f - smoothstep(0.5f * _683_fa_ct_b.x, _683_fa_ct_b.x, _6171);\n    if (_6180 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6186 = len;\n    float _6189 = min(_6186, 0.89999997615814208984375f * dist);\n    len = _6189;\n    float _6194 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6171);\n    float _6199 = _6194 + (0.5f * _6189);\n    float3 _6205 = world + (gn * _6194);\n    float _6207 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6268;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6222 = (float(k) + _6207) * 0.083333335816860198974609375f;\n        float3 _6230 = _6205 + (l * (_6222 * len));\n        float4 _6236 = float4(_6230, 1.0f);\n        float _6241 = dot(_683_fa_ct_vpw, _6236);\n        if (_6241 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6259 = float2(dot(_683_fa_ct_vpx, _6236), dot(_683_fa_ct_vpy, _6236)) / _6241.xx;\n        float _6263 = _6259.x * 0.5f;\n        float _6264 = _6263 + 0.5f;\n        if (_683_fa_ct_a.y > 0.5f)\n        {\n            _6268 = (_6259.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6268 = 0.5f - (_6259.y * 0.5f);\n        }\n        bool _6284 = _6264 < 0.0f;\n        bool _6291;\n        if (!_6284)\n        {\n            _6291 = _6264 >= 1.0f;\n        }\n        else\n        {\n            _6291 = _6284;\n        }\n        bool _6298;\n        if (!_6291)\n        {\n            _6298 = _6268 < 0.0f;\n        }\n        else\n        {\n            _6298 = _6291;\n        }\n        bool _6305;\n        if (!_6298)\n        {\n            _6305 = _6268 >= 1.0f;\n        }\n        else\n        {\n            _6305 = _6298;\n        }\n        if (_6305)\n        {\n            break;\n        }\n        float4 _6329 = fa_screen_tex.Load(int3(clamp(int2(float2(_6264, _6268) * _683_fa_ct_a.zw), int2(0, 0), int2(_683_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6329.w < 0.5f)\n        {\n            continue;\n        }\n        float _6347 = (dot(_683_fa_ct_fwd.xyz, _6230) + _683_fa_ct_fwd.w) - _6329.x;\n        if ((_6347 > _6194) && (_6347 < _6199))\n        {\n            occ = max(occ, (1.0f - (_6222 * _6222)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6264, 0.5f - _6263), min(_6268, 1.0f - _6268))));\n        }\n    }\n    return 1.0f - (occ * _6180);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7009 = fa_baked_keep(param);\n    if (_7009 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11293 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11293;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7035 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11295 = _7035.color;\n    float _11296 = _7035.attenuation;\n    float _11297 = _7035.shadow;\n    bool _7038 = _7035.type == 0;\n    if (_7038 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7035.direction;\n        float _7049 = fa_shadow_factor(param_5, param_6);\n        _11297 = _7049;\n        _11295 *= _7049;\n    }\n    else\n    {\n        bool _7060 = _7035.type != 0;\n        bool _7066;\n        if (_7060)\n        {\n            _7066 = _11296 > 0.0f;\n        }\n        else\n        {\n            _7066 = _7060;\n        }\n        if (_7066)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7035.direction;\n            float _7085 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11297 = _7085;\n            _11295 *= _7085;\n        }\n    }\n    bool _7095 = _683_fa_ct_a.x > 0.5f;\n    bool _7101;\n    if (_7095)\n    {\n        _7101 = _11296 > 0.0f;\n    }\n    else\n    {\n        _7101 = _7095;\n    }\n    if (_7101)\n    {\n        float _7108;\n        if (_7038)\n        {\n            _7108 = 1000000000.0f;\n        }\n        else\n        {\n            _7108 = _7035._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7035.direction;\n        float param_18 = _7108;\n        float _7126 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11297 *= _7126;\n        _11295 *= _7126;\n    }\n    float _7139 = _11296;\n    float _7140 = _7139 * _7009;\n    _11296 = _7140;\n    float3 _7144 = _11295;\n    float3 _7145 = _7144 * _7009;\n    _11295 = _7145;\n    LightSample _11312 = { _7035.direction, _7145, _7140, _11297, _7035._distance, _7035.type };\n    return _11312;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7179 = v - (n * dot(v, n));\n    float3 t = _7179;\n    float _7183 = dot(_7179, _7179);\n    float l2 = _7183;\n    if (_7183 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7193;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7193 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7193 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7193;\n        l2 = dot(_7193, _7193);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7580;\n    if ((j == 0) || (j == 7))\n    {\n        _7580 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7590;\n        if ((j == 3) || (j == 4))\n        {\n            _7590 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7590 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7580 = _7590;\n    }\n    float _7611;\n    if ((j == 1) || (j == 2))\n    {\n        _7611 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7620;\n        if ((j == 5) || (j == 6))\n        {\n            _7620 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7620 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7611 = _7620;\n    }\n    return (pc + (ex * _7580)) + (ey * _7611);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7228 = dot(a, a);\n    float _7232 = dot(b, b);\n    if ((_7228 < 1.0000000195414813782625560981111e-24f) || (_7232 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7246 = a * rsqrt(_7228);\n    float3 _7251 = b * rsqrt(_7232);\n    float _7255 = dot(_7246, _7251);\n    float _7258 = abs(_7255);\n    float g = (((((((((((0.0416471660137176513671875f * _7258) - 0.1924748718738555908203125f) * _7258) + 0.4179156124591827392578125f) * _7258) - 0.616057217121124267578125f) * _7258) + 0.777722418308258056640625f) * _7258) - 0.999542415142059326171875f) * _7258) + 1.570791721343994140625f;\n    if (_7255 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7255 * _7255), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7246, _7251) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7315 = a.z > 0.0f;\n    bool _7319 = b.z > 0.0f;\n    if (_7315 && _7319)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7315 != _7319)\n        {\n            float3 _7354 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7354.z = 0.0f;\n            if (_7315)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7354;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7354;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7354;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7354;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7403 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7429 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7455 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7481 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7403;\n    float3 param_1 = _7429;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7429;\n    float3 param_7 = _7455;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7455;\n    float3 param_13 = _7481;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7481;\n    float3 param_19 = _7403;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7649 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7667;\n    for (int k = 0; k < (2 * _7649); k++)\n    {\n        bool _7664 = k >= _7649;\n        if (_7664)\n        {\n            _7667 = k - _7649;\n        }\n        else\n        {\n            _7667 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7649 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7713 = 2 * _7667;\n            int param_4 = _7713 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7713 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7713 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7750 = _7664.xxxx;\n        float4 param_16 = float4(_7750.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7750.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7750.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7750.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7761 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7664)\n        {\n            float2 _11565 = sum;\n            _11565.y = _11565.y + _7761;\n            sum = _11565;\n        }\n        else\n        {\n            float2 _11568 = sum;\n            _11568.x = _11568.x + _7761;\n            sum = _11568;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7785 = fa_light_base(param);\n    int param_1 = _7785;\n    int param_2 = _7785 + 1;\n    int param_3 = _7785 + 2;\n    int param_4 = _7785 + 4;\n    float4 _7807 = fa_light_texel(param_4);\n    int param_5 = _7785 + 5;\n    float4 _7812 = fa_light_texel(param_5);\n    int param_6 = _7785 + 6;\n    float4 _7817 = fa_light_texel(param_6);\n    float _7818 = _7817.w;\n    float3 _7823 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7825 = _7818 < 1.5f;\n    bool _7832;\n    if (_7825)\n    {\n        _7832 = dot(normalize(fa_light_texel(param_3).xyz), _7823) >= 0.0f;\n    }\n    else\n    {\n        _7832 = _7825;\n    }\n    if (_7832)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7841 = (_7818 > 0.5f) && _7825;\n    float _7845 = _7841 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7848 = _7807.xyz;\n    float _7850 = _7807.w;\n    float3 _7856 = _7812.xyz;\n    float _7858 = _7812.w;\n    float3 up = _7856 * (_7858 * _7845);\n    float _7864;\n    if (_7841)\n    {\n        _7864 = (3.1415927410125732421875f * _7850) * _7850;\n    }\n    else\n    {\n        _7864 = (4.0f * _7850) * _7858;\n    }\n    if (_7818 > 1.5f)\n    {\n        float3 _7890 = cross(_7848, -_7823);\n        float3 perp = _7890;\n        float _7894 = dot(_7890, _7890);\n        float3 _7897;\n        if (_7894 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7897 = perp * rsqrt(_7894);\n        }\n        else\n        {\n            _7897 = _7856;\n        }\n        perp = _7897;\n        up = _7897 * _7858;\n    }\n    float _7918 = max(_7864, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7928 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7928;\n    float3 param_10 = n;\n    float3 param_11 = _7823;\n    float3 param_12 = _7928;\n    float3 param_13 = n;\n    float3 param_14 = _7848 * (_7850 * _7845);\n    float3 param_15 = _7928;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7959 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7959;\n    float2 param_21 = _7959 + float2(64.0f, 0.0f);\n    float4 _7969 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7818;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7981 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7981.x) + (((f0 * _7969.x) + ((f90.xxx - f0) * _7969.y)) * _7981.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7823, _7823)) + _7918) / _7918) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5749 = 1.0f / alpha;\n    return ((2.0f + _5749) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5749)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5784 = max(dot(L.nc, l), 0.0f);\n    float _5790 = max(dot(L.nc, h), 0.0f);\n    float _5799 = ((_5790 * _5790) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5799) * _5799)) * (0.5f / max(lerp((2.0f * _5784) * L.coat_ndv, _5784 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5784)) * _5784;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8018;\n    if (L.sheen_on)\n    {\n        _8018 = L.sheen_scale;\n    }\n    else\n    {\n        _8018 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8018);\n    float3 _8031 = normalize(l + v);\n    int param = li;\n    float3 _8042 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8051 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8031), 0.0f);\n        float param_3 = _8051;\n        float param_4 = ndv;\n        result += ((L.sheen * _8042) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8051)) * _8051) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8031;\n        float param_8 = max(dot(v, _8031), 0.0f);\n        result += (_8042 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5652 = tdh / at;\n    float _5656 = bdh / ab;\n    float _5668 = ((_5652 * _5652) + (_5656 * _5656)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5668) * _5668);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5852 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5856 = max(_5852 * 0.25f, 1.0f);\n    float _5878 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5882 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5878) * pow(sqrt(max(1.0f - (_5878 * _5878), 0.0f)), _5852)) * (_5852 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5882) * pow(sqrt(max(1.0f - (_5882 * _5882), 0.0f)), _5856)) * (_5856 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5929 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5942 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6008 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6008) * _6008);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5942 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5929);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5942;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5942 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5929, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5929));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4914 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4917 = _4914.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4917 * _4917, exp2((-9.27999973297119140625f) * ndv)) * _4917) + _4914.y)) + _4914.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4345 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4352 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4359 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4365 = dot(bx.xyz, d);\n    float _4369 = dot(by.xyz, d);\n    float _4373 = dot(bz.xyz, d);\n    float _4379;\n    if (_4365 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4379 = (1.0f - _4345) / _4365;\n    }\n    else\n    {\n        float _4393;\n        if (_4365 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4393 = ((-1.0f) - _4345) / _4365;\n        }\n        else\n        {\n            _4393 = 1000000015047466219876688855040.0f;\n        }\n        _4379 = _4393;\n    }\n    float tx = _4379;\n    float _4410;\n    if (_4369 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4410 = (1.0f - _4352) / _4369;\n    }\n    else\n    {\n        float _4423;\n        if (_4369 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4423 = ((-1.0f) - _4352) / _4369;\n        }\n        else\n        {\n            _4423 = 1000000015047466219876688855040.0f;\n        }\n        _4410 = _4423;\n    }\n    float ty = _4410;\n    float _4439;\n    if (_4373 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4439 = (1.0f - _4359) / _4373;\n    }\n    else\n    {\n        float _4452;\n        if (_4373 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4452 = ((-1.0f) - _4359) / _4373;\n        }\n        else\n        {\n            _4452 = 1000000015047466219876688855040.0f;\n        }\n        _4439 = _4452;\n    }\n    float _4464 = tx;\n    float _4467 = (_4464 > 0.0f) ? _4464 : 1000000015047466219876688855040.0f;\n    tx = _4467;\n    float _4468 = ty;\n    float _4471 = (_4468 > 0.0f) ? _4468 : 1000000015047466219876688855040.0f;\n    ty = _4471;\n    float _4481 = min(_4467, min(_4471, (_4439 > 0.0f) ? _4439 : 1000000015047466219876688855040.0f));\n    if (_4481 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4497 = (fa_world_pos + (d * _4481)) - posw.xyz;\n    float3 _4502;\n    if (dot(_4497, _4497) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4502 = normalize(_4497);\n    }\n    else\n    {\n        _4502 = d;\n    }\n    return _4502;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4177;\n    if (lv == 0)\n    {\n        _4177 = 0.0f;\n    }\n    else\n    {\n        _4177 = res + 2.0f;\n    }\n    float _4187;\n    if (lv == 0)\n    {\n        _4187 = 0.0f;\n    }\n    else\n    {\n        _4187 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4177, _4187)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4233;\n    if (res > 64.5f)\n    {\n        _4233 = 5.0f;\n    }\n    else\n    {\n        _4233 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4248 = clamp(rough, 0.0f, 1.0f) * (_4233 - 1.0f);\n    int _4255 = int(min(floor(_4248), _4233 - 2.0f));\n    float _4260 = _4248 - float(_4255);\n    float3 param = d;\n    float2 _4264 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4255;\n    float2 param_4 = _4264;\n    float3 _4274 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4260 < 0.00200000009499490261077880859375f)\n    {\n        return _4274;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4255 + 1;\n    float2 param_8 = _4264;\n    return lerp(_4274, fa_probe_level(param_5, param_6, param_7, param_8), _4260.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4528 = (1.0f - _683_fa_rpa_tile.w) - _683_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4532 = _4528 > 0.0005000000237487256526947021484375f;\n    bool _4539;\n    if (_4532)\n    {\n        _4539 = _683_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4539 = _4532;\n    }\n    if (_4539)\n    {\n        float _4545 = rough * rough;\n        float _4576 = 0.60000002384185791015625f * _4545;\n        outc = lerp(lerp(_683_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_683_fa_env_horizon.xyz, _683_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4545)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4576, 0.0500000007450580596923828125f + _4576, d.y).xxx), ((_683_fa_env_sky.xyz + _683_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4545 * 0.60000002384185791015625f).xxx) * _4528;\n    }\n    float4 _4640;\n    float4 _4661;\n    float4 _4675;\n    float4 _4689;\n    float4 _4703;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _683_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4528;\n        bool _4630;\n        if (_4532)\n        {\n            _4630 = _683_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4630 = _4532;\n        }\n        bool run = _4630;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4640 = _683_fa_rpa_tile;\n            }\n            else\n            {\n                _4640 = _683_fa_rpb_tile;\n            }\n            origin = _4640.xy;\n            res = _4640.z;\n            wgt = _4640.w;\n            run = _4640.w > 0.0f;\n            if (t == 1)\n            {\n                _4661 = _683_fa_rpa_pos;\n            }\n            else\n            {\n                _4661 = _683_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4675 = _683_fa_rpa_bx;\n            }\n            else\n            {\n                _4675 = _683_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4689 = _683_fa_rpa_by;\n            }\n            else\n            {\n                _4689 = _683_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4703 = _683_fa_rpa_bz;\n            }\n            else\n            {\n                _4703 = _683_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4661;\n                float4 param_2 = _4675;\n                float4 param_3 = _4689;\n                float4 param_4 = _4703;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5472 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5472, _5472) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5472), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5500;\n            if (L.aniso >= 0.0f)\n            {\n                _5500 = L.b;\n            }\n            else\n            {\n                _5500 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5500, v), _5500), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5531 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5531.x) + (L.f90.xxx * _5531.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5601 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5601.x) + _5601.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_683_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_683_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6451 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6455 = fa_xm_origin(param_1);\n    float2 _6461 = (uv * _6451) - 0.5f.xx;\n    float2 _6464 = frac(_6461);\n    float2 _6467 = floor(_6461);\n    float2 param_2 = _6451;\n    float2 param_3 = _6455;\n    float2 param_4 = _6467;\n    float2 param_5 = _6451;\n    float2 param_6 = _6455;\n    float2 param_7 = _6467 + float2(1.0f, 0.0f);\n    float2 param_8 = _6451;\n    float2 param_9 = _6455;\n    float2 param_10 = _6467 + float2(0.0f, 1.0f);\n    float2 param_11 = _6451;\n    float2 param_12 = _6455;\n    float2 param_13 = _6467 + 1.0f.xx;\n    float3 _6509 = _6464.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6509), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6509), _6464.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6528 = max(_683_fa_tr_b.w - 1.0f, 0.0f);\n    float _6532 = clamp(lod, 0.0f, _6528);\n    int _6536 = int(floor(_6532));\n    int param = _6536;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6546 = float(_6536);\n    float _6547 = _6532 - _6546;\n    bool _6549 = _6547 > 0.001000000047497451305389404296875f;\n    bool _6556;\n    if (_6549)\n    {\n        _6556 = _6546 < _6528;\n    }\n    else\n    {\n        _6556 = _6549;\n    }\n    if (_6556)\n    {\n        int param_2 = _6536 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6547.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6582 = fa_env_brdf(param, param_1);\n    float3 _6606 = ((1.0f.xxx - clamp((f0 * _6582.x) + (f90.xxx * _6582.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6606;\n    float _6612 = max(s.thickness, 0.0f);\n    bool _6617 = _6612 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6617)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6612);\n    }\n    bool _6642 = _683_fa_tr_a.w > 1.5f;\n    bool _6648;\n    if (_6642)\n    {\n        _6648 = _683_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6648 = _6642;\n    }\n    bool _6655;\n    if (!_6648)\n    {\n        _6655 = _683_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6655 = _6648;\n    }\n    if (_6655)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6670 = float4(fa_world_pos, 1.0f);\n    float _6675 = dot(_683_fa_ct_vpw, _6670);\n    float2 uv0 = 0.5f.xx;\n    if (_6675 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6693 = float2(dot(_683_fa_ct_vpx, _6670), dot(_683_fa_ct_vpy, _6670)) / _6675.xx;\n        float _6701;\n        if (_683_fa_ct_a.y > 0.5f)\n        {\n            _6701 = (_6693.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6701 = 0.5f - (_6693.y * 0.5f);\n        }\n        uv0 = float2((_6693.x * 0.5f) + 0.5f, _6701);\n    }\n    if (_683_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6722 = fa_xm_size(param_2);\n        float2 _6730 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6722);\n        if (fa_screen_tex.Load(int3(int2(_6730), 0)).w > 0.5f)\n        {\n            int _6750 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6773 = abs(dx) > _6750;\n                    bool _6781;\n                    if (!_6773)\n                    {\n                        _6781 = abs(dy) > _6750;\n                    }\n                    else\n                    {\n                        _6781 = _6773;\n                    }\n                    if (_6781)\n                    {\n                        continue;\n                    }\n                    float4 _6802 = fa_screen_tex.Load(int3(int2(clamp(_6730 + float2(float(dx), float(dy)), 0.0f.xx, _6722 - 1.0f.xx)), 0));\n                    if (_6802.w > 0.5f)\n                    {\n                        acc += _6802.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6606 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6617)\n    {\n        float4 _6850 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6612), 1.0f);\n        float _6855 = dot(_683_fa_ct_vpw, _6850);\n        uv = 0.5f.xx;\n        if (_6855 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6872 = float2(dot(_683_fa_ct_vpx, _6850), dot(_683_fa_ct_vpy, _6850)) / _6855.xx;\n            float _6880;\n            if (_683_fa_ct_a.y > 0.5f)\n            {\n                _6880 = (_6872.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6880 = 0.5f - (_6872.y * 0.5f);\n            }\n            uv = float2((_6872.x * 0.5f) + 0.5f, _6880);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_683_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2415_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3374 = int(_2415_fa_shadow_cfg.x + 0.5f);\n    float _3384 = dot(world - _2415_fa_shadow_eye.xyz, _2415_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3389 = _3374 > 0;\n    bool _3398;\n    if (_3389)\n    {\n        int param = _3374 - 1;\n        _3398 = _3384 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3398 = _3389;\n    }\n    if (_3398)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3404 = _3374 > 1;\n        bool _3411;\n        if (_3404)\n        {\n            _3411 = _3384 > _2415_fa_shadow_split.x;\n        }\n        else\n        {\n            _3411 = _3404;\n        }\n        if (_3411)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3417 = _3374 > 2;\n        bool _3424;\n        if (_3417)\n        {\n            _3424 = _3384 > _2415_fa_shadow_split.y;\n        }\n        else\n        {\n            _3424 = _3417;\n        }\n        if (_3424)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3430 = _3374 > 3;\n        bool _3437;\n        if (_3430)\n        {\n            _3437 = _3384 > _2415_fa_shadow_split.z;\n        }\n        else\n        {\n            _3437 = _3430;\n        }\n        if (_3437)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8198 = int2(frag) & int2(3, 3);\n    int _8201 = _8198.x;\n    int _8204 = _8198.y;\n    int _8205 = _8204 & 1;\n    int _8218 = _8204 >> 1;\n    return (float((4 * ((2 * ((_8201 & 1) ^ _8205)) + _8205)) + ((2 * ((_8201 >> 1) ^ _8218)) + _8218)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8241 = _683_fa_retro.z > 0.5f;\n    if (_8241)\n    {\n        float3 param = c;\n        float3 _8246 = fa_linear_to_srgb(param);\n        c = _8246;\n    }\n    float _8251 = exp2(_683_fa_retro.x) - 1.0f;\n    float _8256;\n    if (_683_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8256 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8256 = 0.5f;\n    }\n    c = floor((c * _8251) + _8256.xxx) / _8251.xxx;\n    if (_8241)\n    {\n        float3 param_2 = c;\n        float3 _8282 = fa_srgb_to_linear(param_2);\n        c = _8282;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10816 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10816 = -_10816;\n    }\n    float2 param = fa_uv;\n    float2 _10080 = fa_retro_uv(param);\n    float3 _10090 = normalize(_683_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10829 = { fa_world_pos, _10816, fa_world_tangent, _10080, fa_vertex_color, _10090, gl_FrontFacing };\n    SurfaceInput param_2 = _10829;\n    Surface _10098 = fa_standard_surface(param_2);\n    float3 _10847 = _10098.albedo;\n    float _10848 = _10098.alpha;\n    float3 _10849 = _10098.normal;\n    float _10850 = _10098.metallic;\n    float _10851 = _10098.roughness;\n    float _10852 = _10098.occlusion;\n    float3 _10853 = _10098.emission;\n    float _10854 = _10098.clearcoat;\n    float _10855 = _10098.clearcoat_roughness;\n    float3 _10856 = _10098.sheen_color;\n    float _10857 = _10098.sheen_roughness;\n    float _10858 = _10098.anisotropy;\n    float _10859 = _10098.anisotropy_rotation;\n    float _10860 = _10098.specular;\n    float _10861 = _10098.ior;\n    float3 _10862 = _10098.specular_color;\n    float _10863 = _10098.transmission;\n    float _10864 = _10098.thickness;\n    float3 _10865 = _10098.attenuation_color;\n    float _10866 = _10098.attenuation_distance;\n    float _10867 = _10098.hair;\n    float _10868 = _10098.hair_shift;\n    float _10869 = _10098.hair_secondary_shift;\n    float3 _10870 = _10098.hair_secondary_color;\n    float _10871 = _10098.hair_wrap;\n    float2 _10872 = _10098.hair_flow;\n    SurfaceInput _10837 = { fa_world_pos, _10816, fa_world_tangent, _10080, fa_vertex_color, _10090, gl_FrontFacing };\n    SurfaceInput param_3 = _10837;\n    Surface param_4 = _10098;\n    surface(param_3, param_4);\n    _10847 = param_4.albedo;\n    _10848 = param_4.alpha;\n    _10849 = param_4.normal;\n    _10850 = param_4.metallic;\n    _10851 = param_4.roughness;\n    _10852 = param_4.occlusion;\n    _10853 = param_4.emission;\n    _10854 = param_4.clearcoat;\n    _10855 = param_4.clearcoat_roughness;\n    _10856 = param_4.sheen_color;\n    _10857 = param_4.sheen_roughness;\n    _10858 = param_4.anisotropy;\n    _10859 = param_4.anisotropy_rotation;\n    _10860 = param_4.specular;\n    _10861 = param_4.ior;\n    _10862 = param_4.specular_color;\n    _10863 = param_4.transmission;\n    _10864 = param_4.thickness;\n    _10865 = param_4.attenuation_color;\n    _10866 = param_4.attenuation_distance;\n    _10867 = param_4.hair;\n    _10868 = param_4.hair_shift;\n    _10869 = param_4.hair_secondary_shift;\n    _10870 = param_4.hair_secondary_color;\n    _10871 = param_4.hair_wrap;\n    _10872 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10816;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10847 = param_7;\n    _10849 = param_8;\n    if (_683_fa_emissive.w < 0.5f)\n    {\n        Surface _10978 = { _10847, _10848, _10849, _10850, _10851, _10852, _10853, _10854, _10855, _10856, _10857, _10858, _10859, _10860, _10861, _10862, _10863, _10864, _10865, _10866, _10867, _10868, _10869, _10870, _10871, _10872 };\n        Surface param_9 = _10978;\n        float3 param_10 = _10816;\n        fa_apply_weather(param_9, param_10);\n        _10847 = param_9.albedo;\n        _10848 = param_9.alpha;\n        _10849 = param_9.normal;\n        _10850 = param_9.metallic;\n        _10851 = param_9.roughness;\n        _10852 = param_9.occlusion;\n        _10853 = param_9.emission;\n        _10854 = param_9.clearcoat;\n        _10855 = param_9.clearcoat_roughness;\n        _10856 = param_9.sheen_color;\n        _10857 = param_9.sheen_roughness;\n        _10858 = param_9.anisotropy;\n        _10859 = param_9.anisotropy_rotation;\n        _10860 = param_9.specular;\n        _10861 = param_9.ior;\n        _10862 = param_9.specular_color;\n        _10863 = param_9.transmission;\n        _10864 = param_9.thickness;\n        _10865 = param_9.attenuation_color;\n        _10866 = param_9.attenuation_distance;\n        _10867 = param_9.hair;\n        _10868 = param_9.hair_shift;\n        _10869 = param_9.hair_secondary_shift;\n        _10870 = param_9.hair_secondary_color;\n        _10871 = param_9.hair_wrap;\n        _10872 = param_9.hair_flow;\n    }\n    float param_11 = _10848;\n    float _10137 = fa_alpha_clip(param_11);\n    _10848 = _10137;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_683_fa_emissive.w > 0.5f)\n    {\n        result = _10847;\n    }\n    else\n    {\n        float3 _10156 = normalize(_10849);\n        float _10163 = clamp(_10850, 0.0f, 1.0f);\n        float _10167 = clamp(_10851, 0.0500000007450580596923828125f, 1.0f);\n        float _10171 = _10167 * _10167;\n        float _10175 = _10171 * _10171;\n        float _10180 = max(dot(_10156, _10090), 9.9999997473787516355514526367188e-05f);\n        float _10186 = 1.0f - _10163;\n        float _10187 = clamp(_10863, 0.0f, 1.0f) * _10186;\n        float3 _10196 = (_10847 * _10186) * (1.0f - _10187);\n        float3 _10203 = lerp(0.039999999105930328369140625f.xxx, _10847, _10163.xxx);\n        float3 f0 = _10203;\n        SurfaceInput _10845 = { fa_world_pos, _10816, fa_world_tangent, _10080, fa_vertex_color, _10090, gl_FrontFacing };\n        SurfaceInput param_12 = _10845;\n        Surface _11031 = { _10847, _10848, _10849, _10850, _10851, _10852, _10853, _10854, _10855, _10856, _10857, _10858, _10859, _10860, _10861, _10862, _10863, _10864, _10865, _10866, _10867, _10868, _10869, _10870, _10871, _10872 };\n        Surface param_13 = _11031;\n        float3 param_14 = _10156;\n        float3 param_15 = _10090;\n        float param_16 = _10163;\n        float param_17 = _10167;\n        float3 param_18 = _10203;\n        FaLayers _10219 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10156;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10196) * _10852;\n        if (_10219.on)\n        {\n            lit *= _10219.base_scale;\n        }\n        int _10241 = fa_cl_ndir + fa_cl_local;\n        float _10306;\n        for (int ln = 0; ln < _10241; ln++)\n        {\n            int param_20 = ln;\n            int _10254 = fa_cl_light(param_20);\n            int param_21 = _10254;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            int param_22 = _10254;\n            float3 param_23 = fa_world_pos;\n            float3 param_24 = _10816;\n            LightSample _10270 = fa_light_shadowed(param_22, param_23, param_24);\n            float _10278 = max(dot(_10156, _10270.direction), 0.0f);\n            float _10284 = _10270.attenuation * _10270.shadow;\n            float3 _10289 = normalize(_10270.direction + _10090);\n            float _10294 = max(dot(_10156, _10289), 0.0f);\n            float _10299 = max(dot(_10090, _10289), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10219.on)\n                {\n                    _10306 = _10219.f90;\n                }\n                else\n                {\n                    _10306 = 1.0f;\n                }\n                int param_25 = _10254;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _10156;\n                float3 param_28 = _10090;\n                float3 param_29 = _10196;\n                float3 param_30 = f0;\n                float param_31 = _10306;\n                float param_32 = _10167;\n                float param_33 = _10180;\n                float param_34 = _10284;\n                float3 area = fa_area_shade(param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, param_34);\n                if (_10219.on)\n                {\n                    FaLayers param_35 = _10219;\n                    float3 param_36 = area;\n                    int param_37 = _10254;\n                    float3 param_38 = _10156;\n                    float3 param_39 = _10090;\n                    float3 param_40 = _10270.direction;\n                    float param_41 = _10180;\n                    float param_42 = _10284;\n                    area = fa_area_layers(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10219.on)\n                {\n                    FaLayers param_43 = _10219;\n                    float3 param_44 = _10196;\n                    float3 param_45 = f0;\n                    float3 param_46 = _10156;\n                    float3 param_47 = _10090;\n                    float3 param_48 = _10270.direction;\n                    float3 param_49 = _10289;\n                    float param_50 = _10278;\n                    float param_51 = _10180;\n                    float param_52 = _10294;\n                    float param_53 = _10299;\n                    float param_54 = _10171;\n                    float param_55 = _10175;\n                    int param_56 = _10254;\n                    lit += (fa_layers_light(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55) * ((fa_light_rgb(param_56) * fa_light_tint) * _10284));\n                }\n                else\n                {\n                    float _10408 = ((_10294 * _10294) * (_10175 - 1.0f)) + 1.0f;\n                    int param_57 = _10254;\n                    lit += (((_10196 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10299, 5.0f))) * (((_10175 / ((3.1415927410125732421875f * _10408) * _10408)) * (0.5f / max(lerp((2.0f * _10278) * _10180, _10278 + _10180, _10171), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10278))) * (fa_light_rgb(param_57) * fa_light_tint)) * (_10278 * _10284));\n                }\n            }\n        }\n        FaLayers param_58 = _10219;\n        float3 param_59 = _10156;\n        float3 param_60 = _10090;\n        float3 param_61 = f0;\n        float param_62 = _10167;\n        float param_63 = _10852;\n        lit += fa_layers_ibl(param_58, param_59, param_60, param_61, param_62, param_63);\n        if (_10187 > 0.0f)\n        {\n            float _10487;\n            if (_10219.on)\n            {\n                _10487 = _10219.f90;\n            }\n            else\n            {\n                _10487 = 1.0f;\n            }\n            float _10495;\n            if (_10219.on)\n            {\n                _10495 = _10219.base_scale;\n            }\n            else\n            {\n                _10495 = 1.0f;\n            }\n            Surface _11058 = { _10847, _10848, _10849, _10850, _10851, _10852, _10853, _10854, _10855, _10856, _10857, _10858, _10859, _10860, _10861, _10862, _10863, _10864, _10865, _10866, _10867, _10868, _10869, _10870, _10871, _10872 };\n            Surface param_64 = _11058;\n            float3 param_65 = _10156;\n            float3 param_66 = _10090;\n            float param_67 = _10167;\n            float3 param_68 = f0;\n            float param_69 = _10487;\n            float param_70 = _10495;\n            float param_71 = _10187;\n            float param_72 = fa_tr_blend;\n            float3 _10519 = fa_transmitted(param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, param_72);\n            fa_tr_blend = param_72;\n            lit += _10519;\n        }\n        result = lit;\n    }\n    float3 _10526 = result;\n    float3 _10527 = _10526 + _10853;\n    result = _10527;\n    float3 param_73 = _10527;\n    float3 param_74 = fa_world_pos;\n    result = fa_shadow_debug(param_73, param_74);\n    bool _10536 = _683_fa_fog.w > 0.0f;\n    bool _10543;\n    if (!_10536)\n    {\n        _10543 = _683_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10543 = _10536;\n    }\n    if (_10543)\n    {\n        float3 _10552 = fa_world_pos - _683_fa_camera_pos.xyz;\n        float _10558 = dot(_10552, _683_fa_fog_c.xyz);\n        bool _10562 = _683_fa_fog_c.w > 0.5f;\n        float _10563;\n        if (_10562)\n        {\n            _10563 = _10558;\n        }\n        else\n        {\n            _10563 = length(_10552);\n        }\n        float _10575 = _10563 - _683_fa_fog_b.x;\n        if (_10575 > 0.0f)\n        {\n            float _10584 = _683_fa_fog.w * _10575;\n            float tau = _10584 * _10584;\n            if (_683_fa_fog_b.y > 0.0f)\n            {\n                float _10600;\n                if (_10562)\n                {\n                    _10600 = fa_world_pos.y - (_683_fa_fog_c.y * _10558);\n                }\n                else\n                {\n                    _10600 = _683_fa_camera_pos.y;\n                }\n                float _10621 = lerp(_10600, fa_world_pos.y, clamp(_683_fa_fog_b.x / _10563, 0.0f, 1.0f));\n                float _10625 = fa_world_pos.y - _10621;\n                float _10630 = _10621 - _683_fa_fog_b.z;\n                float _10635 = fa_world_pos.y - _683_fa_fog_b.z;\n                bool _10638 = _10630 <= 0.0f;\n                bool _10639 = !_10638;\n                bool _10645;\n                if (_10639)\n                {\n                    _10645 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10645 = _10638;\n                }\n                float _10646;\n                if (_10645)\n                {\n                    _10646 = _683_fa_fog_b.y;\n                }\n                else\n                {\n                    _10646 = _683_fa_fog_b.y * exp(-min(_683_fa_fog_b.w * _10630, 80.0f));\n                }\n                bool _10673;\n                if (_10639)\n                {\n                    _10673 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10673 = _10638;\n                }\n                float _10674;\n                if (_10673)\n                {\n                    _10674 = _683_fa_fog_b.y * _10630;\n                }\n                else\n                {\n                    _10674 = (_683_fa_fog_b.y * (1.0f - exp(-min(_683_fa_fog_b.w * _10630, 80.0f)))) / _683_fa_fog_b.w;\n                }\n                bool _10699 = _10635 <= 0.0f;\n                bool _10706;\n                if (!_10699)\n                {\n                    _10706 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10706 = _10699;\n                }\n                float _10707;\n                if (_10706)\n                {\n                    _10707 = _683_fa_fog_b.y * _10635;\n                }\n                else\n                {\n                    _10707 = (_683_fa_fog_b.y * (1.0f - exp(-min(_683_fa_fog_b.w * _10635, 80.0f)))) / _683_fa_fog_b.w;\n                }\n                float _10734;\n                if (abs(_10625) < 0.001000000047497451305389404296875f)\n                {\n                    _10734 = _10646;\n                }\n                else\n                {\n                    _10734 = (_10707 - _10674) / _10625;\n                }\n                tau += (_10575 * max(_10734, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_683_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10563 - _683_fa_retro_b.x) / max(_683_fa_retro_b.y - _683_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _683_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10787 = 1.0f - fa_tr_blend;\n        result /= _10787.xxx;\n        _10848 *= _10787;\n    }\n    if (_683_fa_retro.x > 0.0f)\n    {\n        float3 param_75 = result;\n        float3 _10804 = fa_retro_depth(param_75);\n        result = _10804;\n    }\n    fa_frag_color = float4(result, _10848);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2415",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8120",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2415",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8120",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2415",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8120",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2415",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8120",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _162_fa_camera_pos : packoffset(c0);\n    float4 _162_fa_ambient : packoffset(c1);\n    float4 _162_fa_base_color : packoffset(c2);\n    float4 _162_fa_emissive : packoffset(c3);\n    float4 _162_fa_model_emissive : packoffset(c4);\n    float4 _162_fa_pbr : packoffset(c5);\n    float4 _162_fa_maps : packoffset(c6);\n    float4 _162_fa_fog : packoffset(c7);\n    float4 _162_fa_fog_b : packoffset(c8);\n    float4 _162_fa_fog_c : packoffset(c9);\n    float4 _162_fa_counts : packoffset(c10);\n    float4 _162_fa_env_sky : packoffset(c11);\n    float4 _162_fa_env_horizon : packoffset(c12);\n    float4 _162_fa_time : packoffset(c13);\n    float4 _162_fa_cl_vpx : packoffset(c14);\n    float4 _162_fa_cl_vpy : packoffset(c15);\n    float4 _162_fa_cl_vpw : packoffset(c16);\n    float4 _162_fa_cl_fwd : packoffset(c17);\n    float4 _162_fa_cl_grid : packoffset(c18);\n    float4 _162_fa_cl_info : packoffset(c19);\n    float4 _162_fa_layers_a : packoffset(c20);\n    float4 _162_fa_layers_b : packoffset(c21);\n    float4 _162_fa_layers_c : packoffset(c22);\n    float4 _162_fa_layers_d : packoffset(c23);\n    float4 _162_fa_ct_a : packoffset(c24);\n    float4 _162_fa_ct_b : packoffset(c25);\n    float4 _162_fa_ct_vpx : packoffset(c26);\n    float4 _162_fa_ct_vpy : packoffset(c27);\n    float4 _162_fa_ct_vpw : packoffset(c28);\n    float4 _162_fa_ct_fwd : packoffset(c29);\n    float4 _162_fa_tr_a : packoffset(c30);\n    float4 _162_fa_tr_b : packoffset(c31);\n    float4 _162_fa_probe_sh[9] : packoffset(c32);\n    float4 _162_fa_atlas : packoffset(c41);\n    float4 _162_fa_rpa_tile : packoffset(c42);\n    float4 _162_fa_rpa_pos : packoffset(c43);\n    float4 _162_fa_rpa_bx : packoffset(c44);\n    float4 _162_fa_rpa_by : packoffset(c45);\n    float4 _162_fa_rpa_bz : packoffset(c46);\n    float4 _162_fa_rpb_tile : packoffset(c47);\n    float4 _162_fa_rpb_pos : packoffset(c48);\n    float4 _162_fa_rpb_bx : packoffset(c49);\n    float4 _162_fa_rpb_by : packoffset(c50);\n    float4 _162_fa_rpb_bz : packoffset(c51);\n    float4 _162_fa_gi : packoffset(c52);\n    float4 _162_fa_gi_px : packoffset(c53);\n    float4 _162_fa_retro : packoffset(c54);\n    float4 _162_fa_retro_b : packoffset(c55);\n    float4 _162_fa_layers_e : packoffset(c56);\n    float4 _162_fa_layers_f : packoffset(c57);\n    float4 _162_fa_weather : packoffset(c58);\n    float4 _162_fa_weather2 : packoffset(c59);\n    float4 _162_fa_weather3 : packoffset(c60);\n    float4 _162_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _211_alphaCutoff : packoffset(c0);\n    float _211_fa_pad0 : packoffset(c0.y);\n    float _211_fa_pad1 : packoffset(c0.z);\n    float _211_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _288;\n    if (_162_fa_retro_b.z > 0.5f)\n    {\n        _288 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _288 = uv;\n    }\n    return _288;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _271 = fa_linear_to_srgb(param);\n        c = _271;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _280 = fa_srgb_to_linear(param_1);\n            c = _280;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _100 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _128 = normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _131;\n    if (i.front_facing)\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param = _162_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _333 = fa_tex_fix(param_2, param_3);\n    float4 _1029 = base_t;\n    _1029.x = _333.x;\n    _1029.y = _333.y;\n    _1029.z = _333.z;\n    base_t = _1029;\n    float4 _349 = (_1029 * _162_fa_base_color) * i.vertex_color;\n    float3 _972 = i.world_normal;\n    float2 _995 = 0.0f.xx;\n    if (_162_fa_maps.z > 0.5f)\n    {\n        float param_4 = _162_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _387 = fa_tex_fix(param_6, param_7);\n        float3 m = (_387 * 2.0f) - 1.0f.xxx;\n        bool _394 = _162_fa_layers_f.w > 0.5f;\n        bool _401;\n        if (_394)\n        {\n            _401 = _162_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _995 = m.xy;\n        }\n        else\n        {\n            float3 _410 = m;\n            float2 _412 = _410.xy * _162_fa_maps.x;\n            float3 _1037 = _410;\n            _1037.x = _412.x;\n            _1037.y = _412.y;\n            m = _1037;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1037;\n            _972 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_10 = _162_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _443 = fa_tex_fix(param_12, param_13);\n    float4 _1040 = mrt;\n    _1040.x = _443.x;\n    _1040.y = _443.y;\n    _1040.z = _443.z;\n    mrt = _1040;\n    float4 _475 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_14 = _162_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _475.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _487 = fa_tex_fix(param_16, param_17);\n    float param_18 = _162_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _519 = fa_tex_fix(param_20, param_21);\n    float _977 = _162_fa_layers_a.x;\n    float _978 = _162_fa_layers_a.y;\n    float _981 = _162_fa_layers_a.z;\n    float _980 = _162_fa_layers_b.w;\n    float _983 = _162_fa_layers_c.x;\n    if (_162_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_162_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _977 *= _487.y;\n            _978 *= _487.z;\n            _980 *= _475.w;\n        }\n        if (_162_fa_layers_c.z > 1.5f)\n        {\n            _981 *= mrt.x;\n            _983 *= mrt.w;\n        }\n    }\n    Surface _1022 = { _349.xyz, _349.w, _972, clamp(_162_fa_pbr.x * _443.z, 0.0f, 1.0f), clamp(_162_fa_pbr.y * _443.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_162_fa_maps.y * (_487.x - 1.0f)), _162_fa_emissive.xyz + (_162_fa_model_emissive.xyz * _519), _977, _978, _162_fa_layers_b.xyz, _980, _981, _162_fa_layers_a.w, _983, _162_fa_layers_c.y, _162_fa_layers_d.xyz, _162_fa_tr_a.x, _162_fa_tr_a.y, _162_fa_tr_b.xyz, _162_fa_tr_a.z, _162_fa_layers_e.x, _162_fa_layers_e.y, _162_fa_layers_e.z, _162_fa_layers_f.xyz, _162_fa_layers_e.w, _995 };\n    return _1022;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _211_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_162_fa_gi.w != 0.0f)\n    {\n        float _172 = fa_dither_noise();\n        bool _175;\n        if (_162_fa_gi.w > 0.0f)\n        {\n            _175 = _172 >= _162_fa_gi.w;\n        }\n        else\n        {\n            _175 = _172 < (-_162_fa_gi.w);\n        }\n        if (_175)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _843 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _843 = -_843;\n    }\n    float2 param = fa_uv;\n    float2 _689 = fa_retro_uv(param);\n    float3 _699 = normalize(_162_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _856 = { fa_world_pos, _843, fa_world_tangent, _689, fa_vertex_color, _699, gl_FrontFacing };\n    SurfaceInput param_1 = _856;\n    Surface _704 = fa_standard_surface(param_1);\n    float3 _867 = _704.normal;\n    SurfaceInput _864 = { fa_world_pos, _843, fa_world_tangent, _689, fa_vertex_color, _699, gl_FrontFacing };\n    SurfaceInput param_2 = _864;\n    Surface param_3 = _704;\n    surface(param_2, param_3);\n    _867 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _714 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _720 = normalize(_867);\n    float3 _735 = normalize(float3(dot(fa_pre_r0, _720), dot(fa_pre_r1, _720), dot(fa_pre_r2, _720)));\n    float _747 = _735.z;\n    float2 e = _735.xy / ((abs(_735.x) + abs(_735.y)) + abs(_747)).xx;\n    if (_747 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _790 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _797;\n    if (_790)\n    {\n        _797 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _797 = _790;\n    }\n    if (_797)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_211",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_211",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_211",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_211",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _228_fa_camera_pos : packoffset(c0);\n    float4 _228_fa_ambient : packoffset(c1);\n    float4 _228_fa_base_color : packoffset(c2);\n    float4 _228_fa_emissive : packoffset(c3);\n    float4 _228_fa_model_emissive : packoffset(c4);\n    float4 _228_fa_pbr : packoffset(c5);\n    float4 _228_fa_maps : packoffset(c6);\n    float4 _228_fa_fog : packoffset(c7);\n    float4 _228_fa_fog_b : packoffset(c8);\n    float4 _228_fa_fog_c : packoffset(c9);\n    float4 _228_fa_counts : packoffset(c10);\n    float4 _228_fa_env_sky : packoffset(c11);\n    float4 _228_fa_env_horizon : packoffset(c12);\n    float4 _228_fa_time : packoffset(c13);\n    float4 _228_fa_cl_vpx : packoffset(c14);\n    float4 _228_fa_cl_vpy : packoffset(c15);\n    float4 _228_fa_cl_vpw : packoffset(c16);\n    float4 _228_fa_cl_fwd : packoffset(c17);\n    float4 _228_fa_cl_grid : packoffset(c18);\n    float4 _228_fa_cl_info : packoffset(c19);\n    float4 _228_fa_layers_a : packoffset(c20);\n    float4 _228_fa_layers_b : packoffset(c21);\n    float4 _228_fa_layers_c : packoffset(c22);\n    float4 _228_fa_layers_d : packoffset(c23);\n    float4 _228_fa_ct_a : packoffset(c24);\n    float4 _228_fa_ct_b : packoffset(c25);\n    float4 _228_fa_ct_vpx : packoffset(c26);\n    float4 _228_fa_ct_vpy : packoffset(c27);\n    float4 _228_fa_ct_vpw : packoffset(c28);\n    float4 _228_fa_ct_fwd : packoffset(c29);\n    float4 _228_fa_tr_a : packoffset(c30);\n    float4 _228_fa_tr_b : packoffset(c31);\n    float4 _228_fa_probe_sh[9] : packoffset(c32);\n    float4 _228_fa_atlas : packoffset(c41);\n    float4 _228_fa_rpa_tile : packoffset(c42);\n    float4 _228_fa_rpa_pos : packoffset(c43);\n    float4 _228_fa_rpa_bx : packoffset(c44);\n    float4 _228_fa_rpa_by : packoffset(c45);\n    float4 _228_fa_rpa_bz : packoffset(c46);\n    float4 _228_fa_rpb_tile : packoffset(c47);\n    float4 _228_fa_rpb_pos : packoffset(c48);\n    float4 _228_fa_rpb_bx : packoffset(c49);\n    float4 _228_fa_rpb_by : packoffset(c50);\n    float4 _228_fa_rpb_bz : packoffset(c51);\n    float4 _228_fa_gi : packoffset(c52);\n    float4 _228_fa_gi_px : packoffset(c53);\n    float4 _228_fa_retro : packoffset(c54);\n    float4 _228_fa_retro_b : packoffset(c55);\n    float4 _228_fa_layers_e : packoffset(c56);\n    float4 _228_fa_layers_f : packoffset(c57);\n    float4 _228_fa_weather : packoffset(c58);\n    float4 _228_fa_weather2 : packoffset(c59);\n    float4 _228_fa_weather3 : packoffset(c60);\n    float4 _228_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _616_alphaCutoff : packoffset(c0);\n    float _616_fa_pad0 : packoffset(c0.y);\n    float _616_fa_pad1 : packoffset(c0.z);\n    float _616_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _193 = fa_linear_to_srgb(param);\n        c = _193;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _202 = fa_srgb_to_linear(param_1);\n            c = _202;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _59;\n    if (i.front_facing)\n    {\n        _59 = i.world_normal;\n    }\n    else\n    {\n        _59 = -i.world_normal;\n    }\n    float3 _84 = normalize(i.world_tangent.xyz - (_59 * dot(_59, i.world_tangent.xyz)));\n    float3 _112 = normalize(((_84 * m.x) + ((cross(_59, _84) * i.world_tangent.w) * m.y)) + (_59 * m.z));\n    float3 _115;\n    if (i.front_facing)\n    {\n        _115 = _112;\n    }\n    else\n    {\n        _115 = -_112;\n    }\n    return _115;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param = _228_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _244 = fa_tex_fix(param_2, param_3);\n    float4 _819 = base_t;\n    _819.x = _244.x;\n    _819.y = _244.y;\n    _819.z = _244.z;\n    base_t = _819;\n    float4 _260 = (_819 * _228_fa_base_color) * i.vertex_color;\n    float3 _768 = i.world_normal;\n    float2 _791 = 0.0f.xx;\n    if (_228_fa_maps.z > 0.5f)\n    {\n        float param_4 = _228_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _299 = fa_tex_fix(param_6, param_7);\n        float3 m = (_299 * 2.0f) - 1.0f.xxx;\n        bool _306 = _228_fa_layers_f.w > 0.5f;\n        bool _313;\n        if (_306)\n        {\n            _313 = _228_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _313 = _306;\n        }\n        if (_313)\n        {\n            _791 = m.xy;\n        }\n        else\n        {\n            float3 _322 = m;\n            float2 _324 = _322.xy * _228_fa_maps.x;\n            float3 _827 = _322;\n            _827.x = _324.x;\n            _827.y = _324.y;\n            m = _827;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _827;\n            _768 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param_10 = _228_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _355 = fa_tex_fix(param_12, param_13);\n    float4 _830 = mrt;\n    _830.x = _355.x;\n    _830.y = _355.y;\n    _830.z = _355.z;\n    mrt = _830;\n    float4 _387 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param_14 = _228_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _387.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _399 = fa_tex_fix(param_16, param_17);\n    float param_18 = _228_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _431 = fa_tex_fix(param_20, param_21);\n    float _773 = _228_fa_layers_a.x;\n    float _774 = _228_fa_layers_a.y;\n    float _777 = _228_fa_layers_a.z;\n    float _776 = _228_fa_layers_b.w;\n    float _779 = _228_fa_layers_c.x;\n    if (_228_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_228_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _773 *= _399.y;\n            _774 *= _399.z;\n            _776 *= _387.w;\n        }\n        if (_228_fa_layers_c.z > 1.5f)\n        {\n            _777 *= mrt.x;\n            _779 *= mrt.w;\n        }\n    }\n    Surface _818 = { _260.xyz, _260.w, _768, clamp(_228_fa_pbr.x * _355.z, 0.0f, 1.0f), clamp(_228_fa_pbr.y * _355.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_228_fa_maps.y * (_399.x - 1.0f)), _228_fa_emissive.xyz + (_228_fa_model_emissive.xyz * _431), _773, _774, _228_fa_layers_b.xyz, _776, _777, _228_fa_layers_a.w, _779, _228_fa_layers_c.y, _228_fa_layers_d.xyz, _228_fa_tr_a.x, _228_fa_tr_a.y, _228_fa_tr_b.xyz, _228_fa_tr_a.z, _228_fa_layers_e.x, _228_fa_layers_e.y, _228_fa_layers_e.z, _228_fa_layers_f.xyz, _228_fa_layers_e.w, _791 };\n    return _818;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _639 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _639 = -_639;\n    }\n    float3 _600 = normalize(_228_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _652 = { fa_world_pos, _639, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing };\n    SurfaceInput param = _652;\n    SurfaceInput _660 = { fa_world_pos, _639, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing };\n    SurfaceInput param_1 = _660;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _616_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_228",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_616",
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
