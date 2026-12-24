{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "2296aa5d66b287d845de1a76cda01973759855897a2d3fd9f243df1a0b72dc1f",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n    float4 _57_fa_wind_a : packoffset(c14);\n    float4 _57_fa_wind_b : packoffset(c15);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _415 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _415;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 _305 = mul(float4(_422, 1.0f), _57_fa_view_proj);\n    float4 clip = _305;\n    float4 param_6 = _305;\n    float4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5031[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _689_fa_camera_pos : packoffset(c0);\n    float4 _689_fa_ambient : packoffset(c1);\n    float4 _689_fa_base_color : packoffset(c2);\n    float4 _689_fa_emissive : packoffset(c3);\n    float4 _689_fa_model_emissive : packoffset(c4);\n    float4 _689_fa_pbr : packoffset(c5);\n    float4 _689_fa_maps : packoffset(c6);\n    float4 _689_fa_fog : packoffset(c7);\n    float4 _689_fa_fog_b : packoffset(c8);\n    float4 _689_fa_fog_c : packoffset(c9);\n    float4 _689_fa_counts : packoffset(c10);\n    float4 _689_fa_env_sky : packoffset(c11);\n    float4 _689_fa_env_horizon : packoffset(c12);\n    float4 _689_fa_time : packoffset(c13);\n    float4 _689_fa_cl_vpx : packoffset(c14);\n    float4 _689_fa_cl_vpy : packoffset(c15);\n    float4 _689_fa_cl_vpw : packoffset(c16);\n    float4 _689_fa_cl_fwd : packoffset(c17);\n    float4 _689_fa_cl_grid : packoffset(c18);\n    float4 _689_fa_cl_info : packoffset(c19);\n    float4 _689_fa_layers_a : packoffset(c20);\n    float4 _689_fa_layers_b : packoffset(c21);\n    float4 _689_fa_layers_c : packoffset(c22);\n    float4 _689_fa_layers_d : packoffset(c23);\n    float4 _689_fa_ct_a : packoffset(c24);\n    float4 _689_fa_ct_b : packoffset(c25);\n    float4 _689_fa_ct_vpx : packoffset(c26);\n    float4 _689_fa_ct_vpy : packoffset(c27);\n    float4 _689_fa_ct_vpw : packoffset(c28);\n    float4 _689_fa_ct_fwd : packoffset(c29);\n    float4 _689_fa_tr_a : packoffset(c30);\n    float4 _689_fa_tr_b : packoffset(c31);\n    float4 _689_fa_probe_sh[9] : packoffset(c32);\n    float4 _689_fa_atlas : packoffset(c41);\n    float4 _689_fa_rpa_tile : packoffset(c42);\n    float4 _689_fa_rpa_pos : packoffset(c43);\n    float4 _689_fa_rpa_bx : packoffset(c44);\n    float4 _689_fa_rpa_by : packoffset(c45);\n    float4 _689_fa_rpa_bz : packoffset(c46);\n    float4 _689_fa_rpb_tile : packoffset(c47);\n    float4 _689_fa_rpb_pos : packoffset(c48);\n    float4 _689_fa_rpb_bx : packoffset(c49);\n    float4 _689_fa_rpb_by : packoffset(c50);\n    float4 _689_fa_rpb_bz : packoffset(c51);\n    float4 _689_fa_gi : packoffset(c52);\n    float4 _689_fa_gi_px : packoffset(c53);\n    float4 _689_fa_retro : packoffset(c54);\n    float4 _689_fa_retro_b : packoffset(c55);\n    float4 _689_fa_layers_e : packoffset(c56);\n    float4 _689_fa_layers_f : packoffset(c57);\n    float4 _689_fa_leaf_a : packoffset(c58);\n    float4 _689_fa_leaf_b : packoffset(c59);\n    float4 _689_fa_weather : packoffset(c60);\n    float4 _689_fa_weather2 : packoffset(c61);\n    float4 _689_fa_weather3 : packoffset(c62);\n    float4 _689_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2421_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2421_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2421_fa_shadow_info[4] : packoffset(c20);\n    float4 _2421_fa_shadow_split : packoffset(c24);\n    float4 _2421_fa_shadow_cfg : packoffset(c25);\n    float4 _2421_fa_shadow_bias : packoffset(c26);\n    float4 _2421_fa_shadow_eye : packoffset(c27);\n    float4 _2421_fa_shadow_fwd : packoffset(c28);\n    float4 _2421_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8152_alphaCutoff : packoffset(c0);\n    float _8152_fa_pad0 : packoffset(c0.y);\n    float _8152_fa_pad1 : packoffset(c0.z);\n    float _8152_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8214;\n    if (_689_fa_retro_b.z > 0.5f)\n    {\n        _8214 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8214 = uv;\n    }\n    return _8214;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1703 = _689_fa_cl_info.x < 0.0f;\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = _689_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    bool _1718;\n    if (!_1710)\n    {\n        _1718 = _689_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1718 = _1710;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = _689_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    bool _1732;\n    if (!_1725)\n    {\n        _1732 = _689_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1732 = _1725;\n    }\n    if (_1732)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1742 = float4(world_pos, 1.0f);\n    float _1748 = dot(_689_fa_cl_vpw, _1742);\n    if (!(_1748 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1770 = float2(dot(_689_fa_cl_vpx, _1742), dot(_689_fa_cl_vpy, _1742)) / _1748.xx;\n    int _1774 = int(_689_fa_cl_grid.x);\n    int _1778 = int(_689_fa_cl_grid.y);\n    int param = (int(_689_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_689_fa_cl_fwd.xyz, world_pos) + _689_fa_cl_fwd.w, _689_fa_cl_grid.w) / _689_fa_cl_grid.w) * _689_fa_cl_grid.z)), 0, int(_689_fa_cl_info.y) - 1) * _1778) + clamp(int(floor(((_1770.y * 0.5f) + 0.5f) * _689_fa_cl_grid.y)), 0, _1778 - 1)) * _1774)) + clamp(int(floor(((_1770.x * 0.5f) + 0.5f) * _689_fa_cl_grid.x)), 0, _1774 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1854 = fa_cluster_texel(param);\n    return int2(int(_1854.x), int(_1854.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6960 = dot(_689_fa_ct_fwd.xyz, world_pos) + _689_fa_ct_fwd.w;\n    float _6963 = fwidth(_6960);\n    bool _6966 = _689_fa_ct_b.y > 0.5f;\n    bool _6973;\n    if (!_6966)\n    {\n        _6973 = _689_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6973 = _6966;\n    }\n    if (_6973)\n    {\n        fa_rt_slope = min(1.5f * _6963, 0.100000001490116119384765625f * _6960);\n    }\n    fa_cl_ndir = int(_689_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6989 = fa_cluster_lookup(param);\n    fa_cl_slot = _6989.x;\n    fa_cl_local = _6989.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8198 = fa_linear_to_srgb(param);\n        c = _8198;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8206 = fa_srgb_to_linear(param_1);\n            c = _8206;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _605;\n    if (i.front_facing)\n    {\n        _605 = i.world_normal;\n    }\n    else\n    {\n        _605 = -i.world_normal;\n    }\n    float3 _629 = normalize(i.world_tangent.xyz - (_605 * dot(_605, i.world_tangent.xyz)));\n    float3 _656 = normalize(((_629 * m.x) + ((cross(_605, _629) * i.world_tangent.w) * m.y)) + (_605 * m.z));\n    float3 _659;\n    if (i.front_facing)\n    {\n        _659 = _656;\n    }\n    else\n    {\n        _659 = -_656;\n    }\n    return _659;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param = _689_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8346 = fa_tex_fix(param_2, param_3);\n    float4 _11693 = base_t;\n    _11693.x = _8346.x;\n    _11693.y = _8346.y;\n    _11693.z = _8346.z;\n    base_t = _11693;\n    float4 _8360 = (_11693 * _689_fa_base_color) * i.vertex_color;\n    float3 _11420 = i.world_normal;\n    float2 _11443 = 0.0f.xx;\n    if (_689_fa_maps.z > 0.5f)\n    {\n        float param_4 = _689_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8395 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8395 * 2.0f) - 1.0f.xxx;\n        bool _8402 = _689_fa_layers_f.w > 0.5f;\n        bool _8409;\n        if (_8402)\n        {\n            _8409 = _689_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8409 = _8402;\n        }\n        if (_8409)\n        {\n            _11443 = m.xy;\n        }\n        else\n        {\n            float3 _8418 = m;\n            float2 _8420 = _8418.xy * _689_fa_maps.x;\n            float3 _11701 = _8418;\n            _11701.x = _8420.x;\n            _11701.y = _8420.y;\n            m = _11701;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11701;\n            _11420 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param_10 = _689_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8450 = fa_tex_fix(param_12, param_13);\n    float4 _11704 = mrt;\n    _11704.x = _8450.x;\n    _11704.y = _8450.y;\n    _11704.z = _8450.z;\n    mrt = _11704;\n    float4 _8480 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param_14 = _689_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8480.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8491 = fa_tex_fix(param_16, param_17);\n    float param_18 = _689_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8523 = fa_tex_fix(param_20, param_21);\n    float _11425 = _689_fa_layers_a.x;\n    float _11426 = _689_fa_layers_a.y;\n    float _11429 = _689_fa_layers_a.z;\n    float _11428 = _689_fa_layers_b.w;\n    float _11431 = _689_fa_layers_c.x;\n    if (_689_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_689_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11425 *= _8491.y;\n            _11426 *= _8491.z;\n            _11428 *= _8480.w;\n        }\n        if (_689_fa_layers_c.z > 1.5f)\n        {\n            _11429 *= mrt.x;\n            _11431 *= mrt.w;\n        }\n    }\n    Surface _11470 = { _8360.xyz, _8360.w, _11420, clamp(_689_fa_pbr.x * _8450.z, 0.0f, 1.0f), clamp(_689_fa_pbr.y * _8450.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_689_fa_maps.y * (_8491.x - 1.0f)), _689_fa_emissive.xyz + (_689_fa_model_emissive.xyz * _8523), _11425, _11426, _689_fa_layers_b.xyz, _11428, _11429, _689_fa_layers_a.w, _11431, _689_fa_layers_c.y, _689_fa_layers_d.xyz, _689_fa_tr_a.x, _689_fa_tr_a.y, _689_fa_tr_b.xyz, _689_fa_tr_a.z, _689_fa_layers_e.x, _689_fa_layers_e.y, _689_fa_layers_e.z, _689_fa_layers_f.xyz, _689_fa_layers_e.w, _11443 };\n    return _11470;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1934 = rect.zw - rect.xy;\n    float2 _1938 = _1934 * atlas;\n    float2 _1942 = ddx * _1938;\n    float2 _1946 = ddy * _1938;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1934), clamp(0.5f * log2(max(max(dot(_1942, _1942), dot(_1946, _1946)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1979 = _689_fa_counts.y < 0.5f;\n    bool _1986;\n    if (!_1979)\n    {\n        _1986 = _689_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1986 = _1979;\n    }\n    if (_1986)\n    {\n        return;\n    }\n    float3 _1992 = ddx(world_pos);\n    float3 _1995 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1999 = fa_cluster_texel(param);\n    int _2003 = int(_1999.w);\n    if (_2003 < 1)\n    {\n        return;\n    }\n    int _2013 = int(_689_fa_counts.y + 0.5f);\n    int param_1 = _2013;\n    float4 _2017 = fa_light_texel(param_1);\n    float2 _2020 = _2017.yz;\n    int _2024 = int(_2017.w);\n    int param_2 = _2013 + 1;\n    float4 _2029 = fa_light_texel(param_2);\n    float _2030 = _2029.x;\n    int _2036 = int(_689_fa_counts.w + 0.5f) - 1;\n    int _2040 = int(_1999.z);\n    float3 _2305;\n    for (int k = 0; k < _2003; k++)\n    {\n        int _2053 = _2040 + k;\n        int param_3 = _2024 + (_2053 >> 2);\n        int _2070 = (_2013 + 2) + (int(fa_light_texel(param_3)[_2053 & 3]) * 7);\n        int param_4 = _2070 + 6;\n        float4 _2075 = fa_light_texel(param_4);\n        if (((int(_2075.w + 0.5f) >> _2036) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2070;\n        float4 _2090 = fa_light_texel(param_5);\n        int param_6 = _2070 + 1;\n        float4 _2095 = fa_light_texel(param_6);\n        int param_7 = _2070 + 2;\n        float4 _2100 = fa_light_texel(param_7);\n        float3 _2103 = _2090.xyz;\n        float _2108 = dot(_2103, world_pos) + _2090.w;\n        float3 _2110 = _2095.xyz;\n        float _2115 = dot(_2110, world_pos) + _2095.w;\n        float3 _2117 = _2100.xyz;\n        float _2122 = dot(_2117, world_pos) + _2100.w;\n        bool _2127 = abs(_2108) > 0.5f;\n        bool _2135;\n        if (!_2127)\n        {\n            _2135 = abs(_2115) > 0.5f;\n        }\n        else\n        {\n            _2135 = _2127;\n        }\n        bool _2143;\n        if (!_2135)\n        {\n            _2143 = abs(_2122) > 0.5f;\n        }\n        else\n        {\n            _2143 = _2135;\n        }\n        if (_2143)\n        {\n            continue;\n        }\n        float _2158 = clamp(dot(geo_normal, normalize(_2117)) * _2075.z, 0.0f, 1.0f);\n        if (_2158 <= 0.0f)\n        {\n            continue;\n        }\n        float _2178 = (clamp((0.5f - abs(_2122)) * 10.0f, 0.0f, 1.0f) * _2158) * _2075.x;\n        float2 _2186 = float2(_2108 + 0.5f, 0.5f - _2115);\n        float2 _2196 = float2(dot(_2103, _1992), dot(_2110, _1992));\n        float2 _2206 = float2(dot(_2103, _1995), dot(_2110, _1995));\n        int param_8 = _2070 + 5;\n        float4 _2211 = fa_light_texel(param_8);\n        int param_9 = _2070 + 3;\n        float4 _2216 = fa_light_texel(param_9);\n        int param_10 = _2070 + 4;\n        float4 _2221 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2211.xyz;\n        bool _2231 = _2216.z > _2216.x;\n        if (_2231)\n        {\n            float4 param_11 = _2216;\n            float2 param_12 = _2186;\n            float2 param_13 = _2020;\n            float2 param_14 = _2196;\n            float2 param_15 = _2206;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2030 > 0.5f) && (_2030 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2257 = fa_dc_to_linear(param_16);\n                float4 _11520 = tx;\n                _11520.x = _2257.x;\n                _11520.y = _2257.y;\n                _11520.z = _2257.z;\n                tx = _11520;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2178 * tex_a) * _2211.w, 0.0f, 1.0f).xxx);\n        if (_2221.z > _2221.x)\n        {\n            float4 param_17 = _2221;\n            float2 param_18 = _2186;\n            float2 param_19 = _2020;\n            float2 param_20 = _2196;\n            float2 param_21 = _2206;\n            float4 _2301 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2030 > 1.5f)\n            {\n                float3 param_22 = _2301.xyz;\n                float3 _2311 = fa_dc_to_srgb(param_22);\n                _2305 = _2311;\n            }\n            else\n            {\n                _2305 = _2301.xyz;\n            }\n            float3 _2320 = (_2305 * 2.0f) - 1.0f.xxx;\n            float2 _2325 = _2320.xy * _2075.y;\n            float3 _2347 = (normalize(_2103) * _2325.x) + (normalize(_2110) * _2325.y);\n            float3 _2350 = normalize(normal);\n            normal = normalize(lerp(_2350, normalize((_2350 * max(_2320.z, 0.0500000007450580596923828125f)) + (_2347 - (_2350 * dot(_2350, _2347)))), clamp(_2178 * (_2231 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8852 = ix < org.x;\n    bool _8861;\n    if (!_8852)\n    {\n        _8861 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8861 = _8852;\n    }\n    bool _8869;\n    if (!_8861)\n    {\n        _8869 = iz < org.y;\n    }\n    else\n    {\n        _8869 = _8861;\n    }\n    bool _8878;\n    if (!_8869)\n    {\n        _8878 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8878 = _8869;\n    }\n    if (_8878)\n    {\n        return 0.0f;\n    }\n    int _8888 = ((ix & 31) * 32) + (iz & 31);\n    int _8893 = base + (_8888 >> 2);\n    float4 _8904 = fa_light_tex.Load(int3(int2(_8893 & 1023, _8893 >> 10), 0));\n    int _8907 = _8888 & 3;\n    float _8911;\n    if (_8907 == 0)\n    {\n        _8911 = _8904.x;\n    }\n    else\n    {\n        float _8919;\n        if (_8907 == 1)\n        {\n            _8919 = _8904.y;\n        }\n        else\n        {\n            float _8927;\n            if (_8907 == 2)\n            {\n                _8927 = _8904.z;\n            }\n            else\n            {\n                _8927 = _8904.w;\n            }\n            _8919 = _8927;\n        }\n        _8911 = _8919;\n    }\n    return float(y < (_8911 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_689_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8957 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8962 = _8957.xz - 0.5f.xx;\n    float2 _8965 = floor(_8962);\n    float2 _8969 = _8962 - _8965;\n    int _8973 = int(_8965.x);\n    int _8977 = int(_8965.y);\n    int _8981 = int(_689_fa_weather3.x);\n    int2 _8989 = int2(int(_689_fa_weather3.y), int(_689_fa_weather3.z));\n    int param = _8973;\n    int param_1 = _8977;\n    float _8997 = _8957.y;\n    float param_2 = _8997;\n    int param_3 = _8981;\n    int2 param_4 = _8989;\n    int _9005 = _8973 + 1;\n    int param_5 = _9005;\n    int param_6 = _8977;\n    float param_7 = _8997;\n    int param_8 = _8981;\n    int2 param_9 = _8989;\n    int _9019 = _8977 + 1;\n    int param_10 = _8973;\n    int param_11 = _9019;\n    float param_12 = _8997;\n    int param_13 = _8981;\n    int2 param_14 = _8989;\n    int param_15 = _9005;\n    int param_16 = _9019;\n    float param_17 = _8997;\n    int param_18 = _8981;\n    int2 param_19 = _8989;\n    float _9049 = _8969.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9049), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9049), _8969.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _689_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8639 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8649 = _8639 + dot(_8639, _8639.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8649.x + _8649.y) * _8649.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8663 = floor(p);\n    float2 _8666 = frac(p);\n    float2 _8674 = (_8666 * _8666) * (3.0f.xx - (_8666 * 2.0f));\n    float2 _8679 = mod(_8663, period.xx);\n    float2 _8686 = mod(_8663 + 1.0f.xx, period.xx);\n    float2 param = _8679;\n    float2 param_1 = float2(_8686.x, _8679.y);\n    float _8698 = _8674.x;\n    float2 param_2 = float2(_8679.x, _8686.y);\n    float2 param_3 = _8686;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8698), lerp(fa_hash21(param_2), fa_hash21(param_3), _8698), _8674.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8741 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8741 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8749 = xz * 3.0f;\n    float2 _8755 = mod(floor(_8749), 3840.0f.xx);\n    float2 param = _8755 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8773 = frac(_8749) - 0.5f.xx;\n    float2 param_1 = _8755 + 3.0f.xx;\n    float2 param_2 = _8755 + 29.0f.xx;\n    float2 _8791 = _8773 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8755 + 17.0f.xx;\n    float _8803 = frac((_689_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8806 = length(_8791);\n    float _8811 = _8806 - (_8803 * 0.3499999940395355224609375f);\n    return (_8791 / max(_8806, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8811 * 70.0f) * (((1.0f - _8803) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8811)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8773.x), abs(_8773.y))))) * _8741);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9065 = clamp(_689_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9065;\n    float _9069 = clamp(_689_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9069;\n    float _9073 = clamp(_689_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9073;\n    if (((_9065 <= 0.0f) && (_9069 <= 0.0f)) && (_9073 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9091 = 1.0f - fa_shelter(param);\n    float _9093 = wet;\n    float _9094 = _9093 * _9091;\n    wet = _9094;\n    float _9096 = snow;\n    float _9097 = _9096 * _9091;\n    snow = _9097;\n    float _9099 = pud;\n    float _9100 = _9099 * _9091;\n    pud = _9100;\n    if (((_9094 <= 0.0f) && (_9097 <= 0.0f)) && (_9100 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9115 = s.normal;\n    float _9119 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9115).y);\n    float _9122 = s.metallic;\n    float _9124 = 1.0f - clamp(_9122, 0.0f, 1.0f);\n    float _9128 = 1.0f - _9119;\n    float _9129 = wet * _9128;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9129) * _9124));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9129);\n    float _9152 = (0.300000011920928955078125f * _9129) * _9124;\n    if (_9152 > s.clearcoat)\n    {\n        s.clearcoat = _9152;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9165;\n    if (pud > 0.0f)\n    {\n        _9165 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9165 = 0.0f;\n    }\n    if (_9165 > 0.0f)\n    {\n        float2 _9183 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9183 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9183 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9216 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9165) * _9128;\n        if (_9216 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9216.xxx);\n            float _9231 = clamp(_689_fa_weather2.x, 0.0f, 1.0f);\n            if (_9231 > 0.0f)\n            {\n                float2 param_5 = _9183;\n                float param_6 = _9231;\n                float param_7 = fa_footprint;\n                float2 _9243 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9243.x, 0.0f, _9243.y) * _9216);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9216));\n            s.metallic *= (1.0f - _9216);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9216);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9216);\n            s.clearcoat = max(s.clearcoat, _9216);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_689_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9119 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9128;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9119);\n    s.clearcoat *= _9128;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8152_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_689_fa_gi.w != 0.0f)\n    {\n        float _699 = fa_dither_noise();\n        bool _702;\n        if (_689_fa_gi.w > 0.0f)\n        {\n            _702 = _699 >= _689_fa_gi.w;\n        }\n        else\n        {\n            _702 = _699 < (-_689_fa_gi.w);\n        }\n        if (_702)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4956 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4964 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4967 = int(_4956);\n    int _4970 = int(_4964);\n    float _4980 = _4964 - float(_4970);\n    int _5035 = (_4967 * 9) + _4970;\n    int _5055 = ((_4967 + 1) * 9) + _4970;\n    return lerp(lerp(_5031[_5035], _5031[_5035 + 1], _4980), lerp(_5031[_5055], _5031[_5055 + 1], _4980), _4956 - float(_4967));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11329 = false;\n    float _11330 = 1.0f;\n    float _11331 = 1.0f;\n    float _11332 = 1.0f;\n    float _11333 = 0.0f;\n    float _11334 = 0.0f;\n    float _11335 = 0.0f;\n    float _11336 = 0.0f;\n    float _11338 = 1.0f;\n    bool _11339 = false;\n    float3 _11340 = 0.0f.xxx;\n    float _11341 = 1.0f;\n    float _11342 = 1.0f;\n    float _11343 = 1.0f;\n    float _11344 = 0.0f;\n    float _11345 = 0.0f;\n    float3 _11346 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11347 = float3(0.0f, 0.0f, 1.0f);\n    float _11348 = 1.0f;\n    float _11349 = 1.0f;\n    bool _11350 = false;\n    float _11351 = 0.0f;\n    float3 _11352 = float3(1.0f, 0.0f, 0.0f);\n    float _11353 = 0.0f;\n    float _11354 = 0.0f;\n    float3 _11355 = 1.0f.xxx;\n    float _11356 = 0.0f;\n    float _5115 = clamp(s.specular, 0.0f, 1.0f);\n    float _5119 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5124 = (_5115 != 1.0f) || (_5119 != 1.5f);\n    bool _5133;\n    if (!_5124)\n    {\n        _5133 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5133 = _5124;\n    }\n    if (_5133)\n    {\n        float _5141 = (_5119 - 1.0f) / (_5119 + 1.0f);\n        f0 = lerp(min((_5141 * _5141).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5115, s.albedo, metallic.xxx);\n        _11330 = lerp(_5115, 1.0f, metallic);\n        _11329 = true;\n    }\n    float _5168 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5168 > 0.0f)\n    {\n        float _5176 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11333 = _5168;\n        _11334 = _5176;\n        float _5183 = _5176 * _5176;\n        _11335 = _5183;\n        _11336 = _5183 * _5183;\n        float _5195 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11338 = _5195;\n        _11331 = 1.0f - (_5168 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5195, 0.0f, 1.0f), 5.0f))));\n        _11329 = true;\n    }\n    float3 _5214 = max(s.sheen_color, 0.0f.xxx);\n    float _5223 = max(_5214.x, max(_5214.y, _5214.z));\n    if (_5223 > 0.0f)\n    {\n        float _5231 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11339 = true;\n        _11340 = _5214;\n        _11341 = _5231;\n        _11342 = _5231 * _5231;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5231;\n        float _5248 = fa_sheen_albedo(param, param_1);\n        _11344 = _5248;\n        _11343 = 1.0f - min(_5223 * _5248, 1.0f);\n        _11329 = true;\n    }\n    _11332 = _11331 * _11343;\n    float _5267 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5267 != 0.0f)\n    {\n        float3 _5282 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5282;\n        if (dot(_5282, _5282) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5294 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5294.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5294.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5294.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5298 = t;\n        float3 _5299 = normalize(_5298);\n        t = _5299;\n        float3 _5324 = normalize((_5299 * cos(s.anisotropy_rotation)) + ((cross(n, _5299) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11346 = _5324;\n        _11347 = cross(n, _5324);\n        float _5334 = roughness * roughness;\n        float _5340 = lerp(_5334, 1.0f, _5267 * _5267);\n        bool _5342 = _5267 > 0.0f;\n        _11348 = _5342 ? _5340 : _5334;\n        _11349 = _5342 ? _5334 : _5340;\n        _11345 = _5267;\n        _11329 = true;\n    }\n    float _5359 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5359 > 0.0f)\n    {\n        float3 _5374 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5374;\n        if (dot(_5374, _5374) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5385 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5385.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5385.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5385.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5389 = t_1;\n        float3 _5390 = normalize(_5389);\n        t_1 = _5390;\n        float3 _5399 = cross(n, _5390) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11352 = normalize((t_1 * s.hair_flow.x) + (_5399 * s.hair_flow.y));\n        }\n        else\n        {\n            _11352 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5399 * sin(s.anisotropy_rotation)));\n        }\n        _11350 = true;\n        _11351 = _5359;\n        _11353 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11354 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11355 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11356 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5359;\n        _11329 = true;\n    }\n    FaLayers _11385 = { _11329, _11330, _11331, _11332, _11333, _11334, _11335, _11336, i.world_normal, _11338, _11339, _11340, _11341, _11342, _11343, _11344, _11345, _11346, _11347, _11348, _11349, _11350, _11351, _11352, _11353, _11354, _11355, _11356 };\n    return _11385;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4170_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4170_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_689_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4111 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4111;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_689_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4767 = (1.0f - _689_fa_rpa_tile.w) - _689_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4772 = _689_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4767 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4772)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _689_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4767;\n            }\n        }\n        else\n        {\n            amb = _689_fa_ambient.xyz * _4767;\n        }\n    }\n    bool _4823 = _689_fa_rpa_tile.w > 0.0f;\n    if (_4823)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _689_fa_rpa_tile.xy;\n            float param_4 = _689_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _689_fa_rpa_tile.w);\n        }\n    }\n    bool _4854 = _689_fa_rpb_tile.w > 0.0f;\n    if (_4854)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _689_fa_rpb_tile.xy;\n            float param_7 = _689_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _689_fa_rpb_tile.w);\n        }\n    }\n    if ((_4772 || _4823) || _4854)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4131 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4134 = _4131.x;\n    float _4136 = _4131.z;\n    float2 e = float2(_4134, _4136);\n    if (_4131.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4136)) * ((_4134 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4134)) * ((_4136 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9332 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9337 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9342 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9347 = fa_light_texel(param_3);\n    bool _9350 = _9347.z < 0.5f;\n    bool _9358;\n    if (!_9350)\n    {\n        _9358 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9358 = _9350;\n    }\n    if (_9358)\n    {\n        return 0.0f.xxx;\n    }\n    float _9365 = max(_9332.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9368 = _9337.xyz;\n    float3 _9372 = _9332.xyz;\n    float3 _9376 = (fa_world_pos - _9372) / _9365.xxx;\n    float3 _9385 = min(_9376 + 0.5f.xxx, (_9368 - 0.5f.xxx) - _9376);\n    float _9394 = min(_9385.x, min(_9385.y, _9385.z));\n    if (!(_9394 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9409 = _9368 - 1.0f.xxx;\n    float3 _9410 = clamp(_9376, 0.0f.xxx, _9409);\n    float3 _9418 = min(floor(_9410), max(_9368 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9422 = _9410 - _9418;\n    float3 _9433 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9365));\n    int _9438 = int(_9342.y + 0.5f);\n    float _9443 = 0.3257350027561187744140625f * n.y;\n    float _9447 = 0.3257350027561187744140625f * n.z;\n    float _9451 = 0.3257350027561187744140625f * n.x;\n    float _9458 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9465 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9474 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9481 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9494 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9501 = 8 + int(_9347.w);\n    float _9528;\n    float _9541;\n    float _9555;\n    for (int k = 0; k < _9501; k++)\n    {\n        float _9514 = float(k & 1);\n        float _9518 = float((k >> 1) & 1);\n        float _9522 = float((k >> 2) & 1);\n        if (_9514 > 0.5f)\n        {\n            _9528 = _9422.x;\n        }\n        else\n        {\n            _9528 = 1.0f - _9422.x;\n        }\n        if (_9518 > 0.5f)\n        {\n            _9541 = _9422.y;\n        }\n        else\n        {\n            _9541 = 1.0f - _9422.y;\n        }\n        if (_9522 > 0.5f)\n        {\n            _9555 = _9422.z;\n        }\n        else\n        {\n            _9555 = 1.0f - _9422.z;\n        }\n        float _9565 = (_9528 * _9541) * _9555;\n        if (!(_9565 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9578 = min(_9418 + float3(_9514, _9518, _9522), _9409);\n        int _9598 = int(((_9342.x + _9578.x) + (_9337.x * (_9578.y + (_9337.y * _9578.z)))) + 0.5f);\n        float2 _9613 = float2(float(_9598 % _9438) * 10.0f, 1024.0f + (float(_9598 / _9438) * 11.0f));\n        float2 param_4 = _9613 + float2(9.5f, 10.5f);\n        float4 _9621 = fa_gi_fetch(param_4);\n        bool _9624 = _9621.y < 0.5f;\n        bool _9633;\n        if (!_9624)\n        {\n            _9633 = _9621.x > _9347.y;\n        }\n        else\n        {\n            _9633 = _9624;\n        }\n        if (_9633)\n        {\n            continue;\n        }\n        float3 _9645 = _9433 - (_9372 + (_9578 * _9365));\n        float _9648 = length(_9645);\n        float3 _9654 = _9645 / max(_9648, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9664 = max(9.9999997473787516355514526367188e-05f, (dot(-_9654, n) + 1.0f) * 0.5f);\n        float w = _9565 * (_9664 * _9664);\n        float3 param_5 = _9654;\n        float2 param_6 = (_9613 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9683 = fa_gi_fetch(param_6);\n        float _9690 = _9648 / max(_9342.z, 9.9999997473787516355514526367188e-05f);\n        float _9693 = _9683.x;\n        if (_9690 > _9693)\n        {\n            float _9706 = max(_9683.y - (_9693 * _9693), 0.0f);\n            float _9711 = _9690 - _9693;\n            float _9720 = _9706 / max(_9706 + (_9711 * _9711), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9720 * _9720) * _9720);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9613 + float2(0.5f, 10.5f);\n        float2 param_8 = _9613 + float2(1.5f, 10.5f);\n        float2 param_9 = _9613 + float2(2.5f, 10.5f);\n        float2 param_10 = _9613 + float2(3.5f, 10.5f);\n        float2 param_11 = _9613 + float2(4.5f, 10.5f);\n        float2 param_12 = _9613 + float2(5.5f, 10.5f);\n        float2 param_13 = _9613 + float2(6.5f, 10.5f);\n        float2 param_14 = _9613 + float2(7.5f, 10.5f);\n        float2 param_15 = _9613 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9443)) + (fa_gi_fetch(param_9).xyz * _9447)) + (fa_gi_fetch(param_10).xyz * _9451)) + (fa_gi_fetch(param_11).xyz * _9458)) + (fa_gi_fetch(param_12).xyz * _9465)) + (fa_gi_fetch(param_13).xyz * _9474)) + (fa_gi_fetch(param_14).xyz * _9481)) + (fa_gi_fetch(param_15).xyz * _9494)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9394 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9843;\n    if (_689_fa_gi.z > 0.5f)\n    {\n        _9843 = _9347.x;\n    }\n    else\n    {\n        _9843 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9342.w * _9843);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9867 = normalize(_689_fa_camera_pos.xyz - fa_world_pos);\n    int _9872 = int(_689_fa_gi.x + 0.5f);\n    int _9877 = int(_689_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9877) && (k < 8); k++)\n    {\n        int param = _9872 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9867;\n        float3 _9902 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9907 = param_3 * left;\n        acc += (_9902 * _9907);\n        left -= _9907;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_689_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9936 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9936;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_689_fa_gi_px.x > 0.5f)\n    {\n        float4 _9978 = float4(fa_world_pos, 1.0f);\n        float2 _9997 = float2(dot(_689_fa_ct_vpx, _9978), dot(_689_fa_ct_vpy, _9978)) / max(dot(_689_fa_ct_vpw, _9978), 9.9999997473787516355514526367188e-05f).xx;\n        float _10006;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _10006 = (_9997.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10006 = 0.5f - (_9997.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9997.x * 0.5f) + 0.5f, _10006) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_689_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _689_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_689_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_689_fa_cl_info.x) + int(_689_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_689_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6930;\n    if (fa_lm.z > 0.5f)\n    {\n        _6930 = 0.0f;\n    }\n    else\n    {\n        _6930 = 1.0f - clamp(_689_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6941 = _6930 < 1.0f;\n    bool _6947;\n    if (_6941)\n    {\n        int param = li;\n        _6947 = fa_light_baked(param);\n    }\n    else\n    {\n        _6947 = _6941;\n    }\n    return _6947 ? _6930 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7162 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7168;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7168 = normalize(_7162);\n    }\n    else\n    {\n        _7168 = normalize(_7162 - world_pos);\n    }\n    float3 _7183;\n    if (dot(gn, _7168) < 0.0f)\n    {\n        _7183 = -gn;\n    }\n    else\n    {\n        _7183 = gn;\n    }\n    return _7183;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _833_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _833_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _952 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _965 = (c - (ru * hx)) - p;\n        float3 _971 = ru * (2.0f * hx);\n        float _977 = max(dot(_971, _971), 9.9999999392252902907785028219223e-09f);\n        float _981 = dot(_965, _971);\n        float t = clamp((-_981) / _977, 0.0f, 1.0f);\n        if (_952)\n        {\n            float _996 = dot(r, _971);\n            float _1002 = _977 - (_996 * _996);\n            if (abs(_1002) > (9.9999997473787516355514526367188e-06f * _977))\n            {\n                t = clamp(((dot(r, _965) * _996) - _981) / _1002, 0.0f, 1.0f);\n            }\n        }\n        return (p + _965) + (_971 * t);\n    }\n    float3 q = p;\n    float _1034 = dot(r, axis);\n    bool _1042;\n    if (_952)\n    {\n        _1042 = abs(_1034) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1042 = _952;\n    }\n    if (_1042)\n    {\n        float _1052 = dot(c - p, axis) / _1034;\n        if (_1052 > 0.0f)\n        {\n            q = p + (r * _1052);\n        }\n    }\n    float3 _1065 = q - c;\n    float2 xy = float2(dot(_1065, ru), dot(_1065, uu));\n    if (shape > 0.5f)\n    {\n        float _1080 = length(xy);\n        if (_1080 > hx)\n        {\n            xy *= (hx / _1080);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _719 = abs(d);\n    float _721 = _719.x;\n    float _723 = _719.y;\n    bool _724 = _721 >= _723;\n    bool _732;\n    if (_724)\n    {\n        _732 = _721 >= _719.z;\n    }\n    else\n    {\n        _732 = _724;\n    }\n    int _733;\n    if (_732)\n    {\n        _733 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _747;\n        if (_723 >= _719.z)\n        {\n            _747 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _747 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _733 = _747;\n    }\n    return _733;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _872 = dot(d, right);\n    float _876 = dot(d, up);\n    float _887;\n    if (((_872 * _872) + (_876 * _876)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _887 = atan2(_876, _872) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _887 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_887 - floor(_887)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1118 = fa_light_base(param);\n    bool _1122 = _689_fa_ambient.w > 4.5f;\n    int param_1 = _1118;\n    float4 _1126 = fa_light_texel(param_1);\n    int param_2 = _1118 + 1;\n    float4 _1131 = fa_light_texel(param_2);\n    float _1134 = _1131.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1146 = _1122 && (_1134 > 2.5f);\n    fa_light_is_area = _1146;\n    bool _1148 = _1134 < 0.5f;\n    float3 l;\n    if (_1148)\n    {\n        l = normalize(_1126.xyz);\n        if (_1122)\n        {\n            int param_3 = _1118 + 6;\n            float4 _1162 = fa_light_texel(param_3);\n            if (_1162.z > 0.5f)\n            {\n                int param_4 = _1118 + 4;\n                float4 _1172 = fa_light_texel(param_4);\n                int param_5 = _1118 + 5;\n                float4 _1177 = fa_light_texel(param_5);\n                float2 param_6 = _1162.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1172.xyz) * _1172.w, (-dot(world_pos, _1177.xyz)) * _1177.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1207 = _1126.xyz;\n        float3 _1209 = _1207 - world_pos;\n        float3 to_light = _1209;\n        float _1212 = length(_1209);\n        float reach = _1212;\n        bool front = true;\n        if (_1146)\n        {\n            int param_8 = _1118 + 7;\n            reach = max(_1212 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1118 + 4;\n            float4 _1236 = fa_light_texel(param_9);\n            int param_10 = _1118 + 5;\n            float4 _1241 = fa_light_texel(param_10);\n            int param_11 = _1118 + 6;\n            float4 _1246 = fa_light_texel(param_11);\n            float _1247 = _1246.w;\n            int param_12 = _1118 + 2;\n            float3 _1254 = normalize(fa_light_texel(param_12).xyz);\n            bool _1256 = _1247 > 1.5f;\n            bool _1264;\n            if (!_1256)\n            {\n                _1264 = dot(_1254, to_light) < 0.0f;\n            }\n            else\n            {\n                _1264 = _1256;\n            }\n            front = _1264;\n            float3 r = 0.0f.xxx;\n            float3 _1273 = _689_fa_camera_pos.xyz - world_pos;\n            bool _1277 = dot(n, n) > 0.5f;\n            bool _1285;\n            if (_1277)\n            {\n                _1285 = dot(_1273, _1273) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1285 = _1277;\n            }\n            if (_1285)\n            {\n                r = reflect(-normalize(_1273), normalize(n));\n            }\n            float3 param_13 = _1207;\n            float3 param_14 = _1254;\n            float3 param_15 = _1236.xyz;\n            float3 param_16 = _1241.xyz;\n            float param_17 = _1236.w;\n            float param_18 = _1241.w;\n            float param_19 = _1247;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1321 = length(to_light);\n        dist = _1321;\n        l = to_light / max(_1321, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1335 = reach / max(_1126.w, 0.001000000047497451305389404296875f);\n        float _1341 = clamp(1.0f - (_1335 * _1335), 0.0f, 1.0f);\n        float _1343;\n        if (front)\n        {\n            _1343 = _1341 * _1341;\n        }\n        else\n        {\n            _1343 = 0.0f;\n        }\n        atten = _1343;\n        bool _1354 = _1134 < 2.5f;\n        if ((_1134 > 1.5f) && _1354)\n        {\n            int param_22 = _1118 + 2;\n            float4 _1362 = fa_light_texel(param_22);\n            float _1372 = _1362.w;\n            int param_23 = _1118 + 3;\n            float4 _1377 = fa_light_texel(param_23);\n            float _1378 = _1377.x;\n            float cos_inner = _1378;\n            if (_1378 > 1.5f)\n            {\n                cos_inner = lerp(_1372, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1372, cos_inner, dot(-l, normalize(_1362.xyz)));\n        }\n        if (_1122 && (_1134 < 1.5f))\n        {\n            int param_24 = _1118 + 6;\n            float4 _1402 = fa_light_texel(param_24);\n            if (_1402.z > 0.5f)\n            {\n                float3 _1410 = -to_light;\n                int param_25 = _1118 + 4;\n                int param_26 = _1118 + 5;\n                float3 _1424 = fa_light_texel(param_25).xyz;\n                float3 _1428 = fa_light_texel(param_26).xyz;\n                float3 _1437 = float3(dot(_1410, _1424), dot(_1410, _1428), dot(_1410, cross(_1424, _1428)));\n                float3 param_27 = _1437;\n                int _1441 = fa_cube_face(param_27);\n                int param_28 = _1441;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1468 = float2(dot(_1437, cross(param_29, param_30)), dot(_1437, param_30)) / max(dot(_1437, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1472 = _1441 / 3;\n                float2 param_31 = _1402.xy + (float2(float(_1441 - (_1472 * 3)), float(_1472)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1468.x), 0.5f - (0.5f * _1468.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1118 + 7;\n            float4 _1502 = fa_light_texel(param_33);\n            if (_1502.z > 0.5f)\n            {\n                int param_34 = _1118 + 2;\n                int param_35 = _1118 + 4;\n                int param_36 = _1118 + 5;\n                float2 param_37 = _1502.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1122 && _1354)\n            {\n                int param_42 = _1118 + 6;\n                float4 _1549 = fa_light_texel(param_42);\n                int param_43 = _1118 + 7;\n                float4 _1554 = fa_light_texel(param_43);\n                bool _1557 = _1549.z > 0.5f;\n                bool _1564;\n                if (!_1557)\n                {\n                    _1564 = _1554.z > 0.5f;\n                }\n                else\n                {\n                    _1564 = _1557;\n                }\n                if (_1564)\n                {\n                    int param_44 = _1118 + 2;\n                    float4 _1571 = fa_light_texel(param_44);\n                    float3 _1575 = normalize(_1571.xyz);\n                    int param_45 = _1118 + 4;\n                    float4 _1580 = fa_light_texel(param_45);\n                    int param_46 = _1118 + 5;\n                    float4 _1585 = fa_light_texel(param_46);\n                    if (_1557)\n                    {\n                        float3 _1593 = -to_light;\n                        float _1600 = _1571.w;\n                        float _1616 = 0.5f / max(dot(_1593, _1575) * (sqrt(max(1.0f - (_1600 * _1600), 0.0f)) / max(_1600, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1549.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1593, _1580.xyz) * _1616), 0.5f - (dot(_1593, _1585.xyz) * _1616));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1554.z > 0.5f)\n                    {\n                        float2 param_49 = _1554.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1575;\n                        float3 param_52 = _1580.xyz;\n                        float3 param_53 = _1585.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11317 = _1131.xyz * atten;\n    if (_1122)\n    {\n        _11317 *= fa_light_tint;\n    }\n    int _1685;\n    if (_1148)\n    {\n        _1685 = 0;\n    }\n    else\n    {\n        _1685 = ((_1134 > 1.5f) && (_1134 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11328 = { l, _11317, atten, 1.0f, dist, _1685 };\n    return _11328;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2411;\n    if (i == 0)\n    {\n        _2411 = _2421_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2427;\n        if (i == 1)\n        {\n            _2427 = _2421_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2435;\n            if (i == 2)\n            {\n                _2435 = _2421_fa_shadow_split.z;\n            }\n            else\n            {\n                _2435 = _2421_fa_shadow_split.w;\n            }\n            _2427 = _2435;\n        }\n        _2411 = _2427;\n    }\n    return _2411;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2468 = fa_shadow_depth(param, param_1);\n    float _2472;\n    if (conv.x < 0.5f)\n    {\n        _2472 = _2468;\n    }\n    else\n    {\n        _2472 = (conv.y * conv.z) / (conv.z - (_2468 * (conv.z - conv.y)));\n    }\n    return _2472;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2518 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2524 = float2(cos(_2518), sin(_2518));\n    float2 dir = _2524;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2533;\n        if (k < 0.0f)\n        {\n            _2533 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2533 = k;\n        }\n        float _2552 = clamp((_2533 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2571 = sqrt((float(i) + 0.5f) * 0.0625f) * _2552;\n            float2 param_3 = uv + (dir * (_2421_fa_shadow_bias.zw * _2571));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2585 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2585 < (zr - (_2571 * plane)))\n            {\n                sum += _2585;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2613 = sum / cnt;\n        float _2623;\n        if (k < 0.0f)\n        {\n            _2623 = (-k) / max(_2613, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2623 = k;\n        }\n        radius = clamp(((max(zr - _2613, 0.0f) * unit) * _2623) / texel_m, 1.5f, 16.0f);\n        dir = _2524;\n    }\n    float lit = 0.0f;\n    int _2649 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2649; i_1++)\n    {\n        float _2668 = sqrt((float(i_1) + 0.5f) / float(_2649)) * radius;\n        float2 param_7 = uv + (dir * (_2421_fa_shadow_bias.zw * _2668));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2668 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2649);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2714 = max(_2421_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2719 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2725 = sqrt(1.0f - (_2719 * _2719));\n    float _2733 = min(_2725 / max(_2719, 0.20000000298023223876953125f), 4.0f);\n    float _2738;\n    if (_2421_fa_shadow_bias.y > 0.0f)\n    {\n        _2738 = _2421_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2738 = 1.5f * _2421_fa_shadow_info[ci].x;\n    }\n    float4 _2763 = mul(float4(world + (n * (_2738 * _2725)), 1.0f), _2421_fa_shadow_mat[ci]);\n    float _2770 = _2763.x;\n    bool _2773 = _2770 < _2421_fa_shadow_rect[ci].x;\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2770 > _2421_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2763.y < _2421_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2800;\n    if (!_2791)\n    {\n        _2800 = _2763.y > _2421_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2800 = _2791;\n    }\n    bool _2807;\n    if (!_2800)\n    {\n        _2807 = _2763.z > 1.0f;\n    }\n    else\n    {\n        _2807 = _2800;\n    }\n    if (_2807)\n    {\n        return -1.0f;\n    }\n    float _2815;\n    if (_2421_fa_shadow_bias.x > 0.0f)\n    {\n        _2815 = _2421_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2815 = 1.5f * _2421_fa_shadow_info[ci].x;\n    }\n    float2 param = _2763.xy;\n    float4 param_1 = _2421_fa_shadow_rect[ci];\n    float param_2 = _2763.z - ((_2815 * (1.0f + (0.5f * _2733))) / _2714);\n    float param_3 = _2421_fa_shadow_info[ci].x;\n    float param_4 = _2714;\n    float param_5 = _2714 * 0.25f;\n    float param_6 = ((_2421_fa_shadow_info[ci].x * min(_2733, 3.0f)) * 0.5f) / _2714;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2421_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2421_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_689_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3193 = int(_2421_fa_shadow_cfg.x + 0.5f);\n    if (_3193 < 1)\n    {\n        return 1.0f;\n    }\n    float _3208 = dot(world - _2421_fa_shadow_eye.xyz, _2421_fa_shadow_fwd.xyz);\n    int param = _3193 - 1;\n    if (_3208 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3220 = _3193 > 1;\n    bool _3227;\n    if (_3220)\n    {\n        _3227 = _3208 > _2421_fa_shadow_split.x;\n    }\n    else\n    {\n        _3227 = _3220;\n    }\n    if (_3227)\n    {\n        ci = 1;\n    }\n    bool _3231 = _3193 > 2;\n    bool _3238;\n    if (_3231)\n    {\n        _3238 = _3208 > _2421_fa_shadow_split.y;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    if (_3238)\n    {\n        ci = 2;\n    }\n    bool _3242 = _3193 > 3;\n    bool _3249;\n    if (_3242)\n    {\n        _3249 = _3208 > _2421_fa_shadow_split.z;\n    }\n    else\n    {\n        _3249 = _3242;\n    }\n    if (_3249)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3260 = min(_3193, 4);\n    float _3301;\n    for (int c = ci; c < _3260; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3280 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3280;\n            break;\n        }\n        if (_3280 < 0.0f)\n        {\n            continue;\n        }\n        s = _3280;\n        ci = c;\n        if (_2421_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3301 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3301 = _2421_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3320 = _2421_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3301, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3208 - (fa_shadow_split_at(param_7) - _3320)) / _3320, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3352;\n        if ((ci + 1) < _3193)\n        {\n            _3352 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3352 = 1.0f;\n        }\n        s = lerp(s, _3352, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3460 = _689_fa_ct_b.y > 0.5f;\n    bool _3466;\n    if (_3460)\n    {\n        _3466 = _689_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3466 = _3460;\n    }\n    if (_3466)\n    {\n        float _3480 = dot(_689_fa_ct_fwd.xyz, fa_world_pos) + _689_fa_ct_fwd.w;\n        float4 _3488 = float4(fa_world_pos, 1.0f);\n        float _3494 = dot(_689_fa_ct_vpw, _3488);\n        if (_3494 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3513 = float2(dot(_689_fa_ct_vpx, _3488), dot(_689_fa_ct_vpy, _3488)) / _3494.xx;\n            float _3518 = (_3513.x * 0.5f) + 0.5f;\n            float _3522;\n            if (_689_fa_ct_a.y > 0.5f)\n            {\n                _3522 = (_3513.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3522 = 0.5f - (_3513.y * 0.5f);\n            }\n            bool _3538 = _3518 >= 0.0f;\n            bool _3544;\n            if (_3538)\n            {\n                _3544 = _3518 < 1.0f;\n            }\n            else\n            {\n                _3544 = _3538;\n            }\n            bool _3550;\n            if (_3544)\n            {\n                _3550 = _3522 >= 0.0f;\n            }\n            else\n            {\n                _3550 = _3544;\n            }\n            bool _3556;\n            if (_3550)\n            {\n                _3556 = _3522 < 1.0f;\n            }\n            else\n            {\n                _3556 = _3550;\n            }\n            if (_3556)\n            {\n                float4 _3581 = fa_screen_tex.Load(int3(clamp(int2(float2(_3518, _3522) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3584 = _3581.w > 0.5f;\n                bool _3600;\n                if (_3584)\n                {\n                    _3600 = abs(_3480 - _3581.x) <= (((0.00200000009499490261077880859375f * _3480) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3600 = _3584;\n                }\n                if (_3600)\n                {\n                    rt_hit = true;\n                    rt_vis = _3581.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3607 = !rt_hit;\n    bool _3614;\n    if (!_3607)\n    {\n        _3614 = _689_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3614 = _3607;\n    }\n    if (_3614)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3630;\n        if (_689_fa_ct_b.z > 0.5f)\n        {\n            _3630 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3630 = rt_vis;\n        }\n        return _3630;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3653 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3656 = _3653.w > 0.5f;\n    bool _3666;\n    if (_3656)\n    {\n        _3666 = abs(d - _3653.x) <= tol;\n    }\n    else\n    {\n        _3666 = _3656;\n    }\n    if (_3666)\n    {\n        best = min(best, mod(floor(_3653.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2873 = _689_fa_pbr.z < 0.5f;\n    bool _2880;\n    if (!_2873)\n    {\n        _2880 = _2421_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2880 = _2873;\n    }\n    if (_2880)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2893 = fa_light_texel(param);\n    float _2894 = _2893.x;\n    if (_2894 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2903 = int(_2894 + 0.5f);\n    int param_1 = _2903;\n    float4 _2907 = fa_light_texel(param_1);\n    int param_2 = _2903 + 1;\n    float4 _2912 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2915 = _2907.y;\n    if (_2915 > 0.0f)\n    {\n        float _2932 = 1.0f - smoothstep(0.75f * _2915, _2915, length(world - _2421_fa_shadow_eye.xyz));\n        fade = _2932;\n        if (_2932 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2907.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2956 = (_2903 + 2) + (face * 6);\n    int param_4 = _2956;\n    int param_5 = _2956 + 1;\n    int param_6 = _2956 + 3;\n    float4 _2970 = fa_light_texel(param_6);\n    int param_7 = _2956 + 4;\n    float4 _2975 = fa_light_texel(param_7);\n    int param_8 = _2956 + 5;\n    float4 _2980 = fa_light_texel(param_8);\n    float _2992 = _2980.x * max(dot(_2970, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2997 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3020 = clamp(dot(n, _2970.xyz), -1.0f, 1.0f);\n    float _3039 = min(sqrt(1.0f - (_3020 * _3020)) / max(abs(dot(n, world - lpos)) / max(dot(_2970, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3042 = _2912.y;\n    float _3044;\n    if (_3042 > 0.0f)\n    {\n        _3044 = _3042;\n    }\n    else\n    {\n        _3044 = 1.5f * _2992;\n    }\n    float4 _3064 = float4(world + (n * (_3044 * sqrt(1.0f - (_2997 * _2997)))), 1.0f);\n    float _3068 = dot(_2970, _3064);\n    float _3071 = _2980.y;\n    if (_3068 < _3071)\n    {\n        return 1.0f;\n    }\n    float2 _3086 = float2(dot(fa_light_texel(param_4), _3064), dot(fa_light_texel(param_5), _3064)) / _3068.xx;\n    float _3088 = _3086.x;\n    bool _3091 = _3088 < _2975.x;\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3088 > _2975.z;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3086.y < _2975.y;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    bool _3118;\n    if (!_3109)\n    {\n        _3118 = _3086.y > _2975.w;\n    }\n    else\n    {\n        _3118 = _3109;\n    }\n    if (_3118)\n    {\n        return 1.0f;\n    }\n    float _3124 = _2912.x;\n    float _3126;\n    if (_3124 > 0.0f)\n    {\n        _3126 = _3124;\n    }\n    else\n    {\n        _3126 = 1.5f * _2992;\n    }\n    float2 param_9 = _3086;\n    float4 param_10 = _2975;\n    float param_11 = _3068 - (_3126 * (1.0f + (0.5f * _3039)));\n    float param_12 = _2992;\n    float param_13 = 1.0f;\n    float param_14 = _2980.z * 0.25f;\n    float param_15 = (_2992 * min(_3039, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3071, _2980.z);\n    int param_17 = int(_2907.z + 0.5f);\n    float param_18 = _2907.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3686 = _689_fa_ct_b.w > 0.5f;\n    bool _3692;\n    if (_3686)\n    {\n        _3692 = _689_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3692 = _3686;\n    }\n    bool _3698;\n    if (_3692)\n    {\n        _3698 = _2421_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3698 = _3692;\n    }\n    if (_3698)\n    {\n        int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3710 = fa_light_texel(param);\n        float _3711 = _3710.z;\n        if (_3711 > 0.5f)\n        {\n            traced = true;\n            float _3724 = dot(_689_fa_ct_fwd.xyz, world) + _689_fa_ct_fwd.w;\n            float _3730 = ((0.00200000009499490261077880859375f * _3724) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3736 = float4(world, 1.0f);\n            float _3741 = dot(_689_fa_ct_vpw, _3736);\n            if (_3741 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3758 = float2(dot(_689_fa_ct_vpx, _3736), dot(_689_fa_ct_vpy, _3736)) / _3741.xx;\n                float _3763 = (_3758.x * 0.5f) + 0.5f;\n                float _3767;\n                if (_689_fa_ct_a.y > 0.5f)\n                {\n                    _3767 = (_3758.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3767 = 0.5f - (_3758.y * 0.5f);\n                }\n                bool _3783 = _3763 >= 0.0f;\n                bool _3789;\n                if (_3783)\n                {\n                    _3789 = _3763 < 1.0f;\n                }\n                else\n                {\n                    _3789 = _3783;\n                }\n                bool _3795;\n                if (_3789)\n                {\n                    _3795 = _3767 >= 0.0f;\n                }\n                else\n                {\n                    _3795 = _3789;\n                }\n                bool _3801;\n                if (_3795)\n                {\n                    _3801 = _3767 < 1.0f;\n                }\n                else\n                {\n                    _3801 = _3795;\n                }\n                if (_3801)\n                {\n                    int2 _3808 = int2(_689_fa_ct_a.zw);\n                    int2 _3819 = clamp(int2(float2(_3763, _3767) * _689_fa_ct_a.zw), int2(0, 0), _3808 - int2(1, 1));\n                    float _3823;\n                    if (_3711 < 1.5f)\n                    {\n                        _3823 = 1.0f;\n                    }\n                    else\n                    {\n                        _3823 = (_3711 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3838 = fa_screen_tex.Load(int3(_3819, 0));\n                    bool _3841 = _3838.w > 0.5f;\n                    bool _3851;\n                    if (_3841)\n                    {\n                        _3851 = abs(_3724 - _3838.x) <= _3730;\n                    }\n                    else\n                    {\n                        _3851 = _3841;\n                    }\n                    if (_3851)\n                    {\n                        best = mod(floor(_3838.z / _3823), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3819 + int2(-1, -1);\n                        int2 param_2 = _3808;\n                        float param_3 = _3724;\n                        float param_4 = _3730;\n                        float param_5 = _3823;\n                        float param_6 = best;\n                        float _3877 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3877;\n                        int2 param_7 = _3819 + int2(0, -1);\n                        int2 param_8 = _3808;\n                        float param_9 = _3724;\n                        float param_10 = _3730;\n                        float param_11 = _3823;\n                        float param_12 = _3877;\n                        float _3892 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3892;\n                        int2 param_13 = _3819 + int2(1, -1);\n                        int2 param_14 = _3808;\n                        float param_15 = _3724;\n                        float param_16 = _3730;\n                        float param_17 = _3823;\n                        float param_18 = _3892;\n                        float _3907 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3907;\n                        int2 param_19 = _3819 + int2(-1, 0);\n                        int2 param_20 = _3808;\n                        float param_21 = _3724;\n                        float param_22 = _3730;\n                        float param_23 = _3823;\n                        float param_24 = _3907;\n                        float _3922 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3922;\n                        int2 param_25 = _3819 + int2(1, 0);\n                        int2 param_26 = _3808;\n                        float param_27 = _3724;\n                        float param_28 = _3730;\n                        float param_29 = _3823;\n                        float param_30 = _3922;\n                        float _3937 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3937;\n                        int2 param_31 = _3819 + int2(-1, 1);\n                        int2 param_32 = _3808;\n                        float param_33 = _3724;\n                        float param_34 = _3730;\n                        float param_35 = _3823;\n                        float param_36 = _3937;\n                        float _3952 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3952;\n                        int2 param_37 = _3819 + int2(0, 1);\n                        int2 param_38 = _3808;\n                        float param_39 = _3724;\n                        float param_40 = _3730;\n                        float param_41 = _3823;\n                        float param_42 = _3952;\n                        float _3967 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3967;\n                        int2 param_43 = _3819 + int2(1, 1);\n                        int2 param_44 = _3808;\n                        float param_45 = _3724;\n                        float param_46 = _3730;\n                        float param_47 = _3823;\n                        float param_48 = _3967;\n                        float _3982 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3982;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3985 = !traced;\n    bool _3992;\n    if (!_3985)\n    {\n        _3992 = _689_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3992 = _3985;\n    }\n    if (_3992)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6144 = _689_fa_ct_a.x < 0.5f;\n    bool _6151;\n    if (!_6144)\n    {\n        _6151 = _2421_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6151 = _6144;\n    }\n    if (_6151)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6164 = fa_light_texel(param);\n    float _6165 = _6164.y;\n    float len = _6165;\n    if (_6165 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6177 = length(world - _689_fa_camera_pos.xyz);\n    float _6186 = 1.0f - smoothstep(0.5f * _689_fa_ct_b.x, _689_fa_ct_b.x, _6177);\n    if (_6186 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6192 = len;\n    float _6195 = min(_6192, 0.89999997615814208984375f * dist);\n    len = _6195;\n    float _6200 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6177);\n    float _6205 = _6200 + (0.5f * _6195);\n    float3 _6211 = world + (gn * _6200);\n    float _6213 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6274;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6228 = (float(k) + _6213) * 0.083333335816860198974609375f;\n        float3 _6236 = _6211 + (l * (_6228 * len));\n        float4 _6242 = float4(_6236, 1.0f);\n        float _6247 = dot(_689_fa_ct_vpw, _6242);\n        if (_6247 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6265 = float2(dot(_689_fa_ct_vpx, _6242), dot(_689_fa_ct_vpy, _6242)) / _6247.xx;\n        float _6269 = _6265.x * 0.5f;\n        float _6270 = _6269 + 0.5f;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _6274 = (_6265.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6274 = 0.5f - (_6265.y * 0.5f);\n        }\n        bool _6290 = _6270 < 0.0f;\n        bool _6297;\n        if (!_6290)\n        {\n            _6297 = _6270 >= 1.0f;\n        }\n        else\n        {\n            _6297 = _6290;\n        }\n        bool _6304;\n        if (!_6297)\n        {\n            _6304 = _6274 < 0.0f;\n        }\n        else\n        {\n            _6304 = _6297;\n        }\n        bool _6311;\n        if (!_6304)\n        {\n            _6311 = _6274 >= 1.0f;\n        }\n        else\n        {\n            _6311 = _6304;\n        }\n        if (_6311)\n        {\n            break;\n        }\n        float4 _6335 = fa_screen_tex.Load(int3(clamp(int2(float2(_6270, _6274) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6335.w < 0.5f)\n        {\n            continue;\n        }\n        float _6353 = (dot(_689_fa_ct_fwd.xyz, _6236) + _689_fa_ct_fwd.w) - _6335.x;\n        if ((_6353 > _6200) && (_6353 < _6205))\n        {\n            occ = max(occ, (1.0f - (_6228 * _6228)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6270, 0.5f - _6269), min(_6274, 1.0f - _6274))));\n        }\n    }\n    return 1.0f - (occ * _6186);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7015 = fa_baked_keep(param);\n    if (_7015 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11398 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11398;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7041 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11400 = _7041.color;\n    float _11401 = _7041.attenuation;\n    float _11402 = _7041.shadow;\n    bool _7044 = _7041.type == 0;\n    if (_7044 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7041.direction;\n        float _7055 = fa_shadow_factor(param_5, param_6);\n        _11402 = _7055;\n        _11400 *= _7055;\n    }\n    else\n    {\n        bool _7066 = _7041.type != 0;\n        bool _7072;\n        if (_7066)\n        {\n            _7072 = _11401 > 0.0f;\n        }\n        else\n        {\n            _7072 = _7066;\n        }\n        if (_7072)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7041.direction;\n            float _7091 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11402 = _7091;\n            _11400 *= _7091;\n        }\n    }\n    bool _7101 = _689_fa_ct_a.x > 0.5f;\n    bool _7107;\n    if (_7101)\n    {\n        _7107 = _11401 > 0.0f;\n    }\n    else\n    {\n        _7107 = _7101;\n    }\n    if (_7107)\n    {\n        float _7114;\n        if (_7044)\n        {\n            _7114 = 1000000000.0f;\n        }\n        else\n        {\n            _7114 = _7041._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7041.direction;\n        float param_18 = _7114;\n        float _7132 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11402 *= _7132;\n        _11400 *= _7132;\n    }\n    float _7145 = _11401;\n    float _7146 = _7145 * _7015;\n    _11401 = _7146;\n    float3 _7150 = _11400;\n    float3 _7151 = _7150 * _7015;\n    _11400 = _7151;\n    LightSample _11417 = { _7041.direction, _7151, _7146, _11402, _7041._distance, _7041.type };\n    return _11417;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7222 = v - (n * dot(v, n));\n    float3 t = _7222;\n    float _7226 = dot(_7222, _7222);\n    float l2 = _7226;\n    if (_7226 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7236;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7236 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7236 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7236;\n        l2 = dot(_7236, _7236);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7623;\n    if ((j == 0) || (j == 7))\n    {\n        _7623 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7633;\n        if ((j == 3) || (j == 4))\n        {\n            _7633 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7633 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7623 = _7633;\n    }\n    float _7654;\n    if ((j == 1) || (j == 2))\n    {\n        _7654 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 5) || (j == 6))\n        {\n            _7663 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7663 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7654 = _7663;\n    }\n    return (pc + (ex * _7623)) + (ey * _7654);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7271 = dot(a, a);\n    float _7275 = dot(b, b);\n    if ((_7271 < 1.0000000195414813782625560981111e-24f) || (_7275 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7289 = a * rsqrt(_7271);\n    float3 _7294 = b * rsqrt(_7275);\n    float _7298 = dot(_7289, _7294);\n    float _7301 = abs(_7298);\n    float g = (((((((((((0.0416471660137176513671875f * _7301) - 0.1924748718738555908203125f) * _7301) + 0.4179156124591827392578125f) * _7301) - 0.616057217121124267578125f) * _7301) + 0.777722418308258056640625f) * _7301) - 0.999542415142059326171875f) * _7301) + 1.570791721343994140625f;\n    if (_7298 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7298 * _7298), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7289, _7294) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7358 = a.z > 0.0f;\n    bool _7362 = b.z > 0.0f;\n    if (_7358 && _7362)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7358 != _7362)\n        {\n            float3 _7397 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7397.z = 0.0f;\n            if (_7358)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7397;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7397;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7397;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7397;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7446 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7472 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7498 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7524 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7446;\n    float3 param_1 = _7472;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7472;\n    float3 param_7 = _7498;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7498;\n    float3 param_13 = _7524;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7524;\n    float3 param_19 = _7446;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7692 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7710;\n    for (int k = 0; k < (2 * _7692); k++)\n    {\n        bool _7707 = k >= _7692;\n        if (_7707)\n        {\n            _7710 = k - _7692;\n        }\n        else\n        {\n            _7710 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7692 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7756 = 2 * _7710;\n            int param_4 = _7756 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7756 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7756 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7793 = _7707.xxxx;\n        float4 param_16 = float4(_7793.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7793.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7793.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7793.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7804 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7707)\n        {\n            float2 _11670 = sum;\n            _11670.y = _11670.y + _7804;\n            sum = _11670;\n        }\n        else\n        {\n            float2 _11673 = sum;\n            _11673.x = _11673.x + _7804;\n            sum = _11673;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7828 = fa_light_base(param);\n    int param_1 = _7828;\n    int param_2 = _7828 + 1;\n    int param_3 = _7828 + 2;\n    int param_4 = _7828 + 4;\n    float4 _7850 = fa_light_texel(param_4);\n    int param_5 = _7828 + 5;\n    float4 _7855 = fa_light_texel(param_5);\n    int param_6 = _7828 + 6;\n    float4 _7860 = fa_light_texel(param_6);\n    float _7861 = _7860.w;\n    float3 _7866 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7868 = _7861 < 1.5f;\n    bool _7875;\n    if (_7868)\n    {\n        _7875 = dot(normalize(fa_light_texel(param_3).xyz), _7866) >= 0.0f;\n    }\n    else\n    {\n        _7875 = _7868;\n    }\n    if (_7875)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7884 = (_7861 > 0.5f) && _7868;\n    float _7888 = _7884 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7891 = _7850.xyz;\n    float _7893 = _7850.w;\n    float3 _7899 = _7855.xyz;\n    float _7901 = _7855.w;\n    float3 up = _7899 * (_7901 * _7888);\n    float _7907;\n    if (_7884)\n    {\n        _7907 = (3.1415927410125732421875f * _7893) * _7893;\n    }\n    else\n    {\n        _7907 = (4.0f * _7893) * _7901;\n    }\n    if (_7861 > 1.5f)\n    {\n        float3 _7933 = cross(_7891, -_7866);\n        float3 perp = _7933;\n        float _7937 = dot(_7933, _7933);\n        float3 _7940;\n        if (_7937 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7940 = perp * rsqrt(_7937);\n        }\n        else\n        {\n            _7940 = _7899;\n        }\n        perp = _7940;\n        up = _7940 * _7901;\n    }\n    float _7961 = max(_7907, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7971 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7971;\n    float3 param_10 = n;\n    float3 param_11 = _7866;\n    float3 param_12 = _7971;\n    float3 param_13 = n;\n    float3 param_14 = _7891 * (_7893 * _7888);\n    float3 param_15 = _7971;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8002 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8002;\n    float2 param_21 = _8002 + float2(64.0f, 0.0f);\n    float4 _8012 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7861;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8024 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8024.x) + (((f0 * _8012.x) + ((f90.xxx - f0) * _8012.y)) * _8024.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7866, _7866)) + _7961) / _7961) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5755 = 1.0f / alpha;\n    return ((2.0f + _5755) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5755)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5790 = max(dot(L.nc, l), 0.0f);\n    float _5796 = max(dot(L.nc, h), 0.0f);\n    float _5805 = ((_5796 * _5796) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5805) * _5805)) * (0.5f / max(lerp((2.0f * _5790) * L.coat_ndv, _5790 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5790)) * _5790;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8061;\n    if (L.sheen_on)\n    {\n        _8061 = L.sheen_scale;\n    }\n    else\n    {\n        _8061 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8061);\n    float3 _8074 = normalize(l + v);\n    int param = li;\n    float3 _8085 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8094 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8074), 0.0f);\n        float param_3 = _8094;\n        float param_4 = ndv;\n        result += ((L.sheen * _8085) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8094)) * _8094) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8074;\n        float param_8 = max(dot(v, _8074), 0.0f);\n        result += (_8085 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5658 = tdh / at;\n    float _5662 = bdh / ab;\n    float _5674 = ((_5658 * _5658) + (_5662 * _5662)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5674) * _5674);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5858 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5862 = max(_5858 * 0.25f, 1.0f);\n    float _5884 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5888 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5884) * pow(sqrt(max(1.0f - (_5884 * _5884), 0.0f)), _5858)) * (_5858 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5888) * pow(sqrt(max(1.0f - (_5888 * _5888), 0.0f)), _5862)) * (_5862 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5935 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5948 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6014 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6014) * _6014);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5935);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5948;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5935, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5935));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4920 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4923 = _4920.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4923 * _4923, exp2((-9.27999973297119140625f) * ndv)) * _4923) + _4920.y)) + _4920.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4351 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4358 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4365 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4371 = dot(bx.xyz, d);\n    float _4375 = dot(by.xyz, d);\n    float _4379 = dot(bz.xyz, d);\n    float _4385;\n    if (_4371 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4385 = (1.0f - _4351) / _4371;\n    }\n    else\n    {\n        float _4399;\n        if (_4371 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4399 = ((-1.0f) - _4351) / _4371;\n        }\n        else\n        {\n            _4399 = 1000000015047466219876688855040.0f;\n        }\n        _4385 = _4399;\n    }\n    float tx = _4385;\n    float _4416;\n    if (_4375 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4416 = (1.0f - _4358) / _4375;\n    }\n    else\n    {\n        float _4429;\n        if (_4375 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4429 = ((-1.0f) - _4358) / _4375;\n        }\n        else\n        {\n            _4429 = 1000000015047466219876688855040.0f;\n        }\n        _4416 = _4429;\n    }\n    float ty = _4416;\n    float _4445;\n    if (_4379 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4445 = (1.0f - _4365) / _4379;\n    }\n    else\n    {\n        float _4458;\n        if (_4379 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4458 = ((-1.0f) - _4365) / _4379;\n        }\n        else\n        {\n            _4458 = 1000000015047466219876688855040.0f;\n        }\n        _4445 = _4458;\n    }\n    float _4470 = tx;\n    float _4473 = (_4470 > 0.0f) ? _4470 : 1000000015047466219876688855040.0f;\n    tx = _4473;\n    float _4474 = ty;\n    float _4477 = (_4474 > 0.0f) ? _4474 : 1000000015047466219876688855040.0f;\n    ty = _4477;\n    float _4487 = min(_4473, min(_4477, (_4445 > 0.0f) ? _4445 : 1000000015047466219876688855040.0f));\n    if (_4487 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4503 = (fa_world_pos + (d * _4487)) - posw.xyz;\n    float3 _4508;\n    if (dot(_4503, _4503) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4508 = normalize(_4503);\n    }\n    else\n    {\n        _4508 = d;\n    }\n    return _4508;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4183;\n    if (lv == 0)\n    {\n        _4183 = 0.0f;\n    }\n    else\n    {\n        _4183 = res + 2.0f;\n    }\n    float _4193;\n    if (lv == 0)\n    {\n        _4193 = 0.0f;\n    }\n    else\n    {\n        _4193 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4183, _4193)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4239;\n    if (res > 64.5f)\n    {\n        _4239 = 5.0f;\n    }\n    else\n    {\n        _4239 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4254 = clamp(rough, 0.0f, 1.0f) * (_4239 - 1.0f);\n    int _4261 = int(min(floor(_4254), _4239 - 2.0f));\n    float _4266 = _4254 - float(_4261);\n    float3 param = d;\n    float2 _4270 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4261;\n    float2 param_4 = _4270;\n    float3 _4280 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4266 < 0.00200000009499490261077880859375f)\n    {\n        return _4280;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4261 + 1;\n    float2 param_8 = _4270;\n    return lerp(_4280, fa_probe_level(param_5, param_6, param_7, param_8), _4266.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4534 = (1.0f - _689_fa_rpa_tile.w) - _689_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4538 = _4534 > 0.0005000000237487256526947021484375f;\n    bool _4545;\n    if (_4538)\n    {\n        _4545 = _689_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4545 = _4538;\n    }\n    if (_4545)\n    {\n        float _4551 = rough * rough;\n        float _4582 = 0.60000002384185791015625f * _4551;\n        outc = lerp(lerp(_689_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_689_fa_env_horizon.xyz, _689_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4551)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4582, 0.0500000007450580596923828125f + _4582, d.y).xxx), ((_689_fa_env_sky.xyz + _689_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4551 * 0.60000002384185791015625f).xxx) * _4534;\n    }\n    float4 _4646;\n    float4 _4667;\n    float4 _4681;\n    float4 _4695;\n    float4 _4709;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _689_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4534;\n        bool _4636;\n        if (_4538)\n        {\n            _4636 = _689_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4636 = _4538;\n        }\n        bool run = _4636;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4646 = _689_fa_rpa_tile;\n            }\n            else\n            {\n                _4646 = _689_fa_rpb_tile;\n            }\n            origin = _4646.xy;\n            res = _4646.z;\n            wgt = _4646.w;\n            run = _4646.w > 0.0f;\n            if (t == 1)\n            {\n                _4667 = _689_fa_rpa_pos;\n            }\n            else\n            {\n                _4667 = _689_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4681 = _689_fa_rpa_bx;\n            }\n            else\n            {\n                _4681 = _689_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4695 = _689_fa_rpa_by;\n            }\n            else\n            {\n                _4695 = _689_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4709 = _689_fa_rpa_bz;\n            }\n            else\n            {\n                _4709 = _689_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4667;\n                float4 param_2 = _4681;\n                float4 param_3 = _4695;\n                float4 param_4 = _4709;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5478 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5478, _5478) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5478), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5506;\n            if (L.aniso >= 0.0f)\n            {\n                _5506 = L.b;\n            }\n            else\n            {\n                _5506 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5506, v), _5506), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5537 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5537.x) + (L.f90.xxx * _5537.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5607 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5607.x) + _5607.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_689_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_689_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6457 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6461 = fa_xm_origin(param_1);\n    float2 _6467 = (uv * _6457) - 0.5f.xx;\n    float2 _6470 = frac(_6467);\n    float2 _6473 = floor(_6467);\n    float2 param_2 = _6457;\n    float2 param_3 = _6461;\n    float2 param_4 = _6473;\n    float2 param_5 = _6457;\n    float2 param_6 = _6461;\n    float2 param_7 = _6473 + float2(1.0f, 0.0f);\n    float2 param_8 = _6457;\n    float2 param_9 = _6461;\n    float2 param_10 = _6473 + float2(0.0f, 1.0f);\n    float2 param_11 = _6457;\n    float2 param_12 = _6461;\n    float2 param_13 = _6473 + 1.0f.xx;\n    float3 _6515 = _6470.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6515), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6515), _6470.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6534 = max(_689_fa_tr_b.w - 1.0f, 0.0f);\n    float _6538 = clamp(lod, 0.0f, _6534);\n    int _6542 = int(floor(_6538));\n    int param = _6542;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6552 = float(_6542);\n    float _6553 = _6538 - _6552;\n    bool _6555 = _6553 > 0.001000000047497451305389404296875f;\n    bool _6562;\n    if (_6555)\n    {\n        _6562 = _6552 < _6534;\n    }\n    else\n    {\n        _6562 = _6555;\n    }\n    if (_6562)\n    {\n        int param_2 = _6542 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6553.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6588 = fa_env_brdf(param, param_1);\n    float3 _6612 = ((1.0f.xxx - clamp((f0 * _6588.x) + (f90.xxx * _6588.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6612;\n    float _6618 = max(s.thickness, 0.0f);\n    bool _6623 = _6618 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6623)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6618);\n    }\n    bool _6648 = _689_fa_tr_a.w > 1.5f;\n    bool _6654;\n    if (_6648)\n    {\n        _6654 = _689_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6654 = _6648;\n    }\n    bool _6661;\n    if (!_6654)\n    {\n        _6661 = _689_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6661 = _6654;\n    }\n    if (_6661)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6676 = float4(fa_world_pos, 1.0f);\n    float _6681 = dot(_689_fa_ct_vpw, _6676);\n    float2 uv0 = 0.5f.xx;\n    if (_6681 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6699 = float2(dot(_689_fa_ct_vpx, _6676), dot(_689_fa_ct_vpy, _6676)) / _6681.xx;\n        float _6707;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _6707 = (_6699.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6707 = 0.5f - (_6699.y * 0.5f);\n        }\n        uv0 = float2((_6699.x * 0.5f) + 0.5f, _6707);\n    }\n    if (_689_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6728 = fa_xm_size(param_2);\n        float2 _6736 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6728);\n        if (fa_screen_tex.Load(int3(int2(_6736), 0)).w > 0.5f)\n        {\n            int _6756 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6779 = abs(dx) > _6756;\n                    bool _6787;\n                    if (!_6779)\n                    {\n                        _6787 = abs(dy) > _6756;\n                    }\n                    else\n                    {\n                        _6787 = _6779;\n                    }\n                    if (_6787)\n                    {\n                        continue;\n                    }\n                    float4 _6808 = fa_screen_tex.Load(int3(int2(clamp(_6736 + float2(float(dx), float(dy)), 0.0f.xx, _6728 - 1.0f.xx)), 0));\n                    if (_6808.w > 0.5f)\n                    {\n                        acc += _6808.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6612 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6623)\n    {\n        float4 _6856 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6618), 1.0f);\n        float _6861 = dot(_689_fa_ct_vpw, _6856);\n        uv = 0.5f.xx;\n        if (_6861 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6878 = float2(dot(_689_fa_ct_vpx, _6856), dot(_689_fa_ct_vpy, _6856)) / _6861.xx;\n            float _6886;\n            if (_689_fa_ct_a.y > 0.5f)\n            {\n                _6886 = (_6878.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6886 = 0.5f - (_6878.y * 0.5f);\n            }\n            uv = float2((_6878.x * 0.5f) + 0.5f, _6886);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_689_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2421_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3380 = int(_2421_fa_shadow_cfg.x + 0.5f);\n    float _3390 = dot(world - _2421_fa_shadow_eye.xyz, _2421_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3395 = _3380 > 0;\n    bool _3404;\n    if (_3395)\n    {\n        int param = _3380 - 1;\n        _3404 = _3390 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3404 = _3395;\n    }\n    if (_3404)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3410 = _3380 > 1;\n        bool _3417;\n        if (_3410)\n        {\n            _3417 = _3390 > _2421_fa_shadow_split.x;\n        }\n        else\n        {\n            _3417 = _3410;\n        }\n        if (_3417)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3423 = _3380 > 2;\n        bool _3430;\n        if (_3423)\n        {\n            _3430 = _3390 > _2421_fa_shadow_split.y;\n        }\n        else\n        {\n            _3430 = _3423;\n        }\n        if (_3430)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3436 = _3380 > 3;\n        bool _3443;\n        if (_3436)\n        {\n            _3443 = _3390 > _2421_fa_shadow_split.z;\n        }\n        else\n        {\n            _3443 = _3436;\n        }\n        if (_3443)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8230 = int2(frag) & int2(3, 3);\n    int _8233 = _8230.x;\n    int _8236 = _8230.y;\n    int _8237 = _8236 & 1;\n    int _8250 = _8236 >> 1;\n    return (float((4 * ((2 * ((_8233 & 1) ^ _8237)) + _8237)) + ((2 * ((_8233 >> 1) ^ _8250)) + _8250)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8273 = _689_fa_retro.z > 0.5f;\n    if (_8273)\n    {\n        float3 param = c;\n        float3 _8278 = fa_linear_to_srgb(param);\n        c = _8278;\n    }\n    float _8283 = exp2(_689_fa_retro.x) - 1.0f;\n    float _8288;\n    if (_689_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8288 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8288 = 0.5f;\n    }\n    c = floor((c * _8283) + _8288.xxx) / _8283.xxx;\n    if (_8273)\n    {\n        float3 param_2 = c;\n        float3 _8314 = fa_srgb_to_linear(param_2);\n        c = _8314;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10921 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10921 = -_10921;\n    }\n    float2 param = fa_uv;\n    float2 _10112 = fa_retro_uv(param);\n    float3 _10122 = normalize(_689_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10934 = { fa_world_pos, _10921, fa_world_tangent, _10112, fa_vertex_color, _10122, gl_FrontFacing };\n    SurfaceInput param_2 = _10934;\n    Surface _10130 = fa_standard_surface(param_2);\n    float3 _10952 = _10130.albedo;\n    float _10953 = _10130.alpha;\n    float3 _10954 = _10130.normal;\n    float _10955 = _10130.metallic;\n    float _10956 = _10130.roughness;\n    float _10957 = _10130.occlusion;\n    float3 _10958 = _10130.emission;\n    float _10959 = _10130.clearcoat;\n    float _10960 = _10130.clearcoat_roughness;\n    float3 _10961 = _10130.sheen_color;\n    float _10962 = _10130.sheen_roughness;\n    float _10963 = _10130.anisotropy;\n    float _10964 = _10130.anisotropy_rotation;\n    float _10965 = _10130.specular;\n    float _10966 = _10130.ior;\n    float3 _10967 = _10130.specular_color;\n    float _10968 = _10130.transmission;\n    float _10969 = _10130.thickness;\n    float3 _10970 = _10130.attenuation_color;\n    float _10971 = _10130.attenuation_distance;\n    float _10972 = _10130.hair;\n    float _10973 = _10130.hair_shift;\n    float _10974 = _10130.hair_secondary_shift;\n    float3 _10975 = _10130.hair_secondary_color;\n    float _10976 = _10130.hair_wrap;\n    float2 _10977 = _10130.hair_flow;\n    SurfaceInput _10942 = { fa_world_pos, _10921, fa_world_tangent, _10112, fa_vertex_color, _10122, gl_FrontFacing };\n    SurfaceInput param_3 = _10942;\n    Surface param_4 = _10130;\n    surface(param_3, param_4);\n    _10952 = param_4.albedo;\n    _10953 = param_4.alpha;\n    _10954 = param_4.normal;\n    _10955 = param_4.metallic;\n    _10956 = param_4.roughness;\n    _10957 = param_4.occlusion;\n    _10958 = param_4.emission;\n    _10959 = param_4.clearcoat;\n    _10960 = param_4.clearcoat_roughness;\n    _10961 = param_4.sheen_color;\n    _10962 = param_4.sheen_roughness;\n    _10963 = param_4.anisotropy;\n    _10964 = param_4.anisotropy_rotation;\n    _10965 = param_4.specular;\n    _10966 = param_4.ior;\n    _10967 = param_4.specular_color;\n    _10968 = param_4.transmission;\n    _10969 = param_4.thickness;\n    _10970 = param_4.attenuation_color;\n    _10971 = param_4.attenuation_distance;\n    _10972 = param_4.hair;\n    _10973 = param_4.hair_shift;\n    _10974 = param_4.hair_secondary_shift;\n    _10975 = param_4.hair_secondary_color;\n    _10976 = param_4.hair_wrap;\n    _10977 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10921;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10952 = param_7;\n    _10954 = param_8;\n    if (_689_fa_emissive.w < 0.5f)\n    {\n        Surface _11083 = { _10952, _10953, _10954, _10955, _10956, _10957, _10958, _10959, _10960, _10961, _10962, _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977 };\n        Surface param_9 = _11083;\n        float3 param_10 = _10921;\n        fa_apply_weather(param_9, param_10);\n        _10952 = param_9.albedo;\n        _10953 = param_9.alpha;\n        _10954 = param_9.normal;\n        _10955 = param_9.metallic;\n        _10956 = param_9.roughness;\n        _10957 = param_9.occlusion;\n        _10958 = param_9.emission;\n        _10959 = param_9.clearcoat;\n        _10960 = param_9.clearcoat_roughness;\n        _10961 = param_9.sheen_color;\n        _10962 = param_9.sheen_roughness;\n        _10963 = param_9.anisotropy;\n        _10964 = param_9.anisotropy_rotation;\n        _10965 = param_9.specular;\n        _10966 = param_9.ior;\n        _10967 = param_9.specular_color;\n        _10968 = param_9.transmission;\n        _10969 = param_9.thickness;\n        _10970 = param_9.attenuation_color;\n        _10971 = param_9.attenuation_distance;\n        _10972 = param_9.hair;\n        _10973 = param_9.hair_shift;\n        _10974 = param_9.hair_secondary_shift;\n        _10975 = param_9.hair_secondary_color;\n        _10976 = param_9.hair_wrap;\n        _10977 = param_9.hair_flow;\n    }\n    float param_11 = _10953;\n    float _10169 = fa_alpha_clip(param_11);\n    _10953 = _10169;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_689_fa_emissive.w > 0.5f)\n    {\n        result = _10952;\n    }\n    else\n    {\n        float3 _10188 = normalize(_10954);\n        float _10195 = clamp(_10955, 0.0f, 1.0f);\n        float _10199 = clamp(_10956, 0.0500000007450580596923828125f, 1.0f);\n        float _10203 = _10199 * _10199;\n        float _10207 = _10203 * _10203;\n        float _10212 = max(dot(_10188, _10122), 9.9999997473787516355514526367188e-05f);\n        float _10218 = 1.0f - _10195;\n        float _10219 = clamp(_10968, 0.0f, 1.0f) * _10218;\n        float3 _10228 = (_10952 * _10218) * (1.0f - _10219);\n        float3 _10235 = lerp(0.039999999105930328369140625f.xxx, _10952, _10195.xxx);\n        float3 f0 = _10235;\n        SurfaceInput _10950 = { fa_world_pos, _10921, fa_world_tangent, _10112, fa_vertex_color, _10122, gl_FrontFacing };\n        SurfaceInput param_12 = _10950;\n        Surface _11136 = { _10952, _10953, _10954, _10955, _10956, _10957, _10958, _10959, _10960, _10961, _10962, _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977 };\n        Surface param_13 = _11136;\n        float3 param_14 = _10188;\n        float3 param_15 = _10122;\n        float param_16 = _10195;\n        float param_17 = _10199;\n        float3 param_18 = _10235;\n        FaLayers _10251 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10188;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10228) * _10957;\n        if (_10251.on)\n        {\n            lit *= _10251.base_scale;\n        }\n        int _10273 = fa_cl_ndir + fa_cl_local;\n        float _10361;\n        for (int ln = 0; ln < _10273; ln++)\n        {\n            int param_20 = ln;\n            int _10286 = fa_cl_light(param_20);\n            int param_21 = _10286;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _10921;\n            bool _10299 = _689_fa_leaf_a.x > 0.0f;\n            bool _10306;\n            if (_10299)\n            {\n                int param_22 = _10286;\n                _10306 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10306 = _10299;\n            }\n            if (_10306)\n            {\n                int param_23 = _10286;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _10921;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10286;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10325 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10332 = dot(_10188, _10325.direction);\n            float _10333 = max(_10332, 0.0f);\n            float _10339 = _10325.attenuation * _10325.shadow;\n            float3 _10344 = normalize(_10325.direction + _10122);\n            float _10349 = max(dot(_10188, _10344), 0.0f);\n            float _10354 = max(dot(_10122, _10344), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10251.on)\n                {\n                    _10361 = _10251.f90;\n                }\n                else\n                {\n                    _10361 = 1.0f;\n                }\n                int param_29 = _10286;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10188;\n                float3 param_32 = _10122;\n                float3 param_33 = _10228;\n                float3 param_34 = f0;\n                float param_35 = _10361;\n                float param_36 = _10199;\n                float param_37 = _10212;\n                float param_38 = _10339;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10251.on)\n                {\n                    FaLayers param_39 = _10251;\n                    float3 param_40 = area;\n                    int param_41 = _10286;\n                    float3 param_42 = _10188;\n                    float3 param_43 = _10122;\n                    float3 param_44 = _10325.direction;\n                    float param_45 = _10212;\n                    float param_46 = _10339;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10251.on)\n                {\n                    FaLayers param_47 = _10251;\n                    float3 param_48 = _10228;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10188;\n                    float3 param_51 = _10122;\n                    float3 param_52 = _10325.direction;\n                    float3 param_53 = _10344;\n                    float param_54 = _10333;\n                    float param_55 = _10212;\n                    float param_56 = _10349;\n                    float param_57 = _10354;\n                    float param_58 = _10203;\n                    float param_59 = _10207;\n                    int param_60 = _10286;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10339));\n                }\n                else\n                {\n                    float _10463 = ((_10349 * _10349) * (_10207 - 1.0f)) + 1.0f;\n                    int param_61 = _10286;\n                    lit += (((_10228 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10354, 5.0f))) * (((_10207 / ((3.1415927410125732421875f * _10463) * _10463)) * (0.5f / max(lerp((2.0f * _10333) * _10212, _10333 + _10212, _10203), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10333))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10333 * _10339));\n                }\n            }\n            if (_10299 && (!fa_light_is_area))\n            {\n                float _10531 = clamp(-_10332, 0.0f, 1.0f);\n                if (_10531 > 0.0f)\n                {\n                    int param_62 = _10286;\n                    lit += (((_10228 * _689_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10339 * _10531) * pow(clamp(dot(_10122, -_10325.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _689_fa_leaf_a.y)) * _689_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_63 = _10251;\n        float3 param_64 = _10188;\n        float3 param_65 = _10122;\n        float3 param_66 = f0;\n        float param_67 = _10199;\n        float param_68 = _10957;\n        lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n        if (_10219 > 0.0f)\n        {\n            float _10592;\n            if (_10251.on)\n            {\n                _10592 = _10251.f90;\n            }\n            else\n            {\n                _10592 = 1.0f;\n            }\n            float _10600;\n            if (_10251.on)\n            {\n                _10600 = _10251.base_scale;\n            }\n            else\n            {\n                _10600 = 1.0f;\n            }\n            Surface _11163 = { _10952, _10953, _10954, _10955, _10956, _10957, _10958, _10959, _10960, _10961, _10962, _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977 };\n            Surface param_69 = _11163;\n            float3 param_70 = _10188;\n            float3 param_71 = _10122;\n            float param_72 = _10199;\n            float3 param_73 = f0;\n            float param_74 = _10592;\n            float param_75 = _10600;\n            float param_76 = _10219;\n            float param_77 = fa_tr_blend;\n            float3 _10624 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n            fa_tr_blend = param_77;\n            lit += _10624;\n        }\n        result = lit;\n    }\n    float3 _10631 = result;\n    float3 _10632 = _10631 + _10958;\n    result = _10632;\n    float3 param_78 = _10632;\n    float3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _10641 = _689_fa_fog.w > 0.0f;\n    bool _10648;\n    if (!_10641)\n    {\n        _10648 = _689_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10648 = _10641;\n    }\n    if (_10648)\n    {\n        float3 _10657 = fa_world_pos - _689_fa_camera_pos.xyz;\n        float _10663 = dot(_10657, _689_fa_fog_c.xyz);\n        bool _10667 = _689_fa_fog_c.w > 0.5f;\n        float _10668;\n        if (_10667)\n        {\n            _10668 = _10663;\n        }\n        else\n        {\n            _10668 = length(_10657);\n        }\n        float _10680 = _10668 - _689_fa_fog_b.x;\n        if (_10680 > 0.0f)\n        {\n            float _10689 = _689_fa_fog.w * _10680;\n            float tau = _10689 * _10689;\n            if (_689_fa_fog_b.y > 0.0f)\n            {\n                float _10705;\n                if (_10667)\n                {\n                    _10705 = fa_world_pos.y - (_689_fa_fog_c.y * _10663);\n                }\n                else\n                {\n                    _10705 = _689_fa_camera_pos.y;\n                }\n                float _10726 = lerp(_10705, fa_world_pos.y, clamp(_689_fa_fog_b.x / _10668, 0.0f, 1.0f));\n                float _10730 = fa_world_pos.y - _10726;\n                float _10735 = _10726 - _689_fa_fog_b.z;\n                float _10740 = fa_world_pos.y - _689_fa_fog_b.z;\n                bool _10743 = _10735 <= 0.0f;\n                bool _10744 = !_10743;\n                bool _10750;\n                if (_10744)\n                {\n                    _10750 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10750 = _10743;\n                }\n                float _10751;\n                if (_10750)\n                {\n                    _10751 = _689_fa_fog_b.y;\n                }\n                else\n                {\n                    _10751 = _689_fa_fog_b.y * exp(-min(_689_fa_fog_b.w * _10735, 80.0f));\n                }\n                bool _10778;\n                if (_10744)\n                {\n                    _10778 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10778 = _10743;\n                }\n                float _10779;\n                if (_10778)\n                {\n                    _10779 = _689_fa_fog_b.y * _10735;\n                }\n                else\n                {\n                    _10779 = (_689_fa_fog_b.y * (1.0f - exp(-min(_689_fa_fog_b.w * _10735, 80.0f)))) / _689_fa_fog_b.w;\n                }\n                bool _10804 = _10740 <= 0.0f;\n                bool _10811;\n                if (!_10804)\n                {\n                    _10811 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10811 = _10804;\n                }\n                float _10812;\n                if (_10811)\n                {\n                    _10812 = _689_fa_fog_b.y * _10740;\n                }\n                else\n                {\n                    _10812 = (_689_fa_fog_b.y * (1.0f - exp(-min(_689_fa_fog_b.w * _10740, 80.0f)))) / _689_fa_fog_b.w;\n                }\n                float _10839;\n                if (abs(_10730) < 0.001000000047497451305389404296875f)\n                {\n                    _10839 = _10751;\n                }\n                else\n                {\n                    _10839 = (_10812 - _10779) / _10730;\n                }\n                tau += (_10680 * max(_10839, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_689_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10668 - _689_fa_retro_b.x) / max(_689_fa_retro_b.y - _689_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _689_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10892 = 1.0f - fa_tr_blend;\n        result /= _10892.xxx;\n        _10953 *= _10892;\n    }\n    if (_689_fa_retro.x > 0.0f)\n    {\n        float3 param_80 = result;\n        float3 _10909 = fa_retro_depth(param_80);\n        result = _10909;\n    }\n    fa_frag_color = float4(result, _10953);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_689",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2421",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8152",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _335_fa_skin_info : packoffset(c0);\n    float4 _335_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(_335_fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexIndex >= _367)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexIndex) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _729 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _729;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _97 = _89_fa_retro.x > 0.0f;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    float4 _601 = mul(float4(_736, 1.0f), _89_fa_view_proj);\n    float4 clip = _601;\n    float4 param_6 = _601;\n    float4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_689",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2421",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8152",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _79_fa_view_proj : packoffset(c0);\n    row_major float4x4 _79_fa_light_vp : packoffset(c4);\n    float4 _79_fa_uv_scale : packoffset(c8);\n    float4 _79_fa_time : packoffset(c9);\n    float4 _79_fa_lm_so : packoffset(c10);\n    float4 _79_fa_retro : packoffset(c11);\n    float4 _79_fa_weather : packoffset(c12);\n    float4 _79_fa_weather2 : packoffset(c13);\n    float4 _79_fa_wind_a : packoffset(c14);\n    float4 _79_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _346_fa_skin_info : packoffset(c0);\n    float4 _346_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_346_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _359 = int(_346_fa_skin_layout.x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = asfloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0f) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0f)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0f))\n        {\n            float4 _492 = total.xxxx;\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _716 = { mul(float4(position, 1.0f), model).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * _79_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _716;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _86 = _79_fa_retro.x > 0.0f;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0f;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        float2 _107 = float2(_79_fa_retro.x * _79_fa_retro.y, _79_fa_retro.x) * 0.5f;\n        float4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        float2 _123 = (floor(((_108.xy / _111.xx) * _107) + 0.5f.xx) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _135;\n    if (_79_fa_retro.z > 0.5f)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    float4 _593 = mul(float4(_723, 1.0f), _79_fa_view_proj);\n    float4 clip = _593;\n    float4 param_6 = _593;\n    float4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    float2 param_7 = _566.uv;\n    float4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _678 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_678, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_689",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2421",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8152",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n    float4 _105_fa_weather : packoffset(c12);\n    float4 _105_fa_weather2 : packoffset(c13);\n    float4 _105_fa_wind_a : packoffset(c14);\n    float4 _105_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _372_fa_skin_info : packoffset(c0);\n    float4 _372_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(_372_fa_skin_info.y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    float4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexIndex >= _626)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        float4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexIndex) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _760 = tangent;\n    float3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(_372_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_635 & 2) != 0)\n        {\n            float4 _792 = tangent;\n            float4 _794 = tangent;\n            float4 _799 = tangent;\n            float3 _801 = _799.xyz * rsqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_372_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _385 = int(_372_fa_skin_layout.x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = asfloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0f) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0f)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0f))\n        {\n            float4 _518 = total.xxxx;\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _998 = { mul(float4(position, 1.0f), model).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _998;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _112 = _105_fa_retro.x > 0.0f;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0f;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / _137.xx) * _133) + 0.5f.xx) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _161;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    float4 _860 = mul(float4(_1005, 1.0f), _105_fa_view_proj);\n    float4 clip = _860;\n    float4 param_6 = _860;\n    float4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    float2 param_7 = _833.uv;\n    float4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_965, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_689",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2421",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8152",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n    float4 _75_fa_wind_a : packoffset(c14);\n    float4 _75_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _608 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _608;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _615 = _362.world_pos;\n    float4 _373 = float4(_615, 1.0f);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = mul(_373, _75_fa_view_proj);\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_615 + mul(_462, fa_prev_model()).xyz) - mul(_462, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _162_fa_camera_pos : packoffset(c0);\n    float4 _162_fa_ambient : packoffset(c1);\n    float4 _162_fa_base_color : packoffset(c2);\n    float4 _162_fa_emissive : packoffset(c3);\n    float4 _162_fa_model_emissive : packoffset(c4);\n    float4 _162_fa_pbr : packoffset(c5);\n    float4 _162_fa_maps : packoffset(c6);\n    float4 _162_fa_fog : packoffset(c7);\n    float4 _162_fa_fog_b : packoffset(c8);\n    float4 _162_fa_fog_c : packoffset(c9);\n    float4 _162_fa_counts : packoffset(c10);\n    float4 _162_fa_env_sky : packoffset(c11);\n    float4 _162_fa_env_horizon : packoffset(c12);\n    float4 _162_fa_time : packoffset(c13);\n    float4 _162_fa_cl_vpx : packoffset(c14);\n    float4 _162_fa_cl_vpy : packoffset(c15);\n    float4 _162_fa_cl_vpw : packoffset(c16);\n    float4 _162_fa_cl_fwd : packoffset(c17);\n    float4 _162_fa_cl_grid : packoffset(c18);\n    float4 _162_fa_cl_info : packoffset(c19);\n    float4 _162_fa_layers_a : packoffset(c20);\n    float4 _162_fa_layers_b : packoffset(c21);\n    float4 _162_fa_layers_c : packoffset(c22);\n    float4 _162_fa_layers_d : packoffset(c23);\n    float4 _162_fa_ct_a : packoffset(c24);\n    float4 _162_fa_ct_b : packoffset(c25);\n    float4 _162_fa_ct_vpx : packoffset(c26);\n    float4 _162_fa_ct_vpy : packoffset(c27);\n    float4 _162_fa_ct_vpw : packoffset(c28);\n    float4 _162_fa_ct_fwd : packoffset(c29);\n    float4 _162_fa_tr_a : packoffset(c30);\n    float4 _162_fa_tr_b : packoffset(c31);\n    float4 _162_fa_probe_sh[9] : packoffset(c32);\n    float4 _162_fa_atlas : packoffset(c41);\n    float4 _162_fa_rpa_tile : packoffset(c42);\n    float4 _162_fa_rpa_pos : packoffset(c43);\n    float4 _162_fa_rpa_bx : packoffset(c44);\n    float4 _162_fa_rpa_by : packoffset(c45);\n    float4 _162_fa_rpa_bz : packoffset(c46);\n    float4 _162_fa_rpb_tile : packoffset(c47);\n    float4 _162_fa_rpb_pos : packoffset(c48);\n    float4 _162_fa_rpb_bx : packoffset(c49);\n    float4 _162_fa_rpb_by : packoffset(c50);\n    float4 _162_fa_rpb_bz : packoffset(c51);\n    float4 _162_fa_gi : packoffset(c52);\n    float4 _162_fa_gi_px : packoffset(c53);\n    float4 _162_fa_retro : packoffset(c54);\n    float4 _162_fa_retro_b : packoffset(c55);\n    float4 _162_fa_layers_e : packoffset(c56);\n    float4 _162_fa_layers_f : packoffset(c57);\n    float4 _162_fa_leaf_a : packoffset(c58);\n    float4 _162_fa_leaf_b : packoffset(c59);\n    float4 _162_fa_weather : packoffset(c60);\n    float4 _162_fa_weather2 : packoffset(c61);\n    float4 _162_fa_weather3 : packoffset(c62);\n    float4 _162_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _193_alphaCutoff : packoffset(c0);\n    float _193_fa_pad0 : packoffset(c0.y);\n    float _193_fa_pad1 : packoffset(c0.z);\n    float _193_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _270;\n    if (_162_fa_retro_b.z > 0.5f)\n    {\n        _270 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _270 = uv;\n    }\n    return _270;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _253 = fa_linear_to_srgb(param);\n        c = _253;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _262 = fa_srgb_to_linear(param_1);\n            c = _262;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _100 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _128 = normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _131;\n    if (i.front_facing)\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param = _162_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _321 = fa_tex_fix(param_2, param_3);\n    float4 _1018 = base_t;\n    _1018.x = _321.x;\n    _1018.y = _321.y;\n    _1018.z = _321.z;\n    base_t = _1018;\n    float4 _337 = (_1018 * _162_fa_base_color) * i.vertex_color;\n    float3 _961 = i.world_normal;\n    float2 _984 = 0.0f.xx;\n    if (_162_fa_maps.z > 0.5f)\n    {\n        float param_4 = _162_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _375 = fa_tex_fix(param_6, param_7);\n        float3 m = (_375 * 2.0f) - 1.0f.xxx;\n        bool _383 = _162_fa_layers_f.w > 0.5f;\n        bool _390;\n        if (_383)\n        {\n            _390 = _162_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _390 = _383;\n        }\n        if (_390)\n        {\n            _984 = m.xy;\n        }\n        else\n        {\n            float3 _399 = m;\n            float2 _401 = _399.xy * _162_fa_maps.x;\n            float3 _1026 = _399;\n            _1026.x = _401.x;\n            _1026.y = _401.y;\n            m = _1026;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1026;\n            _961 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_10 = _162_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _432 = fa_tex_fix(param_12, param_13);\n    float4 _1029 = mrt;\n    _1029.x = _432.x;\n    _1029.y = _432.y;\n    _1029.z = _432.z;\n    mrt = _1029;\n    float4 _464 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_14 = _162_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _464.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _476 = fa_tex_fix(param_16, param_17);\n    float param_18 = _162_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _508 = fa_tex_fix(param_20, param_21);\n    float _966 = _162_fa_layers_a.x;\n    float _967 = _162_fa_layers_a.y;\n    float _970 = _162_fa_layers_a.z;\n    float _969 = _162_fa_layers_b.w;\n    float _972 = _162_fa_layers_c.x;\n    if (_162_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_162_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _966 *= _476.y;\n            _967 *= _476.z;\n            _969 *= _464.w;\n        }\n        if (_162_fa_layers_c.z > 1.5f)\n        {\n            _970 *= mrt.x;\n            _972 *= mrt.w;\n        }\n    }\n    Surface _1011 = { _337.xyz, _337.w, _961, clamp(_162_fa_pbr.x * _432.z, 0.0f, 1.0f), clamp(_162_fa_pbr.y * _432.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_162_fa_maps.y * (_476.x - 1.0f)), _162_fa_emissive.xyz + (_162_fa_model_emissive.xyz * _508), _966, _967, _162_fa_layers_b.xyz, _969, _970, _162_fa_layers_a.w, _972, _162_fa_layers_c.y, _162_fa_layers_d.xyz, _162_fa_tr_a.x, _162_fa_tr_a.y, _162_fa_tr_b.xyz, _162_fa_tr_a.z, _162_fa_layers_e.x, _162_fa_layers_e.y, _162_fa_layers_e.z, _162_fa_layers_f.xyz, _162_fa_layers_e.w, _984 };\n    return _1011;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _193_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_162_fa_gi.w != 0.0f)\n    {\n        float _172 = fa_dither_noise();\n        bool _175;\n        if (_162_fa_gi.w > 0.0f)\n        {\n            _175 = _172 >= _162_fa_gi.w;\n        }\n        else\n        {\n            _175 = _172 < (-_162_fa_gi.w);\n        }\n        if (_175)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _832 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _832 = -_832;\n    }\n    float2 param = fa_uv;\n    float2 _678 = fa_retro_uv(param);\n    float3 _688 = normalize(_162_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _845 = { fa_world_pos, _832, fa_world_tangent, _678, fa_vertex_color, _688, gl_FrontFacing };\n    SurfaceInput param_1 = _845;\n    Surface _693 = fa_standard_surface(param_1);\n    float3 _856 = _693.normal;\n    SurfaceInput _853 = { fa_world_pos, _832, fa_world_tangent, _678, fa_vertex_color, _688, gl_FrontFacing };\n    SurfaceInput param_2 = _853;\n    Surface param_3 = _693;\n    surface(param_2, param_3);\n    _856 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _703 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _709 = normalize(_856);\n    float3 _724 = normalize(float3(dot(fa_pre_r0, _709), dot(fa_pre_r1, _709), dot(fa_pre_r2, _709)));\n    float _736 = _724.z;\n    float2 e = _724.xy / ((abs(_724.x) + abs(_724.y)) + abs(_736)).xx;\n    if (_736 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _779 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _786;\n    if (_779)\n    {\n        _786 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _786 = _779;\n    }\n    if (_786)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_193",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _112_fa_view_proj : packoffset(c0);\n    row_major float4x4 _112_fa_light_vp : packoffset(c4);\n    float4 _112_fa_uv_scale : packoffset(c8);\n    float4 _112_fa_time : packoffset(c9);\n    float4 _112_fa_lm_so : packoffset(c10);\n    float4 _112_fa_retro : packoffset(c11);\n    float4 _112_fa_weather : packoffset(c12);\n    float4 _112_fa_weather2 : packoffset(c13);\n    float4 _112_fa_wind_a : packoffset(c14);\n    float4 _112_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _361_fa_skin_info : packoffset(c0);\n    float4 _361_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _797_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _797_fa_vel_prev_vp : packoffset(c4);\n    float4 _797_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(_361_fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexIndex >= _393)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexIndex) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _112_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1084 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1084;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _119 = _112_fa_retro.x > 0.0f;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0f;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112_fa_retro.x * _112_fa_retro.y, _112_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_112_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexIndex >= _604)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexIndex) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _688 = int(_361_fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1091 = _816.world_pos;\n    float4 _827 = float4(_1091, 1.0f);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = mul(_827, _112_fa_view_proj);\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_827, _112_fa_light_vp).z;\n    fa_pre_r0 = float3(_112_fa_light_vp[0].x, _112_fa_light_vp[1].x, _112_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112_fa_light_vp[0].y, _112_fa_light_vp[1].y, _112_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112_fa_light_vp[0].z, _112_fa_light_vp[1].z, _112_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_827, _797_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1091 + mul(_915, fa_prev_model()).xyz) - mul(_915, model).xyz, 1.0f), _797_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_193",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _105_fa_view_proj : packoffset(c0);\n    row_major float4x4 _105_fa_light_vp : packoffset(c4);\n    float4 _105_fa_uv_scale : packoffset(c8);\n    float4 _105_fa_time : packoffset(c9);\n    float4 _105_fa_lm_so : packoffset(c10);\n    float4 _105_fa_retro : packoffset(c11);\n    float4 _105_fa_weather : packoffset(c12);\n    float4 _105_fa_weather2 : packoffset(c13);\n    float4 _105_fa_wind_a : packoffset(c14);\n    float4 _105_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _375_fa_skin_info : packoffset(c0);\n    float4 _375_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _855_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _855_fa_vel_prev_vp : packoffset(c4);\n    float4 _855_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_375_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _387 = int(_375_fa_skin_layout.x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = asfloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0f) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0f)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0f))\n        {\n            float4 _520 = total.xxxx;\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _105_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1146 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _105_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1146;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _111 = _105_fa_retro.x > 0.0f;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0f;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _132 = float2(_105_fa_retro.x * _105_fa_retro.y, _105_fa_retro.x) * 0.5f;\n        float4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        float2 _148 = (floor(((_133.xy / _136.xx) * _132) + 0.5f.xx) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _160;\n    if (_105_fa_retro.z > 0.5f)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_375_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _605 = int(_375_fa_skin_layout.x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = asfloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0f) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0f)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0f))\n        {\n            float4 _737 = total.xxxx;\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1045, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = _855_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1153 = _874.world_pos;\n    float4 _885 = float4(_1153, 1.0f);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    float4 _904 = mul(_885, _105_fa_view_proj);\n    float4 clip = _904;\n    float4 param_6 = _904;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _874.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_885, _105_fa_light_vp).z;\n    fa_pre_r0 = float3(_105_fa_light_vp[0].x, _105_fa_light_vp[1].x, _105_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105_fa_light_vp[0].y, _105_fa_light_vp[1].y, _105_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105_fa_light_vp[0].z, _105_fa_light_vp[1].z, _105_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_859)\n    {\n        float4 _974 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_885, _855_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1153 + mul(_974, fa_prev_model()).xyz) - mul(_974, model).xyz, 1.0f), _855_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1105, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_193",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _136_fa_view_proj : packoffset(c0);\n    row_major float4x4 _136_fa_light_vp : packoffset(c4);\n    float4 _136_fa_uv_scale : packoffset(c8);\n    float4 _136_fa_time : packoffset(c9);\n    float4 _136_fa_lm_so : packoffset(c10);\n    float4 _136_fa_retro : packoffset(c11);\n    float4 _136_fa_weather : packoffset(c12);\n    float4 _136_fa_weather2 : packoffset(c13);\n    float4 _136_fa_wind_a : packoffset(c14);\n    float4 _136_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _406_fa_skin_info : packoffset(c0);\n    float4 _406_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1275_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1275_fa_vel_prev_vp : packoffset(c4);\n    float4 _1275_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(_406_fa_skin_info.y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    float4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexIndex >= _876)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        float4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexIndex) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1010 = tangent;\n    float3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(_406_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_885 & 2) != 0)\n        {\n            float4 _1042 = tangent;\n            float4 _1044 = tangent;\n            float4 _1049 = tangent;\n            float3 _1051 = _1049.xyz * rsqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_406_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_406_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _136_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1583 = { mul(float4(position, 1.0f), model).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _136_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1583;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _142 = _136_fa_retro.x > 0.0f;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0f;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        float2 _163 = float2(_136_fa_retro.x * _136_fa_retro.y, _136_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_136_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_406_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _636 = int(_406_fa_skin_layout.x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = asfloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0f) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0f)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0f))\n        {\n            float4 _768 = total.xxxx;\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexIndex >= _1087)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexIndex) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1171 = int(_406_fa_skin_info.z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1464, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = _1275_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1590 = _1294.world_pos;\n    float4 _1305 = float4(_1590, 1.0f);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    float4 _1324 = mul(_1305, _136_fa_view_proj);\n    float4 clip = _1324;\n    float4 param_6 = _1324;\n    float4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    float2 param_7 = _1294.uv;\n    float4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1305, _136_fa_light_vp).z;\n    fa_pre_r0 = float3(_136_fa_light_vp[0].x, _136_fa_light_vp[1].x, _136_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_136_fa_light_vp[0].y, _136_fa_light_vp[1].y, _136_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_136_fa_light_vp[0].z, _136_fa_light_vp[1].z, _136_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1279)\n    {\n        float4 _1393 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1305, _1275_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1590 + mul(_1393, fa_prev_model()).xyz) - mul(_1393, model).xyz, 1.0f), _1275_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1546, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_193",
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
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _324 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _324;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_307, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _216_fa_camera_pos : packoffset(c0);\n    float4 _216_fa_ambient : packoffset(c1);\n    float4 _216_fa_base_color : packoffset(c2);\n    float4 _216_fa_emissive : packoffset(c3);\n    float4 _216_fa_model_emissive : packoffset(c4);\n    float4 _216_fa_pbr : packoffset(c5);\n    float4 _216_fa_maps : packoffset(c6);\n    float4 _216_fa_fog : packoffset(c7);\n    float4 _216_fa_fog_b : packoffset(c8);\n    float4 _216_fa_fog_c : packoffset(c9);\n    float4 _216_fa_counts : packoffset(c10);\n    float4 _216_fa_env_sky : packoffset(c11);\n    float4 _216_fa_env_horizon : packoffset(c12);\n    float4 _216_fa_time : packoffset(c13);\n    float4 _216_fa_cl_vpx : packoffset(c14);\n    float4 _216_fa_cl_vpy : packoffset(c15);\n    float4 _216_fa_cl_vpw : packoffset(c16);\n    float4 _216_fa_cl_fwd : packoffset(c17);\n    float4 _216_fa_cl_grid : packoffset(c18);\n    float4 _216_fa_cl_info : packoffset(c19);\n    float4 _216_fa_layers_a : packoffset(c20);\n    float4 _216_fa_layers_b : packoffset(c21);\n    float4 _216_fa_layers_c : packoffset(c22);\n    float4 _216_fa_layers_d : packoffset(c23);\n    float4 _216_fa_ct_a : packoffset(c24);\n    float4 _216_fa_ct_b : packoffset(c25);\n    float4 _216_fa_ct_vpx : packoffset(c26);\n    float4 _216_fa_ct_vpy : packoffset(c27);\n    float4 _216_fa_ct_vpw : packoffset(c28);\n    float4 _216_fa_ct_fwd : packoffset(c29);\n    float4 _216_fa_tr_a : packoffset(c30);\n    float4 _216_fa_tr_b : packoffset(c31);\n    float4 _216_fa_probe_sh[9] : packoffset(c32);\n    float4 _216_fa_atlas : packoffset(c41);\n    float4 _216_fa_rpa_tile : packoffset(c42);\n    float4 _216_fa_rpa_pos : packoffset(c43);\n    float4 _216_fa_rpa_bx : packoffset(c44);\n    float4 _216_fa_rpa_by : packoffset(c45);\n    float4 _216_fa_rpa_bz : packoffset(c46);\n    float4 _216_fa_rpb_tile : packoffset(c47);\n    float4 _216_fa_rpb_pos : packoffset(c48);\n    float4 _216_fa_rpb_bx : packoffset(c49);\n    float4 _216_fa_rpb_by : packoffset(c50);\n    float4 _216_fa_rpb_bz : packoffset(c51);\n    float4 _216_fa_gi : packoffset(c52);\n    float4 _216_fa_gi_px : packoffset(c53);\n    float4 _216_fa_retro : packoffset(c54);\n    float4 _216_fa_retro_b : packoffset(c55);\n    float4 _216_fa_layers_e : packoffset(c56);\n    float4 _216_fa_layers_f : packoffset(c57);\n    float4 _216_fa_leaf_a : packoffset(c58);\n    float4 _216_fa_leaf_b : packoffset(c59);\n    float4 _216_fa_weather : packoffset(c60);\n    float4 _216_fa_weather2 : packoffset(c61);\n    float4 _216_fa_weather3 : packoffset(c62);\n    float4 _216_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _605_alphaCutoff : packoffset(c0);\n    float _605_fa_pad0 : packoffset(c0.y);\n    float _605_fa_pad1 : packoffset(c0.z);\n    float _605_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _174 = fa_linear_to_srgb(param);\n        c = _174;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _183 = fa_srgb_to_linear(param_1);\n            c = _183;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _59;\n    if (i.front_facing)\n    {\n        _59 = i.world_normal;\n    }\n    else\n    {\n        _59 = -i.world_normal;\n    }\n    float3 _84 = normalize(i.world_tangent.xyz - (_59 * dot(_59, i.world_tangent.xyz)));\n    float3 _112 = normalize(((_84 * m.x) + ((cross(_59, _84) * i.world_tangent.w) * m.y)) + (_59 * m.z));\n    float3 _115;\n    if (i.front_facing)\n    {\n        _115 = _112;\n    }\n    else\n    {\n        _115 = -_112;\n    }\n    return _115;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _216_fa_env_horizon.w);\n    float param = _216_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _232 = fa_tex_fix(param_2, param_3);\n    float4 _808 = base_t;\n    _808.x = _232.x;\n    _808.y = _232.y;\n    _808.z = _232.z;\n    base_t = _808;\n    float4 _248 = (_808 * _216_fa_base_color) * i.vertex_color;\n    float3 _757 = i.world_normal;\n    float2 _780 = 0.0f.xx;\n    if (_216_fa_maps.z > 0.5f)\n    {\n        float param_4 = _216_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _216_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _287 = fa_tex_fix(param_6, param_7);\n        float3 m = (_287 * 2.0f) - 1.0f.xxx;\n        bool _295 = _216_fa_layers_f.w > 0.5f;\n        bool _302;\n        if (_295)\n        {\n            _302 = _216_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _302 = _295;\n        }\n        if (_302)\n        {\n            _780 = m.xy;\n        }\n        else\n        {\n            float3 _311 = m;\n            float2 _313 = _311.xy * _216_fa_maps.x;\n            float3 _816 = _311;\n            _816.x = _313.x;\n            _816.y = _313.y;\n            m = _816;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _816;\n            _757 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _216_fa_env_horizon.w);\n    float param_10 = _216_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _344 = fa_tex_fix(param_12, param_13);\n    float4 _819 = mrt;\n    _819.x = _344.x;\n    _819.y = _344.y;\n    _819.z = _344.z;\n    mrt = _819;\n    float4 _376 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _216_fa_env_horizon.w);\n    float param_14 = _216_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _376.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _388 = fa_tex_fix(param_16, param_17);\n    float param_18 = _216_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _216_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _420 = fa_tex_fix(param_20, param_21);\n    float _762 = _216_fa_layers_a.x;\n    float _763 = _216_fa_layers_a.y;\n    float _766 = _216_fa_layers_a.z;\n    float _765 = _216_fa_layers_b.w;\n    float _768 = _216_fa_layers_c.x;\n    if (_216_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_216_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _762 *= _388.y;\n            _763 *= _388.z;\n            _765 *= _376.w;\n        }\n        if (_216_fa_layers_c.z > 1.5f)\n        {\n            _766 *= mrt.x;\n            _768 *= mrt.w;\n        }\n    }\n    Surface _807 = { _248.xyz, _248.w, _757, clamp(_216_fa_pbr.x * _344.z, 0.0f, 1.0f), clamp(_216_fa_pbr.y * _344.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_216_fa_maps.y * (_388.x - 1.0f)), _216_fa_emissive.xyz + (_216_fa_model_emissive.xyz * _420), _762, _763, _216_fa_layers_b.xyz, _765, _766, _216_fa_layers_a.w, _768, _216_fa_layers_c.y, _216_fa_layers_d.xyz, _216_fa_tr_a.x, _216_fa_tr_a.y, _216_fa_tr_b.xyz, _216_fa_tr_a.z, _216_fa_layers_e.x, _216_fa_layers_e.y, _216_fa_layers_e.z, _216_fa_layers_f.xyz, _216_fa_layers_e.w, _780 };\n    return _807;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _628 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _628 = -_628;\n    }\n    float3 _589 = normalize(_216_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _641 = { fa_world_pos, _628, fa_world_tangent, fa_uv, fa_vertex_color, _589, gl_FrontFacing };\n    SurfaceInput param = _641;\n    SurfaceInput _649 = { fa_world_pos, _628, fa_world_tangent, fa_uv, fa_vertex_color, _589, gl_FrontFacing };\n    SurfaceInput param_1 = _649;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _605_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_605",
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
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _640 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _640;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _623 = _580.world_pos;\n    fa_world_pos = _623;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_623, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_605",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _626 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _626;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _609 = _566.world_pos;\n    fa_world_pos = _609;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mul(float4(_609, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_605",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _909 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _909;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _892 = _849.world_pos;\n    fa_world_pos = _892;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mul(float4(_892, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_605",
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
      "fsFrom": "shadow"
    }
  }
}
