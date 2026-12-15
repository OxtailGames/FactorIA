{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _414 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _414;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _421 = _278.world_pos;\n    fa_world_pos = _421;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = mul(float4(_421, 1.0f), _57_fa_view_proj);\n    float4 _307 = fa_retro_snap(param_6);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _307;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4980[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _708_fa_camera_pos : packoffset(c0);\n    float4 _708_fa_ambient : packoffset(c1);\n    float4 _708_fa_base_color : packoffset(c2);\n    float4 _708_fa_emissive : packoffset(c3);\n    float4 _708_fa_model_emissive : packoffset(c4);\n    float4 _708_fa_pbr : packoffset(c5);\n    float4 _708_fa_maps : packoffset(c6);\n    float4 _708_fa_fog : packoffset(c7);\n    float4 _708_fa_fog_b : packoffset(c8);\n    float4 _708_fa_fog_c : packoffset(c9);\n    float4 _708_fa_counts : packoffset(c10);\n    float4 _708_fa_env_sky : packoffset(c11);\n    float4 _708_fa_env_horizon : packoffset(c12);\n    float4 _708_fa_time : packoffset(c13);\n    float4 _708_fa_cl_vpx : packoffset(c14);\n    float4 _708_fa_cl_vpy : packoffset(c15);\n    float4 _708_fa_cl_vpw : packoffset(c16);\n    float4 _708_fa_cl_fwd : packoffset(c17);\n    float4 _708_fa_cl_grid : packoffset(c18);\n    float4 _708_fa_cl_info : packoffset(c19);\n    float4 _708_fa_layers_a : packoffset(c20);\n    float4 _708_fa_layers_b : packoffset(c21);\n    float4 _708_fa_layers_c : packoffset(c22);\n    float4 _708_fa_layers_d : packoffset(c23);\n    float4 _708_fa_ct_a : packoffset(c24);\n    float4 _708_fa_ct_b : packoffset(c25);\n    float4 _708_fa_ct_vpx : packoffset(c26);\n    float4 _708_fa_ct_vpy : packoffset(c27);\n    float4 _708_fa_ct_vpw : packoffset(c28);\n    float4 _708_fa_ct_fwd : packoffset(c29);\n    float4 _708_fa_tr_a : packoffset(c30);\n    float4 _708_fa_tr_b : packoffset(c31);\n    float4 _708_fa_probe_sh[9] : packoffset(c32);\n    float4 _708_fa_atlas : packoffset(c41);\n    float4 _708_fa_rpa_tile : packoffset(c42);\n    float4 _708_fa_rpa_pos : packoffset(c43);\n    float4 _708_fa_rpa_bx : packoffset(c44);\n    float4 _708_fa_rpa_by : packoffset(c45);\n    float4 _708_fa_rpa_bz : packoffset(c46);\n    float4 _708_fa_rpb_tile : packoffset(c47);\n    float4 _708_fa_rpb_pos : packoffset(c48);\n    float4 _708_fa_rpb_bx : packoffset(c49);\n    float4 _708_fa_rpb_by : packoffset(c50);\n    float4 _708_fa_rpb_bz : packoffset(c51);\n    float4 _708_fa_gi : packoffset(c52);\n    float4 _708_fa_gi_px : packoffset(c53);\n    float4 _708_fa_retro : packoffset(c54);\n    float4 _708_fa_retro_b : packoffset(c55);\n    float4 _708_fa_layers_e : packoffset(c56);\n    float4 _708_fa_layers_f : packoffset(c57);\n    float4 _708_fa_weather : packoffset(c58);\n    float4 _708_fa_weather2 : packoffset(c59);\n    float4 _708_fa_weather3 : packoffset(c60);\n    float4 _708_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2370_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2370_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2370_fa_shadow_info[4] : packoffset(c20);\n    float4 _2370_fa_shadow_split : packoffset(c24);\n    float4 _2370_fa_shadow_cfg : packoffset(c25);\n    float4 _2370_fa_shadow_bias : packoffset(c26);\n    float4 _2370_fa_shadow_eye : packoffset(c27);\n    float4 _2370_fa_shadow_fwd : packoffset(c28);\n    float4 _2370_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _8063_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8126;\n    if (_708_fa_retro_b.z > 0.5f)\n    {\n        _8126 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8126 = uv;\n    }\n    return _8126;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1646 = _708_fa_cl_info.x < 0.0f;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = _708_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = _708_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _708_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = _708_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1685 = float4(world_pos, 1.0f);\n    float _1691 = dot(_708_fa_cl_vpw, _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1713 = float2(dot(_708_fa_cl_vpx, _1685), dot(_708_fa_cl_vpy, _1685)) / _1691.xx;\n    int _1717 = int(_708_fa_cl_grid.x);\n    int _1721 = int(_708_fa_cl_grid.y);\n    int param = (int(_708_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_708_fa_cl_fwd.xyz, world_pos) + _708_fa_cl_fwd.w, _708_fa_cl_grid.w) / _708_fa_cl_grid.w) * _708_fa_cl_grid.z)), 0, int(_708_fa_cl_info.y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5f) + 0.5f) * _708_fa_cl_grid.y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5f) + 0.5f) * _708_fa_cl_grid.x)), 0, _1717 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1797 = fa_cluster_texel(param);\n    return int2(int(_1797.x), int(_1797.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6909 = dot(_708_fa_ct_fwd.xyz, world_pos) + _708_fa_ct_fwd.w;\n    float _6912 = fwidth(_6909);\n    bool _6915 = _708_fa_ct_b.y > 0.5f;\n    bool _6922;\n    if (!_6915)\n    {\n        _6922 = _708_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6922 = _6915;\n    }\n    if (_6922)\n    {\n        fa_rt_slope = min(1.5f * _6912, 0.100000001490116119384765625f * _6909);\n    }\n    fa_cl_ndir = int(_708_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6938 = fa_cluster_lookup(param);\n    fa_cl_slot = _6938.x;\n    fa_cl_local = _6938.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8110 = fa_linear_to_srgb(param);\n        c = _8110;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8118 = fa_srgb_to_linear(param_1);\n            c = _8118;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param = _708_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8258 = fa_tex_fix(param_2, param_3);\n    float4 _11527 = base_t;\n    _11527.x = _8258.x;\n    _11527.y = _8258.y;\n    _11527.z = _8258.z;\n    base_t = _11527;\n    float4 _8272 = (_11527 * _708_fa_base_color) * i.vertex_color;\n    float3 _11254 = i.world_normal;\n    float2 _11277 = 0.0f.xx;\n    if (_708_fa_maps.z > 0.5f)\n    {\n        float param_4 = _708_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8307 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8307 * 2.0f) - 1.0f.xxx;\n        bool _8314 = _708_fa_layers_f.w > 0.5f;\n        bool _8321;\n        if (_8314)\n        {\n            _8321 = _708_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8321 = _8314;\n        }\n        if (_8321)\n        {\n            _11277 = m.xy;\n        }\n        else\n        {\n            float3 _8330 = m;\n            float2 _8332 = _8330.xy * _708_fa_maps.x;\n            float3 _11535 = _8330;\n            _11535.x = _8332.x;\n            _11535.y = _8332.y;\n            m = _11535;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11535;\n            _11254 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_10 = _708_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8362 = fa_tex_fix(param_12, param_13);\n    float4 _11538 = mrt;\n    _11538.x = _8362.x;\n    _11538.y = _8362.y;\n    _11538.z = _8362.z;\n    mrt = _11538;\n    float4 _8392 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w);\n    float param_14 = _708_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8392.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8403 = fa_tex_fix(param_16, param_17);\n    float param_18 = _708_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _708_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8435 = fa_tex_fix(param_20, param_21);\n    float _11259 = _708_fa_layers_a.x;\n    float _11260 = _708_fa_layers_a.y;\n    float _11263 = _708_fa_layers_a.z;\n    float _11262 = _708_fa_layers_b.w;\n    float _11265 = _708_fa_layers_c.x;\n    if (_708_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_708_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11259 *= _8403.y;\n            _11260 *= _8403.z;\n            _11262 *= _8392.w;\n        }\n        if (_708_fa_layers_c.z > 1.5f)\n        {\n            _11263 *= mrt.x;\n            _11265 *= mrt.w;\n        }\n    }\n    Surface _11304 = { _8272.xyz, _8272.w, _11254, clamp(_708_fa_pbr.x * _8362.z, 0.0f, 1.0f), clamp(_708_fa_pbr.y * _8362.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_708_fa_maps.y * (_8403.x - 1.0f)), _708_fa_emissive.xyz + (_708_fa_model_emissive.xyz * _8435), _11259, _11260, _708_fa_layers_b.xyz, _11262, _11263, _708_fa_layers_a.w, _11265, _708_fa_layers_c.y, _708_fa_layers_d.xyz, _708_fa_tr_a.x, _708_fa_tr_a.y, _708_fa_tr_b.xyz, _708_fa_tr_a.z, _708_fa_layers_e.x, _708_fa_layers_e.y, _708_fa_layers_e.z, _708_fa_layers_f.xyz, _708_fa_layers_e.w, _11277 };\n    return _11304;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_8063_glow.xyz * _8063_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1877 = rect.zw - rect.xy;\n    float2 _1881 = _1877 * atlas;\n    float2 _1885 = ddx * _1881;\n    float2 _1889 = ddy * _1881;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1877), clamp(0.5f * log2(max(max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1922 = _708_fa_counts.y < 0.5f;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _708_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    float3 _1935 = ddx(world_pos);\n    float3 _1938 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1942 = fa_cluster_texel(param);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(_708_fa_counts.y + 0.5f);\n    int param_1 = _1956;\n    float4 _1960 = fa_light_texel(param_1);\n    float2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    float4 _1972 = fa_light_texel(param_2);\n    float _1973 = _1972.x;\n    int _1979 = int(_708_fa_counts.w + 0.5f) - 1;\n    int _1983 = int(_1942.z);\n    float3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        float4 _2018 = fa_light_texel(param_4);\n        if (((int(_2018.w + 0.5f) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        float4 _2033 = fa_light_texel(param_5);\n        int param_6 = _2013 + 1;\n        float4 _2038 = fa_light_texel(param_6);\n        int param_7 = _2013 + 2;\n        float4 _2043 = fa_light_texel(param_7);\n        float3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        float3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        float3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5f;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5f;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = clamp(dot(geo_normal, normalize(_2060)) * _2018.z, 0.0f, 1.0f);\n        if (_2101 <= 0.0f)\n        {\n            continue;\n        }\n        float _2121 = (clamp((0.5f - abs(_2065)) * 10.0f, 0.0f, 1.0f) * _2101) * _2018.x;\n        float2 _2129 = float2(_2051 + 0.5f, 0.5f - _2058);\n        float2 _2139 = float2(dot(_2046, _1935), dot(_2053, _1935));\n        float2 _2149 = float2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        float4 _2154 = fa_light_texel(param_8);\n        int param_9 = _2013 + 3;\n        float4 _2159 = fa_light_texel(param_9);\n        int param_10 = _2013 + 4;\n        float4 _2164 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            float4 param_11 = _2159;\n            float2 param_12 = _2129;\n            float2 param_13 = _1963;\n            float2 param_14 = _2139;\n            float2 param_15 = _2149;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1973 > 0.5f) && (_1973 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2200 = fa_dc_to_linear(param_16);\n                float4 _11354 = tx;\n                _11354.x = _2200.x;\n                _11354.y = _2200.y;\n                _11354.z = _2200.z;\n                tx = _11354;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2121 * tex_a) * _2154.w, 0.0f, 1.0f).xxx);\n        if (_2164.z > _2164.x)\n        {\n            float4 param_17 = _2164;\n            float2 param_18 = _2129;\n            float2 param_19 = _1963;\n            float2 param_20 = _2139;\n            float2 param_21 = _2149;\n            float4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1973 > 1.5f)\n            {\n                float3 param_22 = _2244.xyz;\n                float3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            float3 _2263 = (_2248 * 2.0f) - 1.0f.xxx;\n            float2 _2268 = _2263.xy * _2018.y;\n            float3 _2290 = (normalize(_2046) * _2268.x) + (normalize(_2053) * _2268.y);\n            float3 _2293 = normalize(normal);\n            normal = normalize(lerp(_2293, normalize((_2293 * max(_2263.z, 0.0500000007450580596923828125f)) + (_2290 - (_2293 * dot(_2293, _2290)))), clamp(_2121 * (_2174 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8764 = ix < org.x;\n    bool _8773;\n    if (!_8764)\n    {\n        _8773 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8773 = _8764;\n    }\n    bool _8781;\n    if (!_8773)\n    {\n        _8781 = iz < org.y;\n    }\n    else\n    {\n        _8781 = _8773;\n    }\n    bool _8790;\n    if (!_8781)\n    {\n        _8790 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8790 = _8781;\n    }\n    if (_8790)\n    {\n        return 0.0f;\n    }\n    int _8800 = ((ix & 31) * 32) + (iz & 31);\n    int _8805 = base + (_8800 >> 2);\n    float4 _8816 = fa_light_tex.Load(int3(int2(_8805 & 1023, _8805 >> 10), 0));\n    int _8819 = _8800 & 3;\n    float _8823;\n    if (_8819 == 0)\n    {\n        _8823 = _8816.x;\n    }\n    else\n    {\n        float _8831;\n        if (_8819 == 1)\n        {\n            _8831 = _8816.y;\n        }\n        else\n        {\n            float _8839;\n            if (_8819 == 2)\n            {\n                _8839 = _8816.z;\n            }\n            else\n            {\n                _8839 = _8816.w;\n            }\n            _8831 = _8839;\n        }\n        _8823 = _8831;\n    }\n    return float(y < (_8823 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_708_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8869 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8874 = _8869.xz - 0.5f.xx;\n    float2 _8877 = floor(_8874);\n    float2 _8881 = _8874 - _8877;\n    int _8885 = int(_8877.x);\n    int _8889 = int(_8877.y);\n    int _8893 = int(_708_fa_weather3.x);\n    int2 _8901 = int2(int(_708_fa_weather3.y), int(_708_fa_weather3.z));\n    int param = _8885;\n    int param_1 = _8889;\n    float _8909 = _8869.y;\n    float param_2 = _8909;\n    int param_3 = _8893;\n    int2 param_4 = _8901;\n    int _8917 = _8885 + 1;\n    int param_5 = _8917;\n    int param_6 = _8889;\n    float param_7 = _8909;\n    int param_8 = _8893;\n    int2 param_9 = _8901;\n    int _8931 = _8889 + 1;\n    int param_10 = _8885;\n    int param_11 = _8931;\n    float param_12 = _8909;\n    int param_13 = _8893;\n    int2 param_14 = _8901;\n    int param_15 = _8917;\n    int param_16 = _8931;\n    float param_17 = _8909;\n    int param_18 = _8893;\n    int2 param_19 = _8901;\n    float _8961 = _8881.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8961), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8961), _8881.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _708_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8551 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8561 = _8551 + dot(_8551, _8551.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8561.x + _8561.y) * _8561.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8575 = floor(p);\n    float2 _8578 = frac(p);\n    float2 _8586 = (_8578 * _8578) * (3.0f.xx - (_8578 * 2.0f));\n    float2 _8591 = mod(_8575, period.xx);\n    float2 _8598 = mod(_8575 + 1.0f.xx, period.xx);\n    float2 param = _8591;\n    float2 param_1 = float2(_8598.x, _8591.y);\n    float _8610 = _8586.x;\n    float2 param_2 = float2(_8591.x, _8598.y);\n    float2 param_3 = _8598;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8610), lerp(fa_hash21(param_2), fa_hash21(param_3), _8610), _8586.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8653 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8653 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8661 = xz * 3.0f;\n    float2 _8667 = mod(floor(_8661), 3840.0f.xx);\n    float2 param = _8667 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8685 = frac(_8661) - 0.5f.xx;\n    float2 param_1 = _8667 + 3.0f.xx;\n    float2 param_2 = _8667 + 29.0f.xx;\n    float2 _8703 = _8685 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8667 + 17.0f.xx;\n    float _8715 = frac((_708_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8718 = length(_8703);\n    float _8723 = _8718 - (_8715 * 0.3499999940395355224609375f);\n    return (_8703 / max(_8718, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8723 * 70.0f) * (((1.0f - _8715) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8723)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8685.x), abs(_8685.y))))) * _8653);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8977 = clamp(_708_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8977;\n    float _8981 = clamp(_708_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8981;\n    float _8985 = clamp(_708_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8985;\n    if (((_8977 <= 0.0f) && (_8981 <= 0.0f)) && (_8985 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9003 = 1.0f - fa_shelter(param);\n    float _9005 = wet;\n    float _9006 = _9005 * _9003;\n    wet = _9006;\n    float _9008 = snow;\n    float _9009 = _9008 * _9003;\n    snow = _9009;\n    float _9011 = pud;\n    float _9012 = _9011 * _9003;\n    pud = _9012;\n    if (((_9006 <= 0.0f) && (_9009 <= 0.0f)) && (_9012 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9027 = s.normal;\n    float _9031 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9027).y);\n    float _9034 = s.metallic;\n    float _9036 = 1.0f - clamp(_9034, 0.0f, 1.0f);\n    float _9040 = 1.0f - _9031;\n    float _9041 = wet * _9040;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9041) * _9036));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9041);\n    float _9064 = (0.300000011920928955078125f * _9041) * _9036;\n    if (_9064 > s.clearcoat)\n    {\n        s.clearcoat = _9064;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9077;\n    if (pud > 0.0f)\n    {\n        _9077 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9077 = 0.0f;\n    }\n    if (_9077 > 0.0f)\n    {\n        float2 _9095 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9095 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9095 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9128 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9077) * _9040;\n        if (_9128 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9128.xxx);\n            float _9143 = clamp(_708_fa_weather2.x, 0.0f, 1.0f);\n            if (_9143 > 0.0f)\n            {\n                float2 param_5 = _9095;\n                float param_6 = _9143;\n                float param_7 = fa_footprint;\n                float2 _9155 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9155.x, 0.0f, _9155.y) * _9128);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9128));\n            s.metallic *= (1.0f - _9128);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9128);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9128);\n            s.clearcoat = max(s.clearcoat, _9128);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_708_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9031 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9040;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9031);\n    s.clearcoat *= _9040;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4905 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4913 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4916 = int(_4905);\n    int _4919 = int(_4913);\n    float _4929 = _4913 - float(_4919);\n    int _4984 = (_4916 * 9) + _4919;\n    int _5004 = ((_4916 + 1) * 9) + _4919;\n    return lerp(lerp(_4980[_4984], _4980[_4984 + 1], _4929), lerp(_4980[_5004], _4980[_5004 + 1], _4929), _4905 - float(_4916));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11163 = false;\n    float _11164 = 1.0f;\n    float _11165 = 1.0f;\n    float _11166 = 1.0f;\n    float _11167 = 0.0f;\n    float _11168 = 0.0f;\n    float _11169 = 0.0f;\n    float _11170 = 0.0f;\n    float _11172 = 1.0f;\n    bool _11173 = false;\n    float3 _11174 = 0.0f.xxx;\n    float _11175 = 1.0f;\n    float _11176 = 1.0f;\n    float _11177 = 1.0f;\n    float _11178 = 0.0f;\n    float _11179 = 0.0f;\n    float3 _11180 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11181 = float3(0.0f, 0.0f, 1.0f);\n    float _11182 = 1.0f;\n    float _11183 = 1.0f;\n    bool _11184 = false;\n    float _11185 = 0.0f;\n    float3 _11186 = float3(1.0f, 0.0f, 0.0f);\n    float _11187 = 0.0f;\n    float _11188 = 0.0f;\n    float3 _11189 = 1.0f.xxx;\n    float _11190 = 0.0f;\n    float _5064 = clamp(s.specular, 0.0f, 1.0f);\n    float _5068 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5073 = (_5064 != 1.0f) || (_5068 != 1.5f);\n    bool _5082;\n    if (!_5073)\n    {\n        _5082 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5082 = _5073;\n    }\n    if (_5082)\n    {\n        float _5090 = (_5068 - 1.0f) / (_5068 + 1.0f);\n        f0 = lerp(min((_5090 * _5090).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5064, s.albedo, metallic.xxx);\n        _11164 = lerp(_5064, 1.0f, metallic);\n        _11163 = true;\n    }\n    float _5117 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5117 > 0.0f)\n    {\n        float _5125 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11167 = _5117;\n        _11168 = _5125;\n        float _5132 = _5125 * _5125;\n        _11169 = _5132;\n        _11170 = _5132 * _5132;\n        float _5144 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11172 = _5144;\n        _11165 = 1.0f - (_5117 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5144, 0.0f, 1.0f), 5.0f))));\n        _11163 = true;\n    }\n    float3 _5163 = max(s.sheen_color, 0.0f.xxx);\n    float _5172 = max(_5163.x, max(_5163.y, _5163.z));\n    if (_5172 > 0.0f)\n    {\n        float _5180 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11173 = true;\n        _11174 = _5163;\n        _11175 = _5180;\n        _11176 = _5180 * _5180;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5180;\n        float _5197 = fa_sheen_albedo(param, param_1);\n        _11178 = _5197;\n        _11177 = 1.0f - min(_5172 * _5197, 1.0f);\n        _11163 = true;\n    }\n    _11166 = _11165 * _11177;\n    float _5216 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5216 != 0.0f)\n    {\n        float3 _5231 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5231;\n        if (dot(_5231, _5231) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5243 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5243.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5243.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5243.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5247 = t;\n        float3 _5248 = normalize(_5247);\n        t = _5248;\n        float3 _5273 = normalize((_5248 * cos(s.anisotropy_rotation)) + ((cross(n, _5248) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11180 = _5273;\n        _11181 = cross(n, _5273);\n        float _5283 = roughness * roughness;\n        float _5289 = lerp(_5283, 1.0f, _5216 * _5216);\n        bool _5291 = _5216 > 0.0f;\n        _11182 = _5291 ? _5289 : _5283;\n        _11183 = _5291 ? _5283 : _5289;\n        _11179 = _5216;\n        _11163 = true;\n    }\n    float _5308 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5308 > 0.0f)\n    {\n        float3 _5323 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5323;\n        if (dot(_5323, _5323) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5334 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5334.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5334.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5334.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5338 = t_1;\n        float3 _5339 = normalize(_5338);\n        t_1 = _5339;\n        float3 _5348 = cross(n, _5339) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11186 = normalize((t_1 * s.hair_flow.x) + (_5348 * s.hair_flow.y));\n        }\n        else\n        {\n            _11186 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5348 * sin(s.anisotropy_rotation)));\n        }\n        _11184 = true;\n        _11185 = _5308;\n        _11187 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11188 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11189 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11190 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5308;\n        _11163 = true;\n    }\n    FaLayers _11219 = { _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, i.world_normal, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190 };\n    return _11219;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4119_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4119_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_708_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4060 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4060;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_708_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4716 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4721 = _708_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4716 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4721)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _708_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4716;\n            }\n        }\n        else\n        {\n            amb = _708_fa_ambient.xyz * _4716;\n        }\n    }\n    bool _4772 = _708_fa_rpa_tile.w > 0.0f;\n    if (_4772)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _708_fa_rpa_tile.xy;\n            float param_4 = _708_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _708_fa_rpa_tile.w);\n        }\n    }\n    bool _4803 = _708_fa_rpb_tile.w > 0.0f;\n    if (_4803)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _708_fa_rpb_tile.xy;\n            float param_7 = _708_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _708_fa_rpb_tile.w);\n        }\n    }\n    if ((_4721 || _4772) || _4803)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4080 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4083 = _4080.x;\n    float _4085 = _4080.z;\n    float2 e = float2(_4083, _4085);\n    if (_4080.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4085)) * ((_4083 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4083)) * ((_4085 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9244 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9249 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9254 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9259 = fa_light_texel(param_3);\n    bool _9262 = _9259.z < 0.5f;\n    bool _9270;\n    if (!_9262)\n    {\n        _9270 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9270 = _9262;\n    }\n    if (_9270)\n    {\n        return 0.0f.xxx;\n    }\n    float _9277 = max(_9244.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9280 = _9249.xyz;\n    float3 _9284 = _9244.xyz;\n    float3 _9288 = (fa_world_pos - _9284) / _9277.xxx;\n    float3 _9297 = min(_9288 + 0.5f.xxx, (_9280 - 0.5f.xxx) - _9288);\n    float _9306 = min(_9297.x, min(_9297.y, _9297.z));\n    if (!(_9306 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9321 = _9280 - 1.0f.xxx;\n    float3 _9322 = clamp(_9288, 0.0f.xxx, _9321);\n    float3 _9330 = min(floor(_9322), max(_9280 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9334 = _9322 - _9330;\n    float3 _9345 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9277));\n    int _9350 = int(_9254.y + 0.5f);\n    float _9355 = 0.3257350027561187744140625f * n.y;\n    float _9359 = 0.3257350027561187744140625f * n.z;\n    float _9363 = 0.3257350027561187744140625f * n.x;\n    float _9370 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9377 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9386 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9393 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9406 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9413 = 8 + int(_9259.w);\n    float _9440;\n    float _9453;\n    float _9467;\n    for (int k = 0; k < _9413; k++)\n    {\n        float _9426 = float(k & 1);\n        float _9430 = float((k >> 1) & 1);\n        float _9434 = float((k >> 2) & 1);\n        if (_9426 > 0.5f)\n        {\n            _9440 = _9334.x;\n        }\n        else\n        {\n            _9440 = 1.0f - _9334.x;\n        }\n        if (_9430 > 0.5f)\n        {\n            _9453 = _9334.y;\n        }\n        else\n        {\n            _9453 = 1.0f - _9334.y;\n        }\n        if (_9434 > 0.5f)\n        {\n            _9467 = _9334.z;\n        }\n        else\n        {\n            _9467 = 1.0f - _9334.z;\n        }\n        float _9477 = (_9440 * _9453) * _9467;\n        if (!(_9477 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9490 = min(_9330 + float3(_9426, _9430, _9434), _9321);\n        int _9510 = int(((_9254.x + _9490.x) + (_9249.x * (_9490.y + (_9249.y * _9490.z)))) + 0.5f);\n        float2 _9525 = float2(float(_9510 % _9350) * 10.0f, 1024.0f + (float(_9510 / _9350) * 11.0f));\n        float2 param_4 = _9525 + float2(9.5f, 10.5f);\n        float4 _9533 = fa_gi_fetch(param_4);\n        bool _9536 = _9533.y < 0.5f;\n        bool _9545;\n        if (!_9536)\n        {\n            _9545 = _9533.x > _9259.y;\n        }\n        else\n        {\n            _9545 = _9536;\n        }\n        if (_9545)\n        {\n            continue;\n        }\n        float3 _9557 = _9345 - (_9284 + (_9490 * _9277));\n        float _9560 = length(_9557);\n        float3 _9566 = _9557 / max(_9560, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9576 = max(9.9999997473787516355514526367188e-05f, (dot(-_9566, n) + 1.0f) * 0.5f);\n        float w = _9477 * (_9576 * _9576);\n        float3 param_5 = _9566;\n        float2 param_6 = (_9525 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9595 = fa_gi_fetch(param_6);\n        float _9602 = _9560 / max(_9254.z, 9.9999997473787516355514526367188e-05f);\n        float _9605 = _9595.x;\n        if (_9602 > _9605)\n        {\n            float _9618 = max(_9595.y - (_9605 * _9605), 0.0f);\n            float _9623 = _9602 - _9605;\n            float _9632 = _9618 / max(_9618 + (_9623 * _9623), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9632 * _9632) * _9632);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9525 + float2(0.5f, 10.5f);\n        float2 param_8 = _9525 + float2(1.5f, 10.5f);\n        float2 param_9 = _9525 + float2(2.5f, 10.5f);\n        float2 param_10 = _9525 + float2(3.5f, 10.5f);\n        float2 param_11 = _9525 + float2(4.5f, 10.5f);\n        float2 param_12 = _9525 + float2(5.5f, 10.5f);\n        float2 param_13 = _9525 + float2(6.5f, 10.5f);\n        float2 param_14 = _9525 + float2(7.5f, 10.5f);\n        float2 param_15 = _9525 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9355)) + (fa_gi_fetch(param_9).xyz * _9359)) + (fa_gi_fetch(param_10).xyz * _9363)) + (fa_gi_fetch(param_11).xyz * _9370)) + (fa_gi_fetch(param_12).xyz * _9377)) + (fa_gi_fetch(param_13).xyz * _9386)) + (fa_gi_fetch(param_14).xyz * _9393)) + (fa_gi_fetch(param_15).xyz * _9406)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9306 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9756;\n    if (_708_fa_gi.z > 0.5f)\n    {\n        _9756 = _9259.x;\n    }\n    else\n    {\n        _9756 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9254.w * _9756);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9780 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    int _9785 = int(_708_fa_gi.x + 0.5f);\n    int _9790 = int(_708_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9790) && (k < 8); k++)\n    {\n        int param = _9785 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9780;\n        float3 _9815 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9820 = param_3 * left;\n        acc += (_9815 * _9820);\n        left -= _9820;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_708_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9849 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9849;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_708_fa_gi_px.x > 0.5f)\n    {\n        float4 _9891 = float4(fa_world_pos, 1.0f);\n        float2 _9910 = float2(dot(_708_fa_ct_vpx, _9891), dot(_708_fa_ct_vpy, _9891)) / max(dot(_708_fa_ct_vpw, _9891), 9.9999997473787516355514526367188e-05f).xx;\n        float _9919;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _9919 = (_9910.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9919 = 0.5f - (_9910.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9910.x * 0.5f) + 0.5f, _9919) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_708_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _708_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_708_fa_cl_info.x) + int(_708_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_708_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6879;\n    if (fa_lm.z > 0.5f)\n    {\n        _6879 = 0.0f;\n    }\n    else\n    {\n        _6879 = 1.0f - clamp(_708_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6890 = _6879 < 1.0f;\n    bool _6896;\n    if (_6890)\n    {\n        int param = li;\n        _6896 = fa_light_baked(param);\n    }\n    else\n    {\n        _6896 = _6890;\n    }\n    return _6896 ? _6879 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _776_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _776_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _895 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _908 = (c - (ru * hx)) - p;\n        float3 _914 = ru * (2.0f * hx);\n        float _920 = max(dot(_914, _914), 9.9999999392252902907785028219223e-09f);\n        float _924 = dot(_908, _914);\n        float t = clamp((-_924) / _920, 0.0f, 1.0f);\n        if (_895)\n        {\n            float _939 = dot(r, _914);\n            float _945 = _920 - (_939 * _939);\n            if (abs(_945) > (9.9999997473787516355514526367188e-06f * _920))\n            {\n                t = clamp(((dot(r, _908) * _939) - _924) / _945, 0.0f, 1.0f);\n            }\n        }\n        return (p + _908) + (_914 * t);\n    }\n    float3 q = p;\n    float _977 = dot(r, axis);\n    bool _985;\n    if (_895)\n    {\n        _985 = abs(_977) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _985 = _895;\n    }\n    if (_985)\n    {\n        float _995 = dot(c - p, axis) / _977;\n        if (_995 > 0.0f)\n        {\n            q = p + (r * _995);\n        }\n    }\n    float3 _1008 = q - c;\n    float2 xy = float2(dot(_1008, ru), dot(_1008, uu));\n    if (shape > 0.5f)\n    {\n        float _1023 = length(xy);\n        if (_1023 > hx)\n        {\n            xy *= (hx / _1023);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_661 >= _657.z)\n        {\n            _685 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _671 = _685;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _815 = dot(d, right);\n    float _819 = dot(d, up);\n    float _830;\n    if (((_815 * _815) + (_819 * _819)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _830 = atan2(_819, _815) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _830 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_830 - floor(_830)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1061 = fa_light_base(param);\n    bool _1065 = _708_fa_ambient.w > 4.5f;\n    int param_1 = _1061;\n    float4 _1069 = fa_light_texel(param_1);\n    int param_2 = _1061 + 1;\n    float4 _1074 = fa_light_texel(param_2);\n    float _1077 = _1074.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1089 = _1065 && (_1077 > 2.5f);\n    fa_light_is_area = _1089;\n    bool _1091 = _1077 < 0.5f;\n    float3 l;\n    if (_1091)\n    {\n        l = normalize(_1069.xyz);\n        if (_1065)\n        {\n            int param_3 = _1061 + 6;\n            float4 _1105 = fa_light_texel(param_3);\n            if (_1105.z > 0.5f)\n            {\n                int param_4 = _1061 + 4;\n                float4 _1115 = fa_light_texel(param_4);\n                int param_5 = _1061 + 5;\n                float4 _1120 = fa_light_texel(param_5);\n                float2 param_6 = _1105.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1115.xyz) * _1115.w, (-dot(world_pos, _1120.xyz)) * _1120.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1150 = _1069.xyz;\n        float3 _1152 = _1150 - world_pos;\n        float3 to_light = _1152;\n        float _1155 = length(_1152);\n        float reach = _1155;\n        bool front = true;\n        if (_1089)\n        {\n            int param_8 = _1061 + 7;\n            reach = max(_1155 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1061 + 4;\n            float4 _1179 = fa_light_texel(param_9);\n            int param_10 = _1061 + 5;\n            float4 _1184 = fa_light_texel(param_10);\n            int param_11 = _1061 + 6;\n            float4 _1189 = fa_light_texel(param_11);\n            float _1190 = _1189.w;\n            int param_12 = _1061 + 2;\n            float3 _1197 = normalize(fa_light_texel(param_12).xyz);\n            bool _1199 = _1190 > 1.5f;\n            bool _1207;\n            if (!_1199)\n            {\n                _1207 = dot(_1197, to_light) < 0.0f;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            front = _1207;\n            float3 r = 0.0f.xxx;\n            float3 _1216 = _708_fa_camera_pos.xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5f;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-normalize(_1216), normalize(n));\n            }\n            float3 param_13 = _1150;\n            float3 param_14 = _1197;\n            float3 param_15 = _1179.xyz;\n            float3 param_16 = _1184.xyz;\n            float param_17 = _1179.w;\n            float param_18 = _1184.w;\n            float param_19 = _1190;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / max(_1264, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1278 = reach / max(_1069.w, 0.001000000047497451305389404296875f);\n        float _1284 = clamp(1.0f - (_1278 * _1278), 0.0f, 1.0f);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0f;\n        }\n        atten = _1286;\n        bool _1297 = _1077 < 2.5f;\n        if ((_1077 > 1.5f) && _1297)\n        {\n            int param_22 = _1061 + 2;\n            float4 _1305 = fa_light_texel(param_22);\n            float _1315 = _1305.w;\n            int param_23 = _1061 + 3;\n            float4 _1320 = fa_light_texel(param_23);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5f)\n            {\n                cos_inner = lerp(_1315, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, normalize(_1305.xyz)));\n        }\n        if (_1065 && (_1077 < 1.5f))\n        {\n            int param_24 = _1061 + 6;\n            float4 _1345 = fa_light_texel(param_24);\n            if (_1345.z > 0.5f)\n            {\n                float3 _1353 = -to_light;\n                int param_25 = _1061 + 4;\n                int param_26 = _1061 + 5;\n                float3 _1367 = fa_light_texel(param_25).xyz;\n                float3 _1371 = fa_light_texel(param_26).xyz;\n                float3 _1380 = float3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                float3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1411 = float2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1415 = _1384 / 3;\n                float2 param_31 = _1345.xy + (float2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1411.x), 0.5f - (0.5f * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1061 + 7;\n            float4 _1445 = fa_light_texel(param_33);\n            if (_1445.z > 0.5f)\n            {\n                int param_34 = _1061 + 2;\n                int param_35 = _1061 + 4;\n                int param_36 = _1061 + 5;\n                float2 param_37 = _1445.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1065 && _1297)\n            {\n                int param_42 = _1061 + 6;\n                float4 _1492 = fa_light_texel(param_42);\n                int param_43 = _1061 + 7;\n                float4 _1497 = fa_light_texel(param_43);\n                bool _1500 = _1492.z > 0.5f;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5f;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1061 + 2;\n                    float4 _1514 = fa_light_texel(param_44);\n                    float3 _1518 = normalize(_1514.xyz);\n                    int param_45 = _1061 + 4;\n                    float4 _1523 = fa_light_texel(param_45);\n                    int param_46 = _1061 + 5;\n                    float4 _1528 = fa_light_texel(param_46);\n                    if (_1500)\n                    {\n                        float3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5f / max(dot(_1536, _1518) * (sqrt(max(1.0f - (_1543 * _1543), 0.0f)) / max(_1543, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1492.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1536, _1523.xyz) * _1559), 0.5f - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1497.z > 0.5f)\n                    {\n                        float2 param_49 = _1497.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1518;\n                        float3 param_52 = _1523.xyz;\n                        float3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11151 = _1074.xyz * atten;\n    if (_1065)\n    {\n        _11151 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1091)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1077 > 1.5f) && (_1077 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11162 = { l, _11151, atten, 1.0f, dist, _1628 };\n    return _11162;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = _2370_fa_shadow_split.z;\n            }\n            else\n            {\n                _2384 = _2370_fa_shadow_split.w;\n            }\n            _2376 = _2384;\n        }\n        _2360 = _2376;\n    }\n    return _2360;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1);\n    float _2421;\n    if (conv.x < 0.5f)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2467 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2473 = float2(cos(_2467), sin(_2467));\n    float2 dir = _2473;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0f)\n        {\n            _2482 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2501 = clamp((_2482 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2520 = sqrt((float(i) + 0.5f) * 0.0625f) * _2501;\n            float2 param_3 = uv + (dir * (_2370_fa_shadow_bias.zw * _2520));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2534 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2534 < (zr - (_2520 * plane)))\n            {\n                sum += _2534;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2562 = sum / cnt;\n        float _2572;\n        if (k < 0.0f)\n        {\n            _2572 = (-k) / max(_2562, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        radius = clamp(((max(zr - _2562, 0.0f) * unit) * _2572) / texel_m, 1.5f, 16.0f);\n        dir = _2473;\n    }\n    float lit = 0.0f;\n    int _2598 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2598; i_1++)\n    {\n        float _2617 = sqrt((float(i_1) + 0.5f) / float(_2598)) * radius;\n        float2 param_7 = uv + (dir * (_2370_fa_shadow_bias.zw * _2617));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2617 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2598);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2663 = max(_2370_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2668 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2674 = sqrt(1.0f - (_2668 * _2668));\n    float _2682 = min(_2674 / max(_2668, 0.20000000298023223876953125f), 4.0f);\n    float _2687;\n    if (_2370_fa_shadow_bias.y > 0.0f)\n    {\n        _2687 = _2370_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2687 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float4 _2712 = mul(float4(world + (n * (_2687 * _2674)), 1.0f), _2370_fa_shadow_mat[ci]);\n    float _2719 = _2712.x;\n    bool _2722 = _2719 < _2370_fa_shadow_rect[ci].x;\n    bool _2731;\n    if (!_2722)\n    {\n        _2731 = _2719 > _2370_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2731 = _2722;\n    }\n    bool _2740;\n    if (!_2731)\n    {\n        _2740 = _2712.y < _2370_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2740 = _2731;\n    }\n    bool _2749;\n    if (!_2740)\n    {\n        _2749 = _2712.y > _2370_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2749 = _2740;\n    }\n    bool _2756;\n    if (!_2749)\n    {\n        _2756 = _2712.z > 1.0f;\n    }\n    else\n    {\n        _2756 = _2749;\n    }\n    if (_2756)\n    {\n        return -1.0f;\n    }\n    float _2764;\n    if (_2370_fa_shadow_bias.x > 0.0f)\n    {\n        _2764 = _2370_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2764 = 1.5f * _2370_fa_shadow_info[ci].x;\n    }\n    float2 param = _2712.xy;\n    float4 param_1 = _2370_fa_shadow_rect[ci];\n    float param_2 = _2712.z - ((_2764 * (1.0f + (0.5f * _2682))) / _2663);\n    float param_3 = _2370_fa_shadow_info[ci].x;\n    float param_4 = _2663;\n    float param_5 = _2663 * 0.25f;\n    float param_6 = ((_2370_fa_shadow_info[ci].x * min(_2682, 3.0f)) * 0.5f) / _2663;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2370_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2370_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_708_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3142 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    if (_3142 < 1)\n    {\n        return 1.0f;\n    }\n    float _3157 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    int param = _3142 - 1;\n    if (_3157 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3169 = _3142 > 1;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3157 > _2370_fa_shadow_split.x;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 1;\n    }\n    bool _3180 = _3142 > 2;\n    bool _3187;\n    if (_3180)\n    {\n        _3187 = _3157 > _2370_fa_shadow_split.y;\n    }\n    else\n    {\n        _3187 = _3180;\n    }\n    if (_3187)\n    {\n        ci = 2;\n    }\n    bool _3191 = _3142 > 3;\n    bool _3198;\n    if (_3191)\n    {\n        _3198 = _3157 > _2370_fa_shadow_split.z;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    if (_3198)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3209 = min(_3142, 4);\n    float _3250;\n    for (int c = ci; c < _3209; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3229 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3229;\n            break;\n        }\n        if (_3229 < 0.0f)\n        {\n            continue;\n        }\n        s = _3229;\n        ci = c;\n        if (_2370_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3250 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3250 = _2370_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3269 = _2370_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3250, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3157 - (fa_shadow_split_at(param_7) - _3269)) / _3269, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3301;\n        if ((ci + 1) < _3142)\n        {\n            _3301 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3301 = 1.0f;\n        }\n        s = lerp(s, _3301, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3409 = _708_fa_ct_b.y > 0.5f;\n    bool _3415;\n    if (_3409)\n    {\n        _3415 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3415 = _3409;\n    }\n    if (_3415)\n    {\n        float _3429 = dot(_708_fa_ct_fwd.xyz, fa_world_pos) + _708_fa_ct_fwd.w;\n        float4 _3437 = float4(fa_world_pos, 1.0f);\n        float _3443 = dot(_708_fa_ct_vpw, _3437);\n        if (_3443 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3462 = float2(dot(_708_fa_ct_vpx, _3437), dot(_708_fa_ct_vpy, _3437)) / _3443.xx;\n            float _3467 = (_3462.x * 0.5f) + 0.5f;\n            float _3471;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _3471 = (_3462.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3471 = 0.5f - (_3462.y * 0.5f);\n            }\n            bool _3487 = _3467 >= 0.0f;\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3467 < 1.0f;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3471 >= 0.0f;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3471 < 1.0f;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            if (_3505)\n            {\n                float4 _3530 = fa_screen_tex.Load(int3(clamp(int2(float2(_3467, _3471) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3533 = _3530.w > 0.5f;\n                bool _3549;\n                if (_3533)\n                {\n                    _3549 = abs(_3429 - _3530.x) <= (((0.00200000009499490261077880859375f * _3429) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3549 = _3533;\n                }\n                if (_3549)\n                {\n                    rt_hit = true;\n                    rt_vis = _3530.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3556 = !rt_hit;\n    bool _3563;\n    if (!_3556)\n    {\n        _3563 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3563 = _3556;\n    }\n    if (_3563)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3579;\n        if (_708_fa_ct_b.z > 0.5f)\n        {\n            _3579 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3579 = rt_vis;\n        }\n        return _3579;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3602 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3605 = _3602.w > 0.5f;\n    bool _3615;\n    if (_3605)\n    {\n        _3615 = abs(d - _3602.x) <= tol;\n    }\n    else\n    {\n        _3615 = _3605;\n    }\n    if (_3615)\n    {\n        best = min(best, mod(floor(_3602.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2822 = _708_fa_pbr.z < 0.5f;\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2842 = fa_light_texel(param);\n    float _2843 = _2842.x;\n    if (_2843 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2852 = int(_2843 + 0.5f);\n    int param_1 = _2852;\n    float4 _2856 = fa_light_texel(param_1);\n    int param_2 = _2852 + 1;\n    float4 _2861 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2864 = _2856.y;\n    if (_2864 > 0.0f)\n    {\n        float _2881 = 1.0f - smoothstep(0.75f * _2864, _2864, length(world - _2370_fa_shadow_eye.xyz));\n        fade = _2881;\n        if (_2881 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2856.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2905 = (_2852 + 2) + (face * 6);\n    int param_4 = _2905;\n    int param_5 = _2905 + 1;\n    int param_6 = _2905 + 3;\n    float4 _2919 = fa_light_texel(param_6);\n    int param_7 = _2905 + 4;\n    float4 _2924 = fa_light_texel(param_7);\n    int param_8 = _2905 + 5;\n    float4 _2929 = fa_light_texel(param_8);\n    float _2941 = _2929.x * max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2946 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2969 = clamp(dot(n, _2919.xyz), -1.0f, 1.0f);\n    float _2988 = min(sqrt(1.0f - (_2969 * _2969)) / max(abs(dot(n, world - lpos)) / max(dot(_2919, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2991 = _2861.y;\n    float _2993;\n    if (_2991 > 0.0f)\n    {\n        _2993 = _2991;\n    }\n    else\n    {\n        _2993 = 1.5f * _2941;\n    }\n    float4 _3013 = float4(world + (n * (_2993 * sqrt(1.0f - (_2946 * _2946)))), 1.0f);\n    float _3017 = dot(_2919, _3013);\n    float _3020 = _2929.y;\n    if (_3017 < _3020)\n    {\n        return 1.0f;\n    }\n    float2 _3035 = float2(dot(fa_light_texel(param_4), _3013), dot(fa_light_texel(param_5), _3013)) / _3017.xx;\n    float _3037 = _3035.x;\n    bool _3040 = _3037 < _2924.x;\n    bool _3049;\n    if (!_3040)\n    {\n        _3049 = _3037 > _2924.z;\n    }\n    else\n    {\n        _3049 = _3040;\n    }\n    bool _3058;\n    if (!_3049)\n    {\n        _3058 = _3035.y < _2924.y;\n    }\n    else\n    {\n        _3058 = _3049;\n    }\n    bool _3067;\n    if (!_3058)\n    {\n        _3067 = _3035.y > _2924.w;\n    }\n    else\n    {\n        _3067 = _3058;\n    }\n    if (_3067)\n    {\n        return 1.0f;\n    }\n    float _3073 = _2861.x;\n    float _3075;\n    if (_3073 > 0.0f)\n    {\n        _3075 = _3073;\n    }\n    else\n    {\n        _3075 = 1.5f * _2941;\n    }\n    float2 param_9 = _3035;\n    float4 param_10 = _2924;\n    float param_11 = _3017 - (_3075 * (1.0f + (0.5f * _2988)));\n    float param_12 = _2941;\n    float param_13 = 1.0f;\n    float param_14 = _2929.z * 0.25f;\n    float param_15 = (_2941 * min(_2988, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3020, _2929.z);\n    int param_17 = int(_2856.z + 0.5f);\n    float param_18 = _2856.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3635 = _708_fa_ct_b.w > 0.5f;\n    bool _3641;\n    if (_3635)\n    {\n        _3641 = _708_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3641 = _3635;\n    }\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _2370_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    if (_3647)\n    {\n        int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3659 = fa_light_texel(param);\n        float _3660 = _3659.z;\n        if (_3660 > 0.5f)\n        {\n            traced = true;\n            float _3673 = dot(_708_fa_ct_fwd.xyz, world) + _708_fa_ct_fwd.w;\n            float _3679 = ((0.00200000009499490261077880859375f * _3673) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3685 = float4(world, 1.0f);\n            float _3690 = dot(_708_fa_ct_vpw, _3685);\n            if (_3690 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3707 = float2(dot(_708_fa_ct_vpx, _3685), dot(_708_fa_ct_vpy, _3685)) / _3690.xx;\n                float _3712 = (_3707.x * 0.5f) + 0.5f;\n                float _3716;\n                if (_708_fa_ct_a.y > 0.5f)\n                {\n                    _3716 = (_3707.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3716 = 0.5f - (_3707.y * 0.5f);\n                }\n                bool _3732 = _3712 >= 0.0f;\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3712 < 1.0f;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3716 >= 0.0f;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3716 < 1.0f;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                if (_3750)\n                {\n                    int2 _3757 = int2(_708_fa_ct_a.zw);\n                    int2 _3768 = clamp(int2(float2(_3712, _3716) * _708_fa_ct_a.zw), int2(0, 0), _3757 - int2(1, 1));\n                    float _3772;\n                    if (_3660 < 1.5f)\n                    {\n                        _3772 = 1.0f;\n                    }\n                    else\n                    {\n                        _3772 = (_3660 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3787 = fa_screen_tex.Load(int3(_3768, 0));\n                    bool _3790 = _3787.w > 0.5f;\n                    bool _3800;\n                    if (_3790)\n                    {\n                        _3800 = abs(_3673 - _3787.x) <= _3679;\n                    }\n                    else\n                    {\n                        _3800 = _3790;\n                    }\n                    if (_3800)\n                    {\n                        best = mod(floor(_3787.z / _3772), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3768 + int2(-1, -1);\n                        int2 param_2 = _3757;\n                        float param_3 = _3673;\n                        float param_4 = _3679;\n                        float param_5 = _3772;\n                        float param_6 = best;\n                        float _3826 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3826;\n                        int2 param_7 = _3768 + int2(0, -1);\n                        int2 param_8 = _3757;\n                        float param_9 = _3673;\n                        float param_10 = _3679;\n                        float param_11 = _3772;\n                        float param_12 = _3826;\n                        float _3841 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3841;\n                        int2 param_13 = _3768 + int2(1, -1);\n                        int2 param_14 = _3757;\n                        float param_15 = _3673;\n                        float param_16 = _3679;\n                        float param_17 = _3772;\n                        float param_18 = _3841;\n                        float _3856 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3856;\n                        int2 param_19 = _3768 + int2(-1, 0);\n                        int2 param_20 = _3757;\n                        float param_21 = _3673;\n                        float param_22 = _3679;\n                        float param_23 = _3772;\n                        float param_24 = _3856;\n                        float _3871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3871;\n                        int2 param_25 = _3768 + int2(1, 0);\n                        int2 param_26 = _3757;\n                        float param_27 = _3673;\n                        float param_28 = _3679;\n                        float param_29 = _3772;\n                        float param_30 = _3871;\n                        float _3886 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3886;\n                        int2 param_31 = _3768 + int2(-1, 1);\n                        int2 param_32 = _3757;\n                        float param_33 = _3673;\n                        float param_34 = _3679;\n                        float param_35 = _3772;\n                        float param_36 = _3886;\n                        float _3901 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3901;\n                        int2 param_37 = _3768 + int2(0, 1);\n                        int2 param_38 = _3757;\n                        float param_39 = _3673;\n                        float param_40 = _3679;\n                        float param_41 = _3772;\n                        float param_42 = _3901;\n                        float _3916 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3916;\n                        int2 param_43 = _3768 + int2(1, 1);\n                        int2 param_44 = _3757;\n                        float param_45 = _3673;\n                        float param_46 = _3679;\n                        float param_47 = _3772;\n                        float param_48 = _3916;\n                        float _3931 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3931;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3934 = !traced;\n    bool _3941;\n    if (!_3934)\n    {\n        _3941 = _708_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3941 = _3934;\n    }\n    if (_3941)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6093 = _708_fa_ct_a.x < 0.5f;\n    bool _6100;\n    if (!_6093)\n    {\n        _6100 = _2370_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2370_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6113 = fa_light_texel(param);\n    float _6114 = _6113.y;\n    float len = _6114;\n    if (_6114 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6126 = length(world - _708_fa_camera_pos.xyz);\n    float _6135 = 1.0f - smoothstep(0.5f * _708_fa_ct_b.x, _708_fa_ct_b.x, _6126);\n    if (_6135 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6141 = len;\n    float _6144 = min(_6141, 0.89999997615814208984375f * dist);\n    len = _6144;\n    float _6149 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6126);\n    float _6154 = _6149 + (0.5f * _6144);\n    float3 _6160 = world + (gn * _6149);\n    float _6162 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6223;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6177 = (float(k) + _6162) * 0.083333335816860198974609375f;\n        float3 _6185 = _6160 + (l * (_6177 * len));\n        float4 _6191 = float4(_6185, 1.0f);\n        float _6196 = dot(_708_fa_ct_vpw, _6191);\n        if (_6196 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6214 = float2(dot(_708_fa_ct_vpx, _6191), dot(_708_fa_ct_vpy, _6191)) / _6196.xx;\n        float _6218 = _6214.x * 0.5f;\n        float _6219 = _6218 + 0.5f;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6223 = (_6214.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6223 = 0.5f - (_6214.y * 0.5f);\n        }\n        bool _6239 = _6219 < 0.0f;\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6219 >= 1.0f;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        bool _6253;\n        if (!_6246)\n        {\n            _6253 = _6223 < 0.0f;\n        }\n        else\n        {\n            _6253 = _6246;\n        }\n        bool _6260;\n        if (!_6253)\n        {\n            _6260 = _6223 >= 1.0f;\n        }\n        else\n        {\n            _6260 = _6253;\n        }\n        if (_6260)\n        {\n            break;\n        }\n        float4 _6284 = fa_screen_tex.Load(int3(clamp(int2(float2(_6219, _6223) * _708_fa_ct_a.zw), int2(0, 0), int2(_708_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6284.w < 0.5f)\n        {\n            continue;\n        }\n        float _6302 = (dot(_708_fa_ct_fwd.xyz, _6185) + _708_fa_ct_fwd.w) - _6284.x;\n        if ((_6302 > _6149) && (_6302 < _6154))\n        {\n            occ = max(occ, (1.0f - (_6177 * _6177)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6219, 0.5f - _6218), min(_6223, 1.0f - _6223))));\n        }\n    }\n    return 1.0f - (occ * _6135);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6964 = fa_baked_keep(param);\n    if (_6964 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11232 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11232;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6990 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11234 = _6990.color;\n    float _11235 = _6990.attenuation;\n    float _11236 = _6990.shadow;\n    bool _6993 = _6990.type == 0;\n    if (_6993 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6990.direction;\n        float _7004 = fa_shadow_factor(param_5, param_6);\n        _11236 = _7004;\n        _11234 *= _7004;\n    }\n    else\n    {\n        bool _7015 = _6990.type != 0;\n        bool _7021;\n        if (_7015)\n        {\n            _7021 = _11235 > 0.0f;\n        }\n        else\n        {\n            _7021 = _7015;\n        }\n        if (_7021)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6990.direction;\n            float _7040 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11236 = _7040;\n            _11234 *= _7040;\n        }\n    }\n    bool _7050 = _708_fa_ct_a.x > 0.5f;\n    bool _7056;\n    if (_7050)\n    {\n        _7056 = _11235 > 0.0f;\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    if (_7056)\n    {\n        float _7063;\n        if (_6993)\n        {\n            _7063 = 1000000000.0f;\n        }\n        else\n        {\n            _7063 = _6990._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6990.direction;\n        float param_18 = _7063;\n        float _7081 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11236 *= _7081;\n        _11234 *= _7081;\n    }\n    float _7094 = _11235;\n    float _7095 = _7094 * _6964;\n    _11235 = _7095;\n    float3 _7099 = _11234;\n    float3 _7100 = _7099 * _6964;\n    _11234 = _7100;\n    LightSample _11251 = { _6990.direction, _7100, _7095, _11236, _6990._distance, _6990.type };\n    return _11251;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7134 = v - (n * dot(v, n));\n    float3 t = _7134;\n    float _7138 = dot(_7134, _7134);\n    float l2 = _7138;\n    if (_7138 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7148;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7148 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7148 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7148;\n        l2 = dot(_7148, _7148);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7535;\n    if ((j == 0) || (j == 7))\n    {\n        _7535 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7545;\n        if ((j == 3) || (j == 4))\n        {\n            _7545 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7545 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7535 = _7545;\n    }\n    float _7566;\n    if ((j == 1) || (j == 2))\n    {\n        _7566 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7575;\n        if ((j == 5) || (j == 6))\n        {\n            _7575 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7575 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7566 = _7575;\n    }\n    return (pc + (ex * _7535)) + (ey * _7566);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7183 = dot(a, a);\n    float _7187 = dot(b, b);\n    if ((_7183 < 1.0000000195414813782625560981111e-24f) || (_7187 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7201 = a * rsqrt(_7183);\n    float3 _7206 = b * rsqrt(_7187);\n    float _7210 = dot(_7201, _7206);\n    float _7213 = abs(_7210);\n    float g = (((((((((((0.0416471660137176513671875f * _7213) - 0.1924748718738555908203125f) * _7213) + 0.4179156124591827392578125f) * _7213) - 0.616057217121124267578125f) * _7213) + 0.777722418308258056640625f) * _7213) - 0.999542415142059326171875f) * _7213) + 1.570791721343994140625f;\n    if (_7210 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7210 * _7210), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7201, _7206) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7270 = a.z > 0.0f;\n    bool _7274 = b.z > 0.0f;\n    if (_7270 && _7274)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7270 != _7274)\n        {\n            float3 _7309 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7309.z = 0.0f;\n            if (_7270)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7309;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7309;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7309;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7309;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7358 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7384 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7410 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7436 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7358;\n    float3 param_1 = _7384;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7384;\n    float3 param_7 = _7410;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7410;\n    float3 param_13 = _7436;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7436;\n    float3 param_19 = _7358;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7604 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7622;\n    for (int k = 0; k < (2 * _7604); k++)\n    {\n        bool _7619 = k >= _7604;\n        if (_7619)\n        {\n            _7622 = k - _7604;\n        }\n        else\n        {\n            _7622 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7604 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7668 = 2 * _7622;\n            int param_4 = _7668 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7668 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7668 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7705 = _7619.xxxx;\n        float4 param_16 = float4(_7705.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7705.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7705.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7705.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7716 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7619)\n        {\n            float2 _11504 = sum;\n            _11504.y = _11504.y + _7716;\n            sum = _11504;\n        }\n        else\n        {\n            float2 _11507 = sum;\n            _11507.x = _11507.x + _7716;\n            sum = _11507;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7740 = fa_light_base(param);\n    int param_1 = _7740;\n    int param_2 = _7740 + 1;\n    int param_3 = _7740 + 2;\n    int param_4 = _7740 + 4;\n    float4 _7762 = fa_light_texel(param_4);\n    int param_5 = _7740 + 5;\n    float4 _7767 = fa_light_texel(param_5);\n    int param_6 = _7740 + 6;\n    float4 _7772 = fa_light_texel(param_6);\n    float _7773 = _7772.w;\n    float3 _7778 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7780 = _7773 < 1.5f;\n    bool _7787;\n    if (_7780)\n    {\n        _7787 = dot(normalize(fa_light_texel(param_3).xyz), _7778) >= 0.0f;\n    }\n    else\n    {\n        _7787 = _7780;\n    }\n    if (_7787)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7796 = (_7773 > 0.5f) && _7780;\n    float _7800 = _7796 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7803 = _7762.xyz;\n    float _7805 = _7762.w;\n    float3 _7811 = _7767.xyz;\n    float _7813 = _7767.w;\n    float3 up = _7811 * (_7813 * _7800);\n    float _7819;\n    if (_7796)\n    {\n        _7819 = (3.1415927410125732421875f * _7805) * _7805;\n    }\n    else\n    {\n        _7819 = (4.0f * _7805) * _7813;\n    }\n    if (_7773 > 1.5f)\n    {\n        float3 _7845 = cross(_7803, -_7778);\n        float3 perp = _7845;\n        float _7849 = dot(_7845, _7845);\n        float3 _7852;\n        if (_7849 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7852 = perp * rsqrt(_7849);\n        }\n        else\n        {\n            _7852 = _7811;\n        }\n        perp = _7852;\n        up = _7852 * _7813;\n    }\n    float _7873 = max(_7819, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7883 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7883;\n    float3 param_10 = n;\n    float3 param_11 = _7778;\n    float3 param_12 = _7883;\n    float3 param_13 = n;\n    float3 param_14 = _7803 * (_7805 * _7800);\n    float3 param_15 = _7883;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7914 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7914;\n    float2 param_21 = _7914 + float2(64.0f, 0.0f);\n    float4 _7924 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7773;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7936 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7936.x) + (((f0 * _7924.x) + ((f90.xxx - f0) * _7924.y)) * _7936.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7778, _7778)) + _7873) / _7873) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5704 = 1.0f / alpha;\n    return ((2.0f + _5704) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5704)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5739 = max(dot(L.nc, l), 0.0f);\n    float _5745 = max(dot(L.nc, h), 0.0f);\n    float _5754 = ((_5745 * _5745) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5754) * _5754)) * (0.5f / max(lerp((2.0f * _5739) * L.coat_ndv, _5739 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5739)) * _5739;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7973;\n    if (L.sheen_on)\n    {\n        _7973 = L.sheen_scale;\n    }\n    else\n    {\n        _7973 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7973);\n    float3 _7986 = normalize(l + v);\n    int param = li;\n    float3 _7997 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8006 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7986), 0.0f);\n        float param_3 = _8006;\n        float param_4 = ndv;\n        result += ((L.sheen * _7997) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8006)) * _8006) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7986;\n        float param_8 = max(dot(v, _7986), 0.0f);\n        result += (_7997 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5607 = tdh / at;\n    float _5611 = bdh / ab;\n    float _5623 = ((_5607 * _5607) + (_5611 * _5611)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5623) * _5623);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5807 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5811 = max(_5807 * 0.25f, 1.0f);\n    float _5833 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5837 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5833) * pow(sqrt(max(1.0f - (_5833 * _5833), 0.0f)), _5807)) * (_5807 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5837) * pow(sqrt(max(1.0f - (_5837 * _5837), 0.0f)), _5811)) * (_5811 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5884 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5897 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5963 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5963) * _5963);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5897;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5897 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5884, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5884));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4869 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4872 = _4869.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4872 * _4872, exp2((-9.27999973297119140625f) * ndv)) * _4872) + _4869.y)) + _4869.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4300 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4307 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4314 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4320 = dot(bx.xyz, d);\n    float _4324 = dot(by.xyz, d);\n    float _4328 = dot(bz.xyz, d);\n    float _4334;\n    if (_4320 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4334 = (1.0f - _4300) / _4320;\n    }\n    else\n    {\n        float _4348;\n        if (_4320 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4348 = ((-1.0f) - _4300) / _4320;\n        }\n        else\n        {\n            _4348 = 1000000015047466219876688855040.0f;\n        }\n        _4334 = _4348;\n    }\n    float tx = _4334;\n    float _4365;\n    if (_4324 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4365 = (1.0f - _4307) / _4324;\n    }\n    else\n    {\n        float _4378;\n        if (_4324 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4378 = ((-1.0f) - _4307) / _4324;\n        }\n        else\n        {\n            _4378 = 1000000015047466219876688855040.0f;\n        }\n        _4365 = _4378;\n    }\n    float ty = _4365;\n    float _4394;\n    if (_4328 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4394 = (1.0f - _4314) / _4328;\n    }\n    else\n    {\n        float _4407;\n        if (_4328 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4407 = ((-1.0f) - _4314) / _4328;\n        }\n        else\n        {\n            _4407 = 1000000015047466219876688855040.0f;\n        }\n        _4394 = _4407;\n    }\n    float _4419 = tx;\n    float _4422 = (_4419 > 0.0f) ? _4419 : 1000000015047466219876688855040.0f;\n    tx = _4422;\n    float _4423 = ty;\n    float _4426 = (_4423 > 0.0f) ? _4423 : 1000000015047466219876688855040.0f;\n    ty = _4426;\n    float _4436 = min(_4422, min(_4426, (_4394 > 0.0f) ? _4394 : 1000000015047466219876688855040.0f));\n    if (_4436 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4452 = (fa_world_pos + (d * _4436)) - posw.xyz;\n    float3 _4457;\n    if (dot(_4452, _4452) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4457 = normalize(_4452);\n    }\n    else\n    {\n        _4457 = d;\n    }\n    return _4457;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4132;\n    if (lv == 0)\n    {\n        _4132 = 0.0f;\n    }\n    else\n    {\n        _4132 = res + 2.0f;\n    }\n    float _4142;\n    if (lv == 0)\n    {\n        _4142 = 0.0f;\n    }\n    else\n    {\n        _4142 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4132, _4142)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4188;\n    if (res > 64.5f)\n    {\n        _4188 = 5.0f;\n    }\n    else\n    {\n        _4188 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4203 = clamp(rough, 0.0f, 1.0f) * (_4188 - 1.0f);\n    int _4210 = int(min(floor(_4203), _4188 - 2.0f));\n    float _4215 = _4203 - float(_4210);\n    float3 param = d;\n    float2 _4219 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4210;\n    float2 param_4 = _4219;\n    float3 _4229 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4215 < 0.00200000009499490261077880859375f)\n    {\n        return _4229;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4210 + 1;\n    float2 param_8 = _4219;\n    return lerp(_4229, fa_probe_level(param_5, param_6, param_7, param_8), _4215.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4483 = (1.0f - _708_fa_rpa_tile.w) - _708_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4487 = _4483 > 0.0005000000237487256526947021484375f;\n    bool _4494;\n    if (_4487)\n    {\n        _4494 = _708_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4494 = _4487;\n    }\n    if (_4494)\n    {\n        float _4500 = rough * rough;\n        float _4531 = 0.60000002384185791015625f * _4500;\n        outc = lerp(lerp(_708_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_708_fa_env_horizon.xyz, _708_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4500)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4531, 0.0500000007450580596923828125f + _4531, d.y).xxx), ((_708_fa_env_sky.xyz + _708_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4500 * 0.60000002384185791015625f).xxx) * _4483;\n    }\n    float4 _4595;\n    float4 _4616;\n    float4 _4630;\n    float4 _4644;\n    float4 _4658;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _708_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4483;\n        bool _4585;\n        if (_4487)\n        {\n            _4585 = _708_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4585 = _4487;\n        }\n        bool run = _4585;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4595 = _708_fa_rpa_tile;\n            }\n            else\n            {\n                _4595 = _708_fa_rpb_tile;\n            }\n            origin = _4595.xy;\n            res = _4595.z;\n            wgt = _4595.w;\n            run = _4595.w > 0.0f;\n            if (t == 1)\n            {\n                _4616 = _708_fa_rpa_pos;\n            }\n            else\n            {\n                _4616 = _708_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4630 = _708_fa_rpa_bx;\n            }\n            else\n            {\n                _4630 = _708_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4644 = _708_fa_rpa_by;\n            }\n            else\n            {\n                _4644 = _708_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4658 = _708_fa_rpa_bz;\n            }\n            else\n            {\n                _4658 = _708_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4616;\n                float4 param_2 = _4630;\n                float4 param_3 = _4644;\n                float4 param_4 = _4658;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5427 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5427, _5427) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5427), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5455;\n            if (L.aniso >= 0.0f)\n            {\n                _5455 = L.b;\n            }\n            else\n            {\n                _5455 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5455, v), _5455), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5486 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5486.x) + (L.f90.xxx * _5486.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5556 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5556.x) + _5556.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_708_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_708_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6406 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6410 = fa_xm_origin(param_1);\n    float2 _6416 = (uv * _6406) - 0.5f.xx;\n    float2 _6419 = frac(_6416);\n    float2 _6422 = floor(_6416);\n    float2 param_2 = _6406;\n    float2 param_3 = _6410;\n    float2 param_4 = _6422;\n    float2 param_5 = _6406;\n    float2 param_6 = _6410;\n    float2 param_7 = _6422 + float2(1.0f, 0.0f);\n    float2 param_8 = _6406;\n    float2 param_9 = _6410;\n    float2 param_10 = _6422 + float2(0.0f, 1.0f);\n    float2 param_11 = _6406;\n    float2 param_12 = _6410;\n    float2 param_13 = _6422 + 1.0f.xx;\n    float3 _6464 = _6419.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6464), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6464), _6419.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6483 = max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    float _6487 = clamp(lod, 0.0f, _6483);\n    int _6491 = int(floor(_6487));\n    int param = _6491;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6501 = float(_6491);\n    float _6502 = _6487 - _6501;\n    bool _6504 = _6502 > 0.001000000047497451305389404296875f;\n    bool _6511;\n    if (_6504)\n    {\n        _6511 = _6501 < _6483;\n    }\n    else\n    {\n        _6511 = _6504;\n    }\n    if (_6511)\n    {\n        int param_2 = _6491 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6502.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6537 = fa_env_brdf(param, param_1);\n    float3 _6561 = ((1.0f.xxx - clamp((f0 * _6537.x) + (f90.xxx * _6537.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6561;\n    float _6567 = max(s.thickness, 0.0f);\n    bool _6572 = _6567 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6572)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6567);\n    }\n    bool _6597 = _708_fa_tr_a.w > 1.5f;\n    bool _6603;\n    if (_6597)\n    {\n        _6603 = _708_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6603 = _6597;\n    }\n    bool _6610;\n    if (!_6603)\n    {\n        _6610 = _708_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6610 = _6603;\n    }\n    if (_6610)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6625 = float4(fa_world_pos, 1.0f);\n    float _6630 = dot(_708_fa_ct_vpw, _6625);\n    float2 uv0 = 0.5f.xx;\n    if (_6630 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6648 = float2(dot(_708_fa_ct_vpx, _6625), dot(_708_fa_ct_vpy, _6625)) / _6630.xx;\n        float _6656;\n        if (_708_fa_ct_a.y > 0.5f)\n        {\n            _6656 = (_6648.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6656 = 0.5f - (_6648.y * 0.5f);\n        }\n        uv0 = float2((_6648.x * 0.5f) + 0.5f, _6656);\n    }\n    if (_708_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6677 = fa_xm_size(param_2);\n        float2 _6685 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6677);\n        if (fa_screen_tex.Load(int3(int2(_6685), 0)).w > 0.5f)\n        {\n            int _6705 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6728 = abs(dx) > _6705;\n                    bool _6736;\n                    if (!_6728)\n                    {\n                        _6736 = abs(dy) > _6705;\n                    }\n                    else\n                    {\n                        _6736 = _6728;\n                    }\n                    if (_6736)\n                    {\n                        continue;\n                    }\n                    float4 _6757 = fa_screen_tex.Load(int3(int2(clamp(_6685 + float2(float(dx), float(dy)), 0.0f.xx, _6677 - 1.0f.xx)), 0));\n                    if (_6757.w > 0.5f)\n                    {\n                        acc += _6757.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6561 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6572)\n    {\n        float4 _6805 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6567), 1.0f);\n        float _6810 = dot(_708_fa_ct_vpw, _6805);\n        uv = 0.5f.xx;\n        if (_6810 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6827 = float2(dot(_708_fa_ct_vpx, _6805), dot(_708_fa_ct_vpy, _6805)) / _6810.xx;\n            float _6835;\n            if (_708_fa_ct_a.y > 0.5f)\n            {\n                _6835 = (_6827.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6835 = 0.5f - (_6827.y * 0.5f);\n            }\n            uv = float2((_6827.x * 0.5f) + 0.5f, _6835);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_708_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2370_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3329 = int(_2370_fa_shadow_cfg.x + 0.5f);\n    float _3339 = dot(world - _2370_fa_shadow_eye.xyz, _2370_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3344 = _3329 > 0;\n    bool _3353;\n    if (_3344)\n    {\n        int param = _3329 - 1;\n        _3353 = _3339 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3353 = _3344;\n    }\n    if (_3353)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3359 = _3329 > 1;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3339 > _2370_fa_shadow_split.x;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3372 = _3329 > 2;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3339 > _2370_fa_shadow_split.y;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3385 = _3329 > 3;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3339 > _2370_fa_shadow_split.z;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8142 = int2(frag) & int2(3, 3);\n    int _8145 = _8142.x;\n    int _8148 = _8142.y;\n    int _8149 = _8148 & 1;\n    int _8162 = _8148 >> 1;\n    return (float((4 * ((2 * ((_8145 & 1) ^ _8149)) + _8149)) + ((2 * ((_8145 >> 1) ^ _8162)) + _8162)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8185 = _708_fa_retro.z > 0.5f;\n    if (_8185)\n    {\n        float3 param = c;\n        float3 _8190 = fa_linear_to_srgb(param);\n        c = _8190;\n    }\n    float _8195 = exp2(_708_fa_retro.x) - 1.0f;\n    float _8200;\n    if (_708_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8200 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8200 = 0.5f;\n    }\n    c = floor((c * _8195) + _8200.xxx) / _8195.xxx;\n    if (_8185)\n    {\n        float3 param_2 = c;\n        float3 _8226 = fa_srgb_to_linear(param_2);\n        c = _8226;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10755 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10755 = -_10755;\n    }\n    float2 param = fa_uv;\n    float2 _10025 = fa_retro_uv(param);\n    float3 _10035 = normalize(_708_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10768 = { fa_world_pos, _10755, fa_world_tangent, _10025, fa_vertex_color, _10035, gl_FrontFacing };\n    SurfaceInput param_2 = _10768;\n    Surface _10043 = fa_standard_surface(param_2);\n    float3 _10786 = _10043.albedo;\n    float _10787 = _10043.alpha;\n    float3 _10788 = _10043.normal;\n    float _10789 = _10043.metallic;\n    float _10790 = _10043.roughness;\n    float _10791 = _10043.occlusion;\n    float3 _10792 = _10043.emission;\n    float _10793 = _10043.clearcoat;\n    float _10794 = _10043.clearcoat_roughness;\n    float3 _10795 = _10043.sheen_color;\n    float _10796 = _10043.sheen_roughness;\n    float _10797 = _10043.anisotropy;\n    float _10798 = _10043.anisotropy_rotation;\n    float _10799 = _10043.specular;\n    float _10800 = _10043.ior;\n    float3 _10801 = _10043.specular_color;\n    float _10802 = _10043.transmission;\n    float _10803 = _10043.thickness;\n    float3 _10804 = _10043.attenuation_color;\n    float _10805 = _10043.attenuation_distance;\n    float _10806 = _10043.hair;\n    float _10807 = _10043.hair_shift;\n    float _10808 = _10043.hair_secondary_shift;\n    float3 _10809 = _10043.hair_secondary_color;\n    float _10810 = _10043.hair_wrap;\n    float2 _10811 = _10043.hair_flow;\n    SurfaceInput _10776 = { fa_world_pos, _10755, fa_world_tangent, _10025, fa_vertex_color, _10035, gl_FrontFacing };\n    SurfaceInput param_3 = _10776;\n    Surface param_4 = _10043;\n    surface(param_3, param_4);\n    _10786 = param_4.albedo;\n    _10787 = param_4.alpha;\n    _10788 = param_4.normal;\n    _10789 = param_4.metallic;\n    _10790 = param_4.roughness;\n    _10791 = param_4.occlusion;\n    _10792 = param_4.emission;\n    _10793 = param_4.clearcoat;\n    _10794 = param_4.clearcoat_roughness;\n    _10795 = param_4.sheen_color;\n    _10796 = param_4.sheen_roughness;\n    _10797 = param_4.anisotropy;\n    _10798 = param_4.anisotropy_rotation;\n    _10799 = param_4.specular;\n    _10800 = param_4.ior;\n    _10801 = param_4.specular_color;\n    _10802 = param_4.transmission;\n    _10803 = param_4.thickness;\n    _10804 = param_4.attenuation_color;\n    _10805 = param_4.attenuation_distance;\n    _10806 = param_4.hair;\n    _10807 = param_4.hair_shift;\n    _10808 = param_4.hair_secondary_shift;\n    _10809 = param_4.hair_secondary_color;\n    _10810 = param_4.hair_wrap;\n    _10811 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10755;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10786 = param_7;\n    _10788 = param_8;\n    if (_708_fa_emissive.w < 0.5f)\n    {\n        Surface _10917 = { _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811 };\n        Surface param_9 = _10917;\n        float3 param_10 = _10755;\n        fa_apply_weather(param_9, param_10);\n        _10786 = param_9.albedo;\n        _10787 = param_9.alpha;\n        _10788 = param_9.normal;\n        _10789 = param_9.metallic;\n        _10790 = param_9.roughness;\n        _10791 = param_9.occlusion;\n        _10792 = param_9.emission;\n        _10793 = param_9.clearcoat;\n        _10794 = param_9.clearcoat_roughness;\n        _10795 = param_9.sheen_color;\n        _10796 = param_9.sheen_roughness;\n        _10797 = param_9.anisotropy;\n        _10798 = param_9.anisotropy_rotation;\n        _10799 = param_9.specular;\n        _10800 = param_9.ior;\n        _10801 = param_9.specular_color;\n        _10802 = param_9.transmission;\n        _10803 = param_9.thickness;\n        _10804 = param_9.attenuation_color;\n        _10805 = param_9.attenuation_distance;\n        _10806 = param_9.hair;\n        _10807 = param_9.hair_shift;\n        _10808 = param_9.hair_secondary_shift;\n        _10809 = param_9.hair_secondary_color;\n        _10810 = param_9.hair_wrap;\n        _10811 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_708_fa_emissive.w > 0.5f)\n    {\n        result = _10786;\n    }\n    else\n    {\n        float3 _10095 = normalize(_10788);\n        float _10102 = clamp(_10789, 0.0f, 1.0f);\n        float _10106 = clamp(_10790, 0.0500000007450580596923828125f, 1.0f);\n        float _10110 = _10106 * _10106;\n        float _10114 = _10110 * _10110;\n        float _10119 = max(dot(_10095, _10035), 9.9999997473787516355514526367188e-05f);\n        float _10125 = 1.0f - _10102;\n        float _10126 = clamp(_10802, 0.0f, 1.0f) * _10125;\n        float3 _10135 = (_10786 * _10125) * (1.0f - _10126);\n        float3 _10142 = lerp(0.039999999105930328369140625f.xxx, _10786, _10102.xxx);\n        float3 f0 = _10142;\n        SurfaceInput _10784 = { fa_world_pos, _10755, fa_world_tangent, _10025, fa_vertex_color, _10035, gl_FrontFacing };\n        SurfaceInput param_11 = _10784;\n        Surface _10970 = { _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811 };\n        Surface param_12 = _10970;\n        float3 param_13 = _10095;\n        float3 param_14 = _10035;\n        float param_15 = _10102;\n        float param_16 = _10106;\n        float3 param_17 = _10142;\n        FaLayers _10158 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10095;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10135) * _10791;\n        if (_10158.on)\n        {\n            lit *= _10158.base_scale;\n        }\n        int _10180 = fa_cl_ndir + fa_cl_local;\n        float _10245;\n        for (int ln = 0; ln < _10180; ln++)\n        {\n            int param_19 = ln;\n            int _10193 = fa_cl_light(param_19);\n            int param_20 = _10193;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10193;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10755;\n            LightSample _10209 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10217 = max(dot(_10095, _10209.direction), 0.0f);\n            float _10223 = _10209.attenuation * _10209.shadow;\n            float3 _10228 = normalize(_10209.direction + _10035);\n            float _10233 = max(dot(_10095, _10228), 0.0f);\n            float _10238 = max(dot(_10035, _10228), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10158.on)\n                {\n                    _10245 = _10158.f90;\n                }\n                else\n                {\n                    _10245 = 1.0f;\n                }\n                int param_24 = _10193;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10095;\n                float3 param_27 = _10035;\n                float3 param_28 = _10135;\n                float3 param_29 = f0;\n                float param_30 = _10245;\n                float param_31 = _10106;\n                float param_32 = _10119;\n                float param_33 = _10223;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10158.on)\n                {\n                    FaLayers param_34 = _10158;\n                    float3 param_35 = area;\n                    int param_36 = _10193;\n                    float3 param_37 = _10095;\n                    float3 param_38 = _10035;\n                    float3 param_39 = _10209.direction;\n                    float param_40 = _10119;\n                    float param_41 = _10223;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10158.on)\n                {\n                    FaLayers param_42 = _10158;\n                    float3 param_43 = _10135;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10095;\n                    float3 param_46 = _10035;\n                    float3 param_47 = _10209.direction;\n                    float3 param_48 = _10228;\n                    float param_49 = _10217;\n                    float param_50 = _10119;\n                    float param_51 = _10233;\n                    float param_52 = _10238;\n                    float param_53 = _10110;\n                    float param_54 = _10114;\n                    int param_55 = _10193;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10223));\n                }\n                else\n                {\n                    float _10347 = ((_10233 * _10233) * (_10114 - 1.0f)) + 1.0f;\n                    int param_56 = _10193;\n                    lit += (((_10135 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10238, 5.0f))) * (((_10114 / ((3.1415927410125732421875f * _10347) * _10347)) * (0.5f / max(lerp((2.0f * _10217) * _10119, _10217 + _10119, _10110), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10217))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10217 * _10223));\n                }\n            }\n        }\n        FaLayers param_57 = _10158;\n        float3 param_58 = _10095;\n        float3 param_59 = _10035;\n        float3 param_60 = f0;\n        float param_61 = _10106;\n        float param_62 = _10791;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10126 > 0.0f)\n        {\n            float _10426;\n            if (_10158.on)\n            {\n                _10426 = _10158.f90;\n            }\n            else\n            {\n                _10426 = 1.0f;\n            }\n            float _10434;\n            if (_10158.on)\n            {\n                _10434 = _10158.base_scale;\n            }\n            else\n            {\n                _10434 = 1.0f;\n            }\n            Surface _10997 = { _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809, _10810, _10811 };\n            Surface param_63 = _10997;\n            float3 param_64 = _10095;\n            float3 param_65 = _10035;\n            float param_66 = _10106;\n            float3 param_67 = f0;\n            float param_68 = _10426;\n            float param_69 = _10434;\n            float param_70 = _10126;\n            float param_71 = fa_tr_blend;\n            float3 _10458 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10458;\n        }\n        result = lit;\n    }\n    float3 _10465 = result;\n    float3 _10466 = _10465 + _10792;\n    result = _10466;\n    float3 param_72 = _10466;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10475 = _708_fa_fog.w > 0.0f;\n    bool _10482;\n    if (!_10475)\n    {\n        _10482 = _708_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10482 = _10475;\n    }\n    if (_10482)\n    {\n        float3 _10491 = fa_world_pos - _708_fa_camera_pos.xyz;\n        float _10497 = dot(_10491, _708_fa_fog_c.xyz);\n        bool _10501 = _708_fa_fog_c.w > 0.5f;\n        float _10502;\n        if (_10501)\n        {\n            _10502 = _10497;\n        }\n        else\n        {\n            _10502 = length(_10491);\n        }\n        float _10514 = _10502 - _708_fa_fog_b.x;\n        if (_10514 > 0.0f)\n        {\n            float _10523 = _708_fa_fog.w * _10514;\n            float tau = _10523 * _10523;\n            if (_708_fa_fog_b.y > 0.0f)\n            {\n                float _10539;\n                if (_10501)\n                {\n                    _10539 = fa_world_pos.y - (_708_fa_fog_c.y * _10497);\n                }\n                else\n                {\n                    _10539 = _708_fa_camera_pos.y;\n                }\n                float _10560 = lerp(_10539, fa_world_pos.y, clamp(_708_fa_fog_b.x / _10502, 0.0f, 1.0f));\n                float _10564 = fa_world_pos.y - _10560;\n                float _10569 = _10560 - _708_fa_fog_b.z;\n                float _10574 = fa_world_pos.y - _708_fa_fog_b.z;\n                bool _10577 = _10569 <= 0.0f;\n                bool _10578 = !_10577;\n                bool _10584;\n                if (_10578)\n                {\n                    _10584 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10584 = _10577;\n                }\n                float _10585;\n                if (_10584)\n                {\n                    _10585 = _708_fa_fog_b.y;\n                }\n                else\n                {\n                    _10585 = _708_fa_fog_b.y * exp(-min(_708_fa_fog_b.w * _10569, 80.0f));\n                }\n                bool _10612;\n                if (_10578)\n                {\n                    _10612 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10612 = _10577;\n                }\n                float _10613;\n                if (_10612)\n                {\n                    _10613 = _708_fa_fog_b.y * _10569;\n                }\n                else\n                {\n                    _10613 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10569, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                bool _10638 = _10574 <= 0.0f;\n                bool _10645;\n                if (!_10638)\n                {\n                    _10645 = _708_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10645 = _10638;\n                }\n                float _10646;\n                if (_10645)\n                {\n                    _10646 = _708_fa_fog_b.y * _10574;\n                }\n                else\n                {\n                    _10646 = (_708_fa_fog_b.y * (1.0f - exp(-min(_708_fa_fog_b.w * _10574, 80.0f)))) / _708_fa_fog_b.w;\n                }\n                float _10673;\n                if (abs(_10564) < 0.001000000047497451305389404296875f)\n                {\n                    _10673 = _10585;\n                }\n                else\n                {\n                    _10673 = (_10646 - _10613) / _10564;\n                }\n                tau += (_10514 * max(_10673, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_708_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10502 - _708_fa_retro_b.x) / max(_708_fa_retro_b.y - _708_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _708_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10726 = 1.0f - fa_tr_blend;\n        result /= _10726.xxx;\n        _10787 *= _10726;\n    }\n    if (_708_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10743 = fa_retro_depth(param_74);\n        result = _10743;\n    }\n    fa_frag_color = float4(result, _10787);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8063",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8063",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8063",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8063",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _600 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _600;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _607 = _362.world_pos;\n    float4 _373 = float4(_607, 1.0f);\n    fa_world_pos = _607;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = mul(_373, _75_fa_view_proj);\n    float4 _394 = fa_retro_snap(param_6);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_607 + mul(_454, fa_prev_model()).xyz) - mul(_454, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _135_glow : packoffset(c0);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _215_fa_camera_pos : packoffset(c0);\n    float4 _215_fa_ambient : packoffset(c1);\n    float4 _215_fa_base_color : packoffset(c2);\n    float4 _215_fa_emissive : packoffset(c3);\n    float4 _215_fa_model_emissive : packoffset(c4);\n    float4 _215_fa_pbr : packoffset(c5);\n    float4 _215_fa_maps : packoffset(c6);\n    float4 _215_fa_fog : packoffset(c7);\n    float4 _215_fa_fog_b : packoffset(c8);\n    float4 _215_fa_fog_c : packoffset(c9);\n    float4 _215_fa_counts : packoffset(c10);\n    float4 _215_fa_env_sky : packoffset(c11);\n    float4 _215_fa_env_horizon : packoffset(c12);\n    float4 _215_fa_time : packoffset(c13);\n    float4 _215_fa_cl_vpx : packoffset(c14);\n    float4 _215_fa_cl_vpy : packoffset(c15);\n    float4 _215_fa_cl_vpw : packoffset(c16);\n    float4 _215_fa_cl_fwd : packoffset(c17);\n    float4 _215_fa_cl_grid : packoffset(c18);\n    float4 _215_fa_cl_info : packoffset(c19);\n    float4 _215_fa_layers_a : packoffset(c20);\n    float4 _215_fa_layers_b : packoffset(c21);\n    float4 _215_fa_layers_c : packoffset(c22);\n    float4 _215_fa_layers_d : packoffset(c23);\n    float4 _215_fa_ct_a : packoffset(c24);\n    float4 _215_fa_ct_b : packoffset(c25);\n    float4 _215_fa_ct_vpx : packoffset(c26);\n    float4 _215_fa_ct_vpy : packoffset(c27);\n    float4 _215_fa_ct_vpw : packoffset(c28);\n    float4 _215_fa_ct_fwd : packoffset(c29);\n    float4 _215_fa_tr_a : packoffset(c30);\n    float4 _215_fa_tr_b : packoffset(c31);\n    float4 _215_fa_probe_sh[9] : packoffset(c32);\n    float4 _215_fa_atlas : packoffset(c41);\n    float4 _215_fa_rpa_tile : packoffset(c42);\n    float4 _215_fa_rpa_pos : packoffset(c43);\n    float4 _215_fa_rpa_bx : packoffset(c44);\n    float4 _215_fa_rpa_by : packoffset(c45);\n    float4 _215_fa_rpa_bz : packoffset(c46);\n    float4 _215_fa_rpb_tile : packoffset(c47);\n    float4 _215_fa_rpb_pos : packoffset(c48);\n    float4 _215_fa_rpb_bx : packoffset(c49);\n    float4 _215_fa_rpb_by : packoffset(c50);\n    float4 _215_fa_rpb_bz : packoffset(c51);\n    float4 _215_fa_gi : packoffset(c52);\n    float4 _215_fa_gi_px : packoffset(c53);\n    float4 _215_fa_retro : packoffset(c54);\n    float4 _215_fa_retro_b : packoffset(c55);\n    float4 _215_fa_layers_e : packoffset(c56);\n    float4 _215_fa_layers_f : packoffset(c57);\n    float4 _215_fa_weather : packoffset(c58);\n    float4 _215_fa_weather2 : packoffset(c59);\n    float4 _215_fa_weather3 : packoffset(c60);\n    float4 _215_fa_weather4 : packoffset(c61);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _220;\n    if (_215_fa_retro_b.z > 0.5f)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param = _215_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _963 = base_t;\n    _963.x = _273.x;\n    _963.y = _273.y;\n    _963.z = _273.z;\n    base_t = _963;\n    float4 _288 = (_963 * _215_fa_base_color) * i.vertex_color;\n    float3 _906 = i.world_normal;\n    float2 _929 = 0.0f.xx;\n    if (_215_fa_maps.z > 0.5f)\n    {\n        float param_4 = _215_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _326 = fa_tex_fix(param_6, param_7);\n        float3 m = (_326 * 2.0f) - 1.0f.xxx;\n        bool _334 = _215_fa_layers_f.w > 0.5f;\n        bool _341;\n        if (_334)\n        {\n            _341 = _215_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _929 = m.xy;\n        }\n        else\n        {\n            float3 _350 = m;\n            float2 _352 = _350.xy * _215_fa_maps.x;\n            float3 _971 = _350;\n            _971.x = _352.x;\n            _971.y = _352.y;\n            m = _971;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _971;\n            _906 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_10 = _215_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _383 = fa_tex_fix(param_12, param_13);\n    float4 _974 = mrt;\n    _974.x = _383.x;\n    _974.y = _383.y;\n    _974.z = _383.z;\n    mrt = _974;\n    float4 _415 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_14 = _215_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = _215_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _459 = fa_tex_fix(param_20, param_21);\n    float _911 = _215_fa_layers_a.x;\n    float _912 = _215_fa_layers_a.y;\n    float _915 = _215_fa_layers_a.z;\n    float _914 = _215_fa_layers_b.w;\n    float _917 = _215_fa_layers_c.x;\n    if (_215_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_215_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _911 *= _427.y;\n            _912 *= _427.z;\n            _914 *= _415.w;\n        }\n        if (_215_fa_layers_c.z > 1.5f)\n        {\n            _915 *= mrt.x;\n            _917 *= mrt.w;\n        }\n    }\n    Surface _956 = { _288.xyz, _288.w, _906, clamp(_215_fa_pbr.x * _383.z, 0.0f, 1.0f), clamp(_215_fa_pbr.y * _383.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_215_fa_maps.y * (_427.x - 1.0f)), _215_fa_emissive.xyz + (_215_fa_model_emissive.xyz * _459), _911, _912, _215_fa_layers_b.xyz, _914, _915, _215_fa_layers_a.w, _917, _215_fa_layers_c.y, _215_fa_layers_d.xyz, _215_fa_tr_a.x, _215_fa_tr_a.y, _215_fa_tr_b.xyz, _215_fa_tr_a.z, _215_fa_layers_e.x, _215_fa_layers_e.y, _215_fa_layers_e.z, _215_fa_layers_f.xyz, _215_fa_layers_e.w, _929 };\n    return _956;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_135_glow.xyz * _135_glow.w);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _777 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _777 = -_777;\n    }\n    float2 param = fa_uv;\n    float2 _629 = fa_retro_uv(param);\n    float3 _639 = normalize(_215_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _790 = { fa_world_pos, _777, fa_world_tangent, _629, fa_vertex_color, _639, gl_FrontFacing };\n    SurfaceInput param_1 = _790;\n    SurfaceInput _798 = { fa_world_pos, _777, fa_world_tangent, _629, fa_vertex_color, _639, gl_FrontFacing };\n    SurfaceInput param_2 = _798;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _654 = normalize(param_3.normal);\n    float3 _669 = normalize(float3(dot(fa_pre_r0, _654), dot(fa_pre_r1, _654), dot(fa_pre_r2, _654)));\n    float _681 = _669.z;\n    float2 e = _669.xy / ((abs(_669.x) + abs(_669.y)) + abs(_681)).xx;\n    if (_681 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _724 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _731;\n    if (_724)\n    {\n        _731 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _731 = _724;\n    }\n    if (_731)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
