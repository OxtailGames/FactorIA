{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "hlsl5",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _170_speed : packoffset(c0);\n    float _170_fa_pad0 : packoffset(c0.y);\n    float _170_fa_pad1 : packoffset(c0.z);\n    float _170_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _431 = { mul(float4(position, 1.0f), model).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _431;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_62_fa_time.x * _170_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _71 = _62_fa_retro.x > 0.0f;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0f;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / _96.xx) * _92) + 0.5f.xx) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _120;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _435 = _294.uv;\n    VertexData param_6 = _294;\n    vertex(param_6);\n    _435 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _62_fa_view_proj);\n    float4 _327 = fa_retro_snap(param_7);\n    float2 param_8 = _435;\n    float4 param_9 = _327;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _327;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4972[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _700_fa_camera_pos : packoffset(c0);\n    float4 _700_fa_ambient : packoffset(c1);\n    float4 _700_fa_base_color : packoffset(c2);\n    float4 _700_fa_emissive : packoffset(c3);\n    float4 _700_fa_model_emissive : packoffset(c4);\n    float4 _700_fa_pbr : packoffset(c5);\n    float4 _700_fa_maps : packoffset(c6);\n    float4 _700_fa_fog : packoffset(c7);\n    float4 _700_fa_fog_b : packoffset(c8);\n    float4 _700_fa_fog_c : packoffset(c9);\n    float4 _700_fa_counts : packoffset(c10);\n    float4 _700_fa_env_sky : packoffset(c11);\n    float4 _700_fa_env_horizon : packoffset(c12);\n    float4 _700_fa_time : packoffset(c13);\n    float4 _700_fa_cl_vpx : packoffset(c14);\n    float4 _700_fa_cl_vpy : packoffset(c15);\n    float4 _700_fa_cl_vpw : packoffset(c16);\n    float4 _700_fa_cl_fwd : packoffset(c17);\n    float4 _700_fa_cl_grid : packoffset(c18);\n    float4 _700_fa_cl_info : packoffset(c19);\n    float4 _700_fa_layers_a : packoffset(c20);\n    float4 _700_fa_layers_b : packoffset(c21);\n    float4 _700_fa_layers_c : packoffset(c22);\n    float4 _700_fa_layers_d : packoffset(c23);\n    float4 _700_fa_ct_a : packoffset(c24);\n    float4 _700_fa_ct_b : packoffset(c25);\n    float4 _700_fa_ct_vpx : packoffset(c26);\n    float4 _700_fa_ct_vpy : packoffset(c27);\n    float4 _700_fa_ct_vpw : packoffset(c28);\n    float4 _700_fa_ct_fwd : packoffset(c29);\n    float4 _700_fa_tr_a : packoffset(c30);\n    float4 _700_fa_tr_b : packoffset(c31);\n    float4 _700_fa_probe_sh[9] : packoffset(c32);\n    float4 _700_fa_atlas : packoffset(c41);\n    float4 _700_fa_rpa_tile : packoffset(c42);\n    float4 _700_fa_rpa_pos : packoffset(c43);\n    float4 _700_fa_rpa_bx : packoffset(c44);\n    float4 _700_fa_rpa_by : packoffset(c45);\n    float4 _700_fa_rpa_bz : packoffset(c46);\n    float4 _700_fa_rpb_tile : packoffset(c47);\n    float4 _700_fa_rpb_pos : packoffset(c48);\n    float4 _700_fa_rpb_bx : packoffset(c49);\n    float4 _700_fa_rpb_by : packoffset(c50);\n    float4 _700_fa_rpb_bz : packoffset(c51);\n    float4 _700_fa_gi : packoffset(c52);\n    float4 _700_fa_gi_px : packoffset(c53);\n    float4 _700_fa_retro : packoffset(c54);\n    float4 _700_fa_retro_b : packoffset(c55);\n    float4 _700_fa_layers_e : packoffset(c56);\n    float4 _700_fa_layers_f : packoffset(c57);\n    float4 _700_fa_weather : packoffset(c58);\n    float4 _700_fa_weather2 : packoffset(c59);\n    float4 _700_fa_weather3 : packoffset(c60);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2362_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2362_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2362_fa_shadow_info[4] : packoffset(c20);\n    float4 _2362_fa_shadow_split : packoffset(c24);\n    float4 _2362_fa_shadow_cfg : packoffset(c25);\n    float4 _2362_fa_shadow_bias : packoffset(c26);\n    float4 _2362_fa_shadow_eye : packoffset(c27);\n    float4 _2362_fa_shadow_fwd : packoffset(c28);\n    float4 _2362_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8105;\n    if (_700_fa_retro_b.z > 0.5f)\n    {\n        _8105 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8105 = uv;\n    }\n    return _8105;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1638 = _700_fa_cl_info.x < 0.0f;\n    bool _1645;\n    if (!_1638)\n    {\n        _1645 = _700_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1645 = _1638;\n    }\n    bool _1653;\n    if (!_1645)\n    {\n        _1653 = _700_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1653 = _1645;\n    }\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = _700_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    bool _1667;\n    if (!_1660)\n    {\n        _1667 = _700_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1667 = _1660;\n    }\n    if (_1667)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1677 = float4(world_pos, 1.0f);\n    float _1683 = dot(_700_fa_cl_vpw, _1677);\n    if (!(_1683 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1705 = float2(dot(_700_fa_cl_vpx, _1677), dot(_700_fa_cl_vpy, _1677)) / _1683.xx;\n    int _1709 = int(_700_fa_cl_grid.x);\n    int _1713 = int(_700_fa_cl_grid.y);\n    int param = (int(_700_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_700_fa_cl_fwd.xyz, world_pos) + _700_fa_cl_fwd.w, _700_fa_cl_grid.w) / _700_fa_cl_grid.w) * _700_fa_cl_grid.z)), 0, int(_700_fa_cl_info.y) - 1) * _1713) + clamp(int(floor(((_1705.y * 0.5f) + 0.5f) * _700_fa_cl_grid.y)), 0, _1713 - 1)) * _1709)) + clamp(int(floor(((_1705.x * 0.5f) + 0.5f) * _700_fa_cl_grid.x)), 0, _1709 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1789 = fa_cluster_texel(param);\n    return int2(int(_1789.x), int(_1789.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6901 = dot(_700_fa_ct_fwd.xyz, world_pos) + _700_fa_ct_fwd.w;\n    float _6904 = fwidth(_6901);\n    bool _6907 = _700_fa_ct_b.y > 0.5f;\n    bool _6914;\n    if (!_6907)\n    {\n        _6914 = _700_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6914 = _6907;\n    }\n    if (_6914)\n    {\n        fa_rt_slope = min(1.5f * _6904, 0.100000001490116119384765625f * _6901);\n    }\n    fa_cl_ndir = int(_700_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6930 = fa_cluster_lookup(param);\n    fa_cl_slot = _6930.x;\n    fa_cl_local = _6930.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8089 = fa_linear_to_srgb(param);\n        c = _8089;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8097 = fa_srgb_to_linear(param_1);\n            c = _8097;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _583;\n    if (i.front_facing)\n    {\n        _583 = i.world_normal;\n    }\n    else\n    {\n        _583 = -i.world_normal;\n    }\n    float3 _607 = normalize(i.world_tangent.xyz - (_583 * dot(_583, i.world_tangent.xyz)));\n    float3 _634 = normalize(((_607 * m.x) + ((cross(_583, _607) * i.world_tangent.w) * m.y)) + (_583 * m.z));\n    float3 _637;\n    if (i.front_facing)\n    {\n        _637 = _634;\n    }\n    else\n    {\n        _637 = -_634;\n    }\n    return _637;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _700_fa_env_horizon.w);\n    float param = _700_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8237 = fa_tex_fix(param_2, param_3);\n    float4 _11448 = base_t;\n    _11448.x = _8237.x;\n    _11448.y = _8237.y;\n    _11448.z = _8237.z;\n    base_t = _11448;\n    float4 _8251 = (_11448 * _700_fa_base_color) * i.vertex_color;\n    float3 _11175 = i.world_normal;\n    float2 _11198 = 0.0f.xx;\n    if (_700_fa_maps.z > 0.5f)\n    {\n        float param_4 = _700_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _700_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8286 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8286 * 2.0f) - 1.0f.xxx;\n        bool _8293 = _700_fa_layers_f.w > 0.5f;\n        bool _8300;\n        if (_8293)\n        {\n            _8300 = _700_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8300 = _8293;\n        }\n        if (_8300)\n        {\n            _11198 = m.xy;\n        }\n        else\n        {\n            float3 _8309 = m;\n            float2 _8311 = _8309.xy * _700_fa_maps.x;\n            float3 _11456 = _8309;\n            _11456.x = _8311.x;\n            _11456.y = _8311.y;\n            m = _11456;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11456;\n            _11175 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _700_fa_env_horizon.w);\n    float param_10 = _700_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8341 = fa_tex_fix(param_12, param_13);\n    float4 _11459 = mrt;\n    _11459.x = _8341.x;\n    _11459.y = _8341.y;\n    _11459.z = _8341.z;\n    mrt = _11459;\n    float4 _8371 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _700_fa_env_horizon.w);\n    float param_14 = _700_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8371.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8382 = fa_tex_fix(param_16, param_17);\n    float param_18 = _700_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _700_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8414 = fa_tex_fix(param_20, param_21);\n    float _11180 = _700_fa_layers_a.x;\n    float _11181 = _700_fa_layers_a.y;\n    float _11184 = _700_fa_layers_a.z;\n    float _11183 = _700_fa_layers_b.w;\n    float _11186 = _700_fa_layers_c.x;\n    if (_700_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_700_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11180 *= _8382.y;\n            _11181 *= _8382.z;\n            _11183 *= _8371.w;\n        }\n        if (_700_fa_layers_c.z > 1.5f)\n        {\n            _11184 *= mrt.x;\n            _11186 *= mrt.w;\n        }\n    }\n    Surface _11225 = { _8251.xyz, _8251.w, _11175, clamp(_700_fa_pbr.x * _8341.z, 0.0f, 1.0f), clamp(_700_fa_pbr.y * _8341.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_700_fa_maps.y * (_8382.x - 1.0f)), _700_fa_emissive.xyz + (_700_fa_model_emissive.xyz * _8414), _11180, _11181, _700_fa_layers_b.xyz, _11183, _11184, _700_fa_layers_a.w, _11186, _700_fa_layers_c.y, _700_fa_layers_d.xyz, _700_fa_tr_a.x, _700_fa_tr_a.y, _700_fa_tr_b.xyz, _700_fa_tr_a.z, _700_fa_layers_e.x, _700_fa_layers_e.y, _700_fa_layers_e.z, _700_fa_layers_f.xyz, _700_fa_layers_e.w, _11198 };\n    return _11225;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1869 = rect.zw - rect.xy;\n    float2 _1873 = _1869 * atlas;\n    float2 _1877 = ddx * _1873;\n    float2 _1881 = ddy * _1873;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1869), clamp(0.5f * log2(max(max(dot(_1877, _1877), dot(_1881, _1881)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1914 = _700_fa_counts.y < 0.5f;\n    bool _1921;\n    if (!_1914)\n    {\n        _1921 = _700_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1921 = _1914;\n    }\n    if (_1921)\n    {\n        return;\n    }\n    float3 _1927 = ddx(world_pos);\n    float3 _1930 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1934 = fa_cluster_texel(param);\n    int _1938 = int(_1934.w);\n    if (_1938 < 1)\n    {\n        return;\n    }\n    int _1948 = int(_700_fa_counts.y + 0.5f);\n    int param_1 = _1948;\n    float4 _1952 = fa_light_texel(param_1);\n    float2 _1955 = _1952.yz;\n    int _1959 = int(_1952.w);\n    int param_2 = _1948 + 1;\n    float4 _1964 = fa_light_texel(param_2);\n    float _1965 = _1964.x;\n    int _1971 = int(_700_fa_counts.w + 0.5f) - 1;\n    int _1975 = int(_1934.z);\n    float3 _2240;\n    for (int k = 0; k < _1938; k++)\n    {\n        int _1988 = _1975 + k;\n        int param_3 = _1959 + (_1988 >> 2);\n        int _2005 = (_1948 + 2) + (int(fa_light_texel(param_3)[_1988 & 3]) * 7);\n        int param_4 = _2005 + 6;\n        float4 _2010 = fa_light_texel(param_4);\n        if (((int(_2010.w + 0.5f) >> _1971) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2005;\n        float4 _2025 = fa_light_texel(param_5);\n        int param_6 = _2005 + 1;\n        float4 _2030 = fa_light_texel(param_6);\n        int param_7 = _2005 + 2;\n        float4 _2035 = fa_light_texel(param_7);\n        float3 _2038 = _2025.xyz;\n        float _2043 = dot(_2038, world_pos) + _2025.w;\n        float3 _2045 = _2030.xyz;\n        float _2050 = dot(_2045, world_pos) + _2030.w;\n        float3 _2052 = _2035.xyz;\n        float _2057 = dot(_2052, world_pos) + _2035.w;\n        bool _2062 = abs(_2043) > 0.5f;\n        bool _2070;\n        if (!_2062)\n        {\n            _2070 = abs(_2050) > 0.5f;\n        }\n        else\n        {\n            _2070 = _2062;\n        }\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2057) > 0.5f;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        if (_2078)\n        {\n            continue;\n        }\n        float _2093 = clamp(dot(geo_normal, normalize(_2052)) * _2010.z, 0.0f, 1.0f);\n        if (_2093 <= 0.0f)\n        {\n            continue;\n        }\n        float _2113 = (clamp((0.5f - abs(_2057)) * 10.0f, 0.0f, 1.0f) * _2093) * _2010.x;\n        float2 _2121 = float2(_2043 + 0.5f, 0.5f - _2050);\n        float2 _2131 = float2(dot(_2038, _1927), dot(_2045, _1927));\n        float2 _2141 = float2(dot(_2038, _1930), dot(_2045, _1930));\n        int param_8 = _2005 + 5;\n        float4 _2146 = fa_light_texel(param_8);\n        int param_9 = _2005 + 3;\n        float4 _2151 = fa_light_texel(param_9);\n        int param_10 = _2005 + 4;\n        float4 _2156 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2146.xyz;\n        bool _2166 = _2151.z > _2151.x;\n        if (_2166)\n        {\n            float4 param_11 = _2151;\n            float2 param_12 = _2121;\n            float2 param_13 = _1955;\n            float2 param_14 = _2131;\n            float2 param_15 = _2141;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1965 > 0.5f) && (_1965 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2192 = fa_dc_to_linear(param_16);\n                float4 _11275 = tx;\n                _11275.x = _2192.x;\n                _11275.y = _2192.y;\n                _11275.z = _2192.z;\n                tx = _11275;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2113 * tex_a) * _2146.w, 0.0f, 1.0f).xxx);\n        if (_2156.z > _2156.x)\n        {\n            float4 param_17 = _2156;\n            float2 param_18 = _2121;\n            float2 param_19 = _1955;\n            float2 param_20 = _2131;\n            float2 param_21 = _2141;\n            float4 _2236 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1965 > 1.5f)\n            {\n                float3 param_22 = _2236.xyz;\n                float3 _2246 = fa_dc_to_srgb(param_22);\n                _2240 = _2246;\n            }\n            else\n            {\n                _2240 = _2236.xyz;\n            }\n            float3 _2255 = (_2240 * 2.0f) - 1.0f.xxx;\n            float2 _2260 = _2255.xy * _2010.y;\n            float3 _2282 = (normalize(_2038) * _2260.x) + (normalize(_2045) * _2260.y);\n            float3 _2285 = normalize(normal);\n            normal = normalize(lerp(_2285, normalize((_2285 * max(_2255.z, 0.0500000007450580596923828125f)) + (_2282 - (_2285 * dot(_2285, _2282)))), clamp(_2113 * (_2166 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8692 = ix < org.x;\n    bool _8701;\n    if (!_8692)\n    {\n        _8701 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8701 = _8692;\n    }\n    bool _8709;\n    if (!_8701)\n    {\n        _8709 = iz < org.y;\n    }\n    else\n    {\n        _8709 = _8701;\n    }\n    bool _8718;\n    if (!_8709)\n    {\n        _8718 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8718 = _8709;\n    }\n    if (_8718)\n    {\n        return 0.0f;\n    }\n    int _8728 = ((ix & 31) * 32) + (iz & 31);\n    int _8733 = base + (_8728 >> 2);\n    float4 _8744 = fa_light_tex.Load(int3(int2(_8733 & 1023, _8733 >> 10), 0));\n    int _8747 = _8728 & 3;\n    float _8751;\n    if (_8747 == 0)\n    {\n        _8751 = _8744.x;\n    }\n    else\n    {\n        float _8759;\n        if (_8747 == 1)\n        {\n            _8759 = _8744.y;\n        }\n        else\n        {\n            float _8767;\n            if (_8747 == 2)\n            {\n                _8767 = _8744.z;\n            }\n            else\n            {\n                _8767 = _8744.w;\n            }\n            _8759 = _8767;\n        }\n        _8751 = _8759;\n    }\n    return float(y < (_8751 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_700_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8797 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8802 = _8797.xz - 0.5f.xx;\n    float2 _8805 = floor(_8802);\n    float2 _8809 = _8802 - _8805;\n    int _8813 = int(_8805.x);\n    int _8817 = int(_8805.y);\n    int _8821 = int(_700_fa_weather3.x);\n    int2 _8829 = int2(int(_700_fa_weather3.y), int(_700_fa_weather3.z));\n    int param = _8813;\n    int param_1 = _8817;\n    float _8837 = _8797.y;\n    float param_2 = _8837;\n    int param_3 = _8821;\n    int2 param_4 = _8829;\n    int _8845 = _8813 + 1;\n    int param_5 = _8845;\n    int param_6 = _8817;\n    float param_7 = _8837;\n    int param_8 = _8821;\n    int2 param_9 = _8829;\n    int _8859 = _8817 + 1;\n    int param_10 = _8813;\n    int param_11 = _8859;\n    float param_12 = _8837;\n    int param_13 = _8821;\n    int2 param_14 = _8829;\n    int param_15 = _8845;\n    int param_16 = _8859;\n    float param_17 = _8837;\n    int param_18 = _8821;\n    int2 param_19 = _8829;\n    float _8889 = _8809.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8889), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8889), _8809.y));\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8530 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8540 = _8530 + dot(_8530, _8530.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8540.x + _8540.y) * _8540.z);\n}\n\nfloat fa_vnoise(float2 p)\n{\n    float2 _8554 = floor(p);\n    float2 _8557 = frac(p);\n    float2 _8565 = (_8557 * _8557) * (3.0f.xx - (_8557 * 2.0f));\n    float2 param = _8554;\n    float2 param_1 = _8554 + float2(1.0f, 0.0f);\n    float _8574 = _8565.x;\n    float2 param_2 = _8554 + float2(0.0f, 1.0f);\n    float2 param_3 = _8554 + 1.0f.xx;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8574), lerp(fa_hash21(param_2), fa_hash21(param_3), _8574), _8565.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain)\n{\n    float2 _8594 = xz * 3.0f;\n    float2 _8597 = floor(_8594);\n    float2 param = _8597 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8615 = frac(_8594) - 0.5f.xx;\n    float2 param_1 = _8597 + 3.0f.xx;\n    float2 param_2 = _8597 + 29.0f.xx;\n    float2 _8633 = _8615 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8597 + 17.0f.xx;\n    float _8645 = frac((_700_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8648 = length(_8633);\n    float _8653 = _8648 - (_8645 * 0.3499999940395355224609375f);\n    return (_8633 / max(_8648, 9.9999997473787516355514526367188e-05f).xx) * (sin(_8653 * 70.0f) * (((1.0f - _8645) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8653)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8615.x), abs(_8615.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8905 = clamp(_700_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8905;\n    float _8909 = clamp(_700_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8909;\n    float _8913 = clamp(_700_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8913;\n    if (((_8905 <= 0.0f) && (_8909 <= 0.0f)) && (_8913 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8929 = 1.0f - fa_shelter(param);\n    float _8931 = wet;\n    float _8932 = _8931 * _8929;\n    wet = _8932;\n    float _8934 = snow;\n    float _8935 = _8934 * _8929;\n    snow = _8935;\n    float _8937 = pud;\n    float _8938 = _8937 * _8929;\n    pud = _8938;\n    if (((_8932 <= 0.0f) && (_8935 <= 0.0f)) && (_8938 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8953 = s.normal;\n    float _8957 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8953).y);\n    float _8960 = s.metallic;\n    float _8962 = 1.0f - clamp(_8960, 0.0f, 1.0f);\n    float _8966 = 1.0f - _8957;\n    float _8967 = wet * _8966;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8967) * _8962));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8967);\n    float _8990 = (0.300000011920928955078125f * _8967) * _8962;\n    if (_8990 > s.clearcoat)\n    {\n        s.clearcoat = _8990;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9003;\n    if (pud > 0.0f)\n    {\n        _9003 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9003 = 0.0f;\n    }\n    if (_9003 > 0.0f)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625f;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float _9049 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1) * 0.64999997615814208984375f) + (fa_vnoise(param_2) * 0.3499999940395355224609375f))) * _9003) * _8966;\n        if (_9049 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9049.xxx);\n            float _9064 = clamp(_700_fa_weather2.x, 0.0f, 1.0f);\n            if (_9064 > 0.0f)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _9064;\n                float2 _9074 = fa_ripples(param_3, param_4);\n                n += (float3(_9074.x, 0.0f, _9074.y) * _9049);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9049));\n            s.metallic *= (1.0f - _9049);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9049);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9049);\n            s.clearcoat = max(s.clearcoat, _9049);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_700_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8957 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8966;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8957);\n    s.clearcoat *= _8966;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4897 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4905 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4908 = int(_4897);\n    int _4911 = int(_4905);\n    float _4921 = _4905 - float(_4911);\n    int _4976 = (_4908 * 9) + _4911;\n    int _4996 = ((_4908 + 1) * 9) + _4911;\n    return lerp(lerp(_4972[_4976], _4972[_4976 + 1], _4921), lerp(_4972[_4996], _4972[_4996 + 1], _4921), _4897 - float(_4908));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11084 = false;\n    float _11085 = 1.0f;\n    float _11086 = 1.0f;\n    float _11087 = 1.0f;\n    float _11088 = 0.0f;\n    float _11089 = 0.0f;\n    float _11090 = 0.0f;\n    float _11091 = 0.0f;\n    float _11093 = 1.0f;\n    bool _11094 = false;\n    float3 _11095 = 0.0f.xxx;\n    float _11096 = 1.0f;\n    float _11097 = 1.0f;\n    float _11098 = 1.0f;\n    float _11099 = 0.0f;\n    float _11100 = 0.0f;\n    float3 _11101 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11102 = float3(0.0f, 0.0f, 1.0f);\n    float _11103 = 1.0f;\n    float _11104 = 1.0f;\n    bool _11105 = false;\n    float _11106 = 0.0f;\n    float3 _11107 = float3(1.0f, 0.0f, 0.0f);\n    float _11108 = 0.0f;\n    float _11109 = 0.0f;\n    float3 _11110 = 1.0f.xxx;\n    float _11111 = 0.0f;\n    float _5056 = clamp(s.specular, 0.0f, 1.0f);\n    float _5060 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5065 = (_5056 != 1.0f) || (_5060 != 1.5f);\n    bool _5074;\n    if (!_5065)\n    {\n        _5074 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5074 = _5065;\n    }\n    if (_5074)\n    {\n        float _5082 = (_5060 - 1.0f) / (_5060 + 1.0f);\n        f0 = lerp(min((_5082 * _5082).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5056, s.albedo, metallic.xxx);\n        _11085 = lerp(_5056, 1.0f, metallic);\n        _11084 = true;\n    }\n    float _5109 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5109 > 0.0f)\n    {\n        float _5117 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11088 = _5109;\n        _11089 = _5117;\n        float _5124 = _5117 * _5117;\n        _11090 = _5124;\n        _11091 = _5124 * _5124;\n        float _5136 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11093 = _5136;\n        _11086 = 1.0f - (_5109 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5136, 0.0f, 1.0f), 5.0f))));\n        _11084 = true;\n    }\n    float3 _5155 = max(s.sheen_color, 0.0f.xxx);\n    float _5164 = max(_5155.x, max(_5155.y, _5155.z));\n    if (_5164 > 0.0f)\n    {\n        float _5172 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11094 = true;\n        _11095 = _5155;\n        _11096 = _5172;\n        _11097 = _5172 * _5172;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5172;\n        float _5189 = fa_sheen_albedo(param, param_1);\n        _11099 = _5189;\n        _11098 = 1.0f - min(_5164 * _5189, 1.0f);\n        _11084 = true;\n    }\n    _11087 = _11086 * _11098;\n    float _5208 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5208 != 0.0f)\n    {\n        float3 _5223 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5223;\n        if (dot(_5223, _5223) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5235 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5235.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5235.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5235.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5239 = t;\n        float3 _5240 = normalize(_5239);\n        t = _5240;\n        float3 _5265 = normalize((_5240 * cos(s.anisotropy_rotation)) + ((cross(n, _5240) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11101 = _5265;\n        _11102 = cross(n, _5265);\n        float _5275 = roughness * roughness;\n        float _5281 = lerp(_5275, 1.0f, _5208 * _5208);\n        bool _5283 = _5208 > 0.0f;\n        _11103 = _5283 ? _5281 : _5275;\n        _11104 = _5283 ? _5275 : _5281;\n        _11100 = _5208;\n        _11084 = true;\n    }\n    float _5300 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5300 > 0.0f)\n    {\n        float3 _5315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5315;\n        if (dot(_5315, _5315) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5326 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5326.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5326.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5326.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5330 = t_1;\n        float3 _5331 = normalize(_5330);\n        t_1 = _5331;\n        float3 _5340 = cross(n, _5331) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11107 = normalize((t_1 * s.hair_flow.x) + (_5340 * s.hair_flow.y));\n        }\n        else\n        {\n            _11107 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5340 * sin(s.anisotropy_rotation)));\n        }\n        _11105 = true;\n        _11106 = _5300;\n        _11108 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11109 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11110 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11111 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5300;\n        _11084 = true;\n    }\n    FaLayers _11140 = { _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, i.world_normal, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100, _11101, _11102, _11103, _11104, _11105, _11106, _11107, _11108, _11109, _11110, _11111 };\n    return _11140;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4111_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4111_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_700_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4052 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4052;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_700_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4708 = (1.0f - _700_fa_rpa_tile.w) - _700_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4713 = _700_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4708 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4713)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _700_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4708;\n            }\n        }\n        else\n        {\n            amb = _700_fa_ambient.xyz * _4708;\n        }\n    }\n    bool _4764 = _700_fa_rpa_tile.w > 0.0f;\n    if (_4764)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _700_fa_rpa_tile.xy;\n            float param_4 = _700_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _700_fa_rpa_tile.w);\n        }\n    }\n    bool _4795 = _700_fa_rpb_tile.w > 0.0f;\n    if (_4795)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _700_fa_rpb_tile.xy;\n            float param_7 = _700_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _700_fa_rpb_tile.w);\n        }\n    }\n    if ((_4713 || _4764) || _4795)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4072 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4075 = _4072.x;\n    float _4077 = _4072.z;\n    float2 e = float2(_4075, _4077);\n    if (_4072.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4077)) * ((_4075 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4075)) * ((_4077 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9163 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9168 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9173 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9178 = fa_light_texel(param_3);\n    bool _9181 = _9178.z < 0.5f;\n    bool _9189;\n    if (!_9181)\n    {\n        _9189 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9189 = _9181;\n    }\n    if (_9189)\n    {\n        return 0.0f.xxx;\n    }\n    float _9196 = max(_9163.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9199 = _9168.xyz;\n    float3 _9203 = _9163.xyz;\n    float3 _9207 = (fa_world_pos - _9203) / _9196.xxx;\n    float3 _9216 = min(_9207 + 0.5f.xxx, (_9199 - 0.5f.xxx) - _9207);\n    float _9225 = min(_9216.x, min(_9216.y, _9216.z));\n    if (!(_9225 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9240 = _9199 - 1.0f.xxx;\n    float3 _9241 = clamp(_9207, 0.0f.xxx, _9240);\n    float3 _9249 = min(floor(_9241), max(_9199 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9253 = _9241 - _9249;\n    float3 _9264 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9196));\n    int _9269 = int(_9173.y + 0.5f);\n    float _9274 = 0.3257350027561187744140625f * n.y;\n    float _9278 = 0.3257350027561187744140625f * n.z;\n    float _9282 = 0.3257350027561187744140625f * n.x;\n    float _9289 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9296 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9305 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9312 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9325 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9332 = 8 + int(_9178.w);\n    float _9359;\n    float _9372;\n    float _9386;\n    for (int k = 0; k < _9332; k++)\n    {\n        float _9345 = float(k & 1);\n        float _9349 = float((k >> 1) & 1);\n        float _9353 = float((k >> 2) & 1);\n        if (_9345 > 0.5f)\n        {\n            _9359 = _9253.x;\n        }\n        else\n        {\n            _9359 = 1.0f - _9253.x;\n        }\n        if (_9349 > 0.5f)\n        {\n            _9372 = _9253.y;\n        }\n        else\n        {\n            _9372 = 1.0f - _9253.y;\n        }\n        if (_9353 > 0.5f)\n        {\n            _9386 = _9253.z;\n        }\n        else\n        {\n            _9386 = 1.0f - _9253.z;\n        }\n        float _9396 = (_9359 * _9372) * _9386;\n        if (!(_9396 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9409 = min(_9249 + float3(_9345, _9349, _9353), _9240);\n        int _9429 = int(((_9173.x + _9409.x) + (_9168.x * (_9409.y + (_9168.y * _9409.z)))) + 0.5f);\n        float2 _9444 = float2(float(_9429 % _9269) * 10.0f, 1024.0f + (float(_9429 / _9269) * 11.0f));\n        float2 param_4 = _9444 + float2(9.5f, 10.5f);\n        float4 _9452 = fa_gi_fetch(param_4);\n        bool _9455 = _9452.y < 0.5f;\n        bool _9464;\n        if (!_9455)\n        {\n            _9464 = _9452.x > _9178.y;\n        }\n        else\n        {\n            _9464 = _9455;\n        }\n        if (_9464)\n        {\n            continue;\n        }\n        float3 _9476 = _9264 - (_9203 + (_9409 * _9196));\n        float _9479 = length(_9476);\n        float3 _9485 = _9476 / max(_9479, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9495 = max(9.9999997473787516355514526367188e-05f, (dot(-_9485, n) + 1.0f) * 0.5f);\n        float w = _9396 * (_9495 * _9495);\n        float3 param_5 = _9485;\n        float2 param_6 = (_9444 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9514 = fa_gi_fetch(param_6);\n        float _9521 = _9479 / max(_9173.z, 9.9999997473787516355514526367188e-05f);\n        float _9524 = _9514.x;\n        if (_9521 > _9524)\n        {\n            float _9537 = max(_9514.y - (_9524 * _9524), 0.0f);\n            float _9542 = _9521 - _9524;\n            float _9551 = _9537 / max(_9537 + (_9542 * _9542), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9551 * _9551) * _9551);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9444 + float2(0.5f, 10.5f);\n        float2 param_8 = _9444 + float2(1.5f, 10.5f);\n        float2 param_9 = _9444 + float2(2.5f, 10.5f);\n        float2 param_10 = _9444 + float2(3.5f, 10.5f);\n        float2 param_11 = _9444 + float2(4.5f, 10.5f);\n        float2 param_12 = _9444 + float2(5.5f, 10.5f);\n        float2 param_13 = _9444 + float2(6.5f, 10.5f);\n        float2 param_14 = _9444 + float2(7.5f, 10.5f);\n        float2 param_15 = _9444 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9274)) + (fa_gi_fetch(param_9).xyz * _9278)) + (fa_gi_fetch(param_10).xyz * _9282)) + (fa_gi_fetch(param_11).xyz * _9289)) + (fa_gi_fetch(param_12).xyz * _9296)) + (fa_gi_fetch(param_13).xyz * _9305)) + (fa_gi_fetch(param_14).xyz * _9312)) + (fa_gi_fetch(param_15).xyz * _9325)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9225 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9675;\n    if (_700_fa_gi.z > 0.5f)\n    {\n        _9675 = _9178.x;\n    }\n    else\n    {\n        _9675 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9173.w * _9675);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9699 = normalize(_700_fa_camera_pos.xyz - fa_world_pos);\n    int _9704 = int(_700_fa_gi.x + 0.5f);\n    int _9709 = int(_700_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9709) && (k < 8); k++)\n    {\n        int param = _9704 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9699;\n        float3 _9734 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9739 = param_3 * left;\n        acc += (_9734 * _9739);\n        left -= _9739;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_700_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9768 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9768;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_700_fa_gi_px.x > 0.5f)\n    {\n        float4 _9810 = float4(fa_world_pos, 1.0f);\n        float2 _9829 = float2(dot(_700_fa_ct_vpx, _9810), dot(_700_fa_ct_vpy, _9810)) / max(dot(_700_fa_ct_vpw, _9810), 9.9999997473787516355514526367188e-05f).xx;\n        float _9838;\n        if (_700_fa_ct_a.y > 0.5f)\n        {\n            _9838 = (_9829.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9838 = 0.5f - (_9829.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9829.x * 0.5f) + 0.5f, _9838) * _700_fa_ct_a.zw), int2(0, 0), int2(_700_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_700_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _700_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_700_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_700_fa_cl_info.x) + int(_700_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_700_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6871;\n    if (fa_lm.z > 0.5f)\n    {\n        _6871 = 0.0f;\n    }\n    else\n    {\n        _6871 = 1.0f - clamp(_700_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6882 = _6871 < 1.0f;\n    bool _6888;\n    if (_6882)\n    {\n        int param = li;\n        _6888 = fa_light_baked(param);\n    }\n    else\n    {\n        _6888 = _6882;\n    }\n    return _6888 ? _6871 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _768_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _768_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _887 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _900 = (c - (ru * hx)) - p;\n        float3 _906 = ru * (2.0f * hx);\n        float _912 = max(dot(_906, _906), 9.9999999392252902907785028219223e-09f);\n        float _916 = dot(_900, _906);\n        float t = clamp((-_916) / _912, 0.0f, 1.0f);\n        if (_887)\n        {\n            float _931 = dot(r, _906);\n            float _937 = _912 - (_931 * _931);\n            if (abs(_937) > (9.9999997473787516355514526367188e-06f * _912))\n            {\n                t = clamp(((dot(r, _900) * _931) - _916) / _937, 0.0f, 1.0f);\n            }\n        }\n        return (p + _900) + (_906 * t);\n    }\n    float3 q = p;\n    float _969 = dot(r, axis);\n    bool _977;\n    if (_887)\n    {\n        _977 = abs(_969) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _977 = _887;\n    }\n    if (_977)\n    {\n        float _987 = dot(c - p, axis) / _969;\n        if (_987 > 0.0f)\n        {\n            q = p + (r * _987);\n        }\n    }\n    float3 _1000 = q - c;\n    float2 xy = float2(dot(_1000, ru), dot(_1000, uu));\n    if (shape > 0.5f)\n    {\n        float _1015 = length(xy);\n        if (_1015 > hx)\n        {\n            xy *= (hx / _1015);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _649 = abs(d);\n    float _651 = _649.x;\n    float _653 = _649.y;\n    bool _654 = _651 >= _653;\n    bool _662;\n    if (_654)\n    {\n        _662 = _651 >= _649.z;\n    }\n    else\n    {\n        _662 = _654;\n    }\n    int _663;\n    if (_662)\n    {\n        _663 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _677;\n        if (_653 >= _649.z)\n        {\n            _677 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _677 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _663 = _677;\n    }\n    return _663;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _807 = dot(d, right);\n    float _811 = dot(d, up);\n    float _822;\n    if (((_807 * _807) + (_811 * _811)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _822 = atan2(_811, _807) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _822 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_822 - floor(_822)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1053 = fa_light_base(param);\n    bool _1057 = _700_fa_ambient.w > 4.5f;\n    int param_1 = _1053;\n    float4 _1061 = fa_light_texel(param_1);\n    int param_2 = _1053 + 1;\n    float4 _1066 = fa_light_texel(param_2);\n    float _1069 = _1066.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1081 = _1057 && (_1069 > 2.5f);\n    fa_light_is_area = _1081;\n    bool _1083 = _1069 < 0.5f;\n    float3 l;\n    if (_1083)\n    {\n        l = normalize(_1061.xyz);\n        if (_1057)\n        {\n            int param_3 = _1053 + 6;\n            float4 _1097 = fa_light_texel(param_3);\n            if (_1097.z > 0.5f)\n            {\n                int param_4 = _1053 + 4;\n                float4 _1107 = fa_light_texel(param_4);\n                int param_5 = _1053 + 5;\n                float4 _1112 = fa_light_texel(param_5);\n                float2 param_6 = _1097.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1107.xyz) * _1107.w, (-dot(world_pos, _1112.xyz)) * _1112.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1142 = _1061.xyz;\n        float3 _1144 = _1142 - world_pos;\n        float3 to_light = _1144;\n        float _1147 = length(_1144);\n        float reach = _1147;\n        bool front = true;\n        if (_1081)\n        {\n            int param_8 = _1053 + 7;\n            reach = max(_1147 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1053 + 4;\n            float4 _1171 = fa_light_texel(param_9);\n            int param_10 = _1053 + 5;\n            float4 _1176 = fa_light_texel(param_10);\n            int param_11 = _1053 + 6;\n            float4 _1181 = fa_light_texel(param_11);\n            float _1182 = _1181.w;\n            int param_12 = _1053 + 2;\n            float3 _1189 = normalize(fa_light_texel(param_12).xyz);\n            bool _1191 = _1182 > 1.5f;\n            bool _1199;\n            if (!_1191)\n            {\n                _1199 = dot(_1189, to_light) < 0.0f;\n            }\n            else\n            {\n                _1199 = _1191;\n            }\n            front = _1199;\n            float3 r = 0.0f.xxx;\n            float3 _1208 = _700_fa_camera_pos.xyz - world_pos;\n            bool _1212 = dot(n, n) > 0.5f;\n            bool _1220;\n            if (_1212)\n            {\n                _1220 = dot(_1208, _1208) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            if (_1220)\n            {\n                r = reflect(-normalize(_1208), normalize(n));\n            }\n            float3 param_13 = _1142;\n            float3 param_14 = _1189;\n            float3 param_15 = _1171.xyz;\n            float3 param_16 = _1176.xyz;\n            float param_17 = _1171.w;\n            float param_18 = _1176.w;\n            float param_19 = _1182;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1256 = length(to_light);\n        dist = _1256;\n        l = to_light / max(_1256, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1270 = reach / max(_1061.w, 0.001000000047497451305389404296875f);\n        float _1276 = clamp(1.0f - (_1270 * _1270), 0.0f, 1.0f);\n        float _1278;\n        if (front)\n        {\n            _1278 = _1276 * _1276;\n        }\n        else\n        {\n            _1278 = 0.0f;\n        }\n        atten = _1278;\n        bool _1289 = _1069 < 2.5f;\n        if ((_1069 > 1.5f) && _1289)\n        {\n            int param_22 = _1053 + 2;\n            float4 _1297 = fa_light_texel(param_22);\n            float _1307 = _1297.w;\n            int param_23 = _1053 + 3;\n            float4 _1312 = fa_light_texel(param_23);\n            float _1313 = _1312.x;\n            float cos_inner = _1313;\n            if (_1313 > 1.5f)\n            {\n                cos_inner = lerp(_1307, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1307, cos_inner, dot(-l, normalize(_1297.xyz)));\n        }\n        if (_1057 && (_1069 < 1.5f))\n        {\n            int param_24 = _1053 + 6;\n            float4 _1337 = fa_light_texel(param_24);\n            if (_1337.z > 0.5f)\n            {\n                float3 _1345 = -to_light;\n                int param_25 = _1053 + 4;\n                int param_26 = _1053 + 5;\n                float3 _1359 = fa_light_texel(param_25).xyz;\n                float3 _1363 = fa_light_texel(param_26).xyz;\n                float3 _1372 = float3(dot(_1345, _1359), dot(_1345, _1363), dot(_1345, cross(_1359, _1363)));\n                float3 param_27 = _1372;\n                int _1376 = fa_cube_face(param_27);\n                int param_28 = _1376;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1403 = float2(dot(_1372, cross(param_29, param_30)), dot(_1372, param_30)) / max(dot(_1372, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1407 = _1376 / 3;\n                float2 param_31 = _1337.xy + (float2(float(_1376 - (_1407 * 3)), float(_1407)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1403.x), 0.5f - (0.5f * _1403.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1053 + 7;\n            float4 _1437 = fa_light_texel(param_33);\n            if (_1437.z > 0.5f)\n            {\n                int param_34 = _1053 + 2;\n                int param_35 = _1053 + 4;\n                int param_36 = _1053 + 5;\n                float2 param_37 = _1437.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1057 && _1289)\n            {\n                int param_42 = _1053 + 6;\n                float4 _1484 = fa_light_texel(param_42);\n                int param_43 = _1053 + 7;\n                float4 _1489 = fa_light_texel(param_43);\n                bool _1492 = _1484.z > 0.5f;\n                bool _1499;\n                if (!_1492)\n                {\n                    _1499 = _1489.z > 0.5f;\n                }\n                else\n                {\n                    _1499 = _1492;\n                }\n                if (_1499)\n                {\n                    int param_44 = _1053 + 2;\n                    float4 _1506 = fa_light_texel(param_44);\n                    float3 _1510 = normalize(_1506.xyz);\n                    int param_45 = _1053 + 4;\n                    float4 _1515 = fa_light_texel(param_45);\n                    int param_46 = _1053 + 5;\n                    float4 _1520 = fa_light_texel(param_46);\n                    if (_1492)\n                    {\n                        float3 _1528 = -to_light;\n                        float _1535 = _1506.w;\n                        float _1551 = 0.5f / max(dot(_1528, _1510) * (sqrt(max(1.0f - (_1535 * _1535), 0.0f)) / max(_1535, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1484.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1528, _1515.xyz) * _1551), 0.5f - (dot(_1528, _1520.xyz) * _1551));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1489.z > 0.5f)\n                    {\n                        float2 param_49 = _1489.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1510;\n                        float3 param_52 = _1515.xyz;\n                        float3 param_53 = _1520.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11072 = _1066.xyz * atten;\n    if (_1057)\n    {\n        _11072 *= fa_light_tint;\n    }\n    int _1620;\n    if (_1083)\n    {\n        _1620 = 0;\n    }\n    else\n    {\n        _1620 = ((_1069 > 1.5f) && (_1069 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11083 = { l, _11072, atten, 1.0f, dist, _1620 };\n    return _11083;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2352;\n    if (i == 0)\n    {\n        _2352 = _2362_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2368;\n        if (i == 1)\n        {\n            _2368 = _2362_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2376;\n            if (i == 2)\n            {\n                _2376 = _2362_fa_shadow_split.z;\n            }\n            else\n            {\n                _2376 = _2362_fa_shadow_split.w;\n            }\n            _2368 = _2376;\n        }\n        _2352 = _2368;\n    }\n    return _2352;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2409 = fa_shadow_depth(param, param_1);\n    float _2413;\n    if (conv.x < 0.5f)\n    {\n        _2413 = _2409;\n    }\n    else\n    {\n        _2413 = (conv.y * conv.z) / (conv.z - (_2409 * (conv.z - conv.y)));\n    }\n    return _2413;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2459 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2465 = float2(cos(_2459), sin(_2459));\n    float2 dir = _2465;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2474;\n        if (k < 0.0f)\n        {\n            _2474 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2474 = k;\n        }\n        float _2493 = clamp((_2474 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2512 = sqrt((float(i) + 0.5f) * 0.0625f) * _2493;\n            float2 param_3 = uv + (dir * (_2362_fa_shadow_bias.zw * _2512));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2526 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2526 < (zr - (_2512 * plane)))\n            {\n                sum += _2526;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2554 = sum / cnt;\n        float _2564;\n        if (k < 0.0f)\n        {\n            _2564 = (-k) / max(_2554, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2564 = k;\n        }\n        radius = clamp(((max(zr - _2554, 0.0f) * unit) * _2564) / texel_m, 1.5f, 16.0f);\n        dir = _2465;\n    }\n    float lit = 0.0f;\n    int _2590 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2590; i_1++)\n    {\n        float _2609 = sqrt((float(i_1) + 0.5f) / float(_2590)) * radius;\n        float2 param_7 = uv + (dir * (_2362_fa_shadow_bias.zw * _2609));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2609 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2590);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2655 = max(_2362_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2660 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2666 = sqrt(1.0f - (_2660 * _2660));\n    float _2674 = min(_2666 / max(_2660, 0.20000000298023223876953125f), 4.0f);\n    float _2679;\n    if (_2362_fa_shadow_bias.y > 0.0f)\n    {\n        _2679 = _2362_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2679 = 1.5f * _2362_fa_shadow_info[ci].x;\n    }\n    float4 _2704 = mul(float4(world + (n * (_2679 * _2666)), 1.0f), _2362_fa_shadow_mat[ci]);\n    float _2711 = _2704.x;\n    bool _2714 = _2711 < _2362_fa_shadow_rect[ci].x;\n    bool _2723;\n    if (!_2714)\n    {\n        _2723 = _2711 > _2362_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2723 = _2714;\n    }\n    bool _2732;\n    if (!_2723)\n    {\n        _2732 = _2704.y < _2362_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2732 = _2723;\n    }\n    bool _2741;\n    if (!_2732)\n    {\n        _2741 = _2704.y > _2362_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2741 = _2732;\n    }\n    bool _2748;\n    if (!_2741)\n    {\n        _2748 = _2704.z > 1.0f;\n    }\n    else\n    {\n        _2748 = _2741;\n    }\n    if (_2748)\n    {\n        return -1.0f;\n    }\n    float _2756;\n    if (_2362_fa_shadow_bias.x > 0.0f)\n    {\n        _2756 = _2362_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2756 = 1.5f * _2362_fa_shadow_info[ci].x;\n    }\n    float2 param = _2704.xy;\n    float4 param_1 = _2362_fa_shadow_rect[ci];\n    float param_2 = _2704.z - ((_2756 * (1.0f + (0.5f * _2674))) / _2655);\n    float param_3 = _2362_fa_shadow_info[ci].x;\n    float param_4 = _2655;\n    float param_5 = _2655 * 0.25f;\n    float param_6 = ((_2362_fa_shadow_info[ci].x * min(_2674, 3.0f)) * 0.5f) / _2655;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2362_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2362_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_700_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3134 = int(_2362_fa_shadow_cfg.x + 0.5f);\n    if (_3134 < 1)\n    {\n        return 1.0f;\n    }\n    float _3149 = dot(world - _2362_fa_shadow_eye.xyz, _2362_fa_shadow_fwd.xyz);\n    int param = _3134 - 1;\n    if (_3149 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3161 = _3134 > 1;\n    bool _3168;\n    if (_3161)\n    {\n        _3168 = _3149 > _2362_fa_shadow_split.x;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        ci = 1;\n    }\n    bool _3172 = _3134 > 2;\n    bool _3179;\n    if (_3172)\n    {\n        _3179 = _3149 > _2362_fa_shadow_split.y;\n    }\n    else\n    {\n        _3179 = _3172;\n    }\n    if (_3179)\n    {\n        ci = 2;\n    }\n    bool _3183 = _3134 > 3;\n    bool _3190;\n    if (_3183)\n    {\n        _3190 = _3149 > _2362_fa_shadow_split.z;\n    }\n    else\n    {\n        _3190 = _3183;\n    }\n    if (_3190)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3201 = min(_3134, 4);\n    float _3242;\n    for (int c = ci; c < _3201; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3221 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3221;\n            break;\n        }\n        if (_3221 < 0.0f)\n        {\n            continue;\n        }\n        s = _3221;\n        ci = c;\n        if (_2362_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3242 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3242 = _2362_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3261 = _2362_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3242, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3149 - (fa_shadow_split_at(param_7) - _3261)) / _3261, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3293;\n        if ((ci + 1) < _3134)\n        {\n            _3293 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3293 = 1.0f;\n        }\n        s = lerp(s, _3293, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3401 = _700_fa_ct_b.y > 0.5f;\n    bool _3407;\n    if (_3401)\n    {\n        _3407 = _700_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3407 = _3401;\n    }\n    if (_3407)\n    {\n        float _3421 = dot(_700_fa_ct_fwd.xyz, fa_world_pos) + _700_fa_ct_fwd.w;\n        float4 _3429 = float4(fa_world_pos, 1.0f);\n        float _3435 = dot(_700_fa_ct_vpw, _3429);\n        if (_3435 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3454 = float2(dot(_700_fa_ct_vpx, _3429), dot(_700_fa_ct_vpy, _3429)) / _3435.xx;\n            float _3459 = (_3454.x * 0.5f) + 0.5f;\n            float _3463;\n            if (_700_fa_ct_a.y > 0.5f)\n            {\n                _3463 = (_3454.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3463 = 0.5f - (_3454.y * 0.5f);\n            }\n            bool _3479 = _3459 >= 0.0f;\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3459 < 1.0f;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3463 >= 0.0f;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            bool _3497;\n            if (_3491)\n            {\n                _3497 = _3463 < 1.0f;\n            }\n            else\n            {\n                _3497 = _3491;\n            }\n            if (_3497)\n            {\n                float4 _3522 = fa_screen_tex.Load(int3(clamp(int2(float2(_3459, _3463) * _700_fa_ct_a.zw), int2(0, 0), int2(_700_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3525 = _3522.w > 0.5f;\n                bool _3541;\n                if (_3525)\n                {\n                    _3541 = abs(_3421 - _3522.x) <= (((0.00200000009499490261077880859375f * _3421) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3541 = _3525;\n                }\n                if (_3541)\n                {\n                    rt_hit = true;\n                    rt_vis = _3522.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3548 = !rt_hit;\n    bool _3555;\n    if (!_3548)\n    {\n        _3555 = _700_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3555 = _3548;\n    }\n    if (_3555)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3571;\n        if (_700_fa_ct_b.z > 0.5f)\n        {\n            _3571 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3571 = rt_vis;\n        }\n        return _3571;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3594 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3597 = _3594.w > 0.5f;\n    bool _3607;\n    if (_3597)\n    {\n        _3607 = abs(d - _3594.x) <= tol;\n    }\n    else\n    {\n        _3607 = _3597;\n    }\n    if (_3607)\n    {\n        best = min(best, mod(floor(_3594.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2814 = _700_fa_pbr.z < 0.5f;\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2362_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2362_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2834 = fa_light_texel(param);\n    float _2835 = _2834.x;\n    if (_2835 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2844 = int(_2835 + 0.5f);\n    int param_1 = _2844;\n    float4 _2848 = fa_light_texel(param_1);\n    int param_2 = _2844 + 1;\n    float4 _2853 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2856 = _2848.y;\n    if (_2856 > 0.0f)\n    {\n        float _2873 = 1.0f - smoothstep(0.75f * _2856, _2856, length(world - _2362_fa_shadow_eye.xyz));\n        fade = _2873;\n        if (_2873 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2848.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2897 = (_2844 + 2) + (face * 6);\n    int param_4 = _2897;\n    int param_5 = _2897 + 1;\n    int param_6 = _2897 + 3;\n    float4 _2911 = fa_light_texel(param_6);\n    int param_7 = _2897 + 4;\n    float4 _2916 = fa_light_texel(param_7);\n    int param_8 = _2897 + 5;\n    float4 _2921 = fa_light_texel(param_8);\n    float _2933 = _2921.x * max(dot(_2911, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2938 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2961 = clamp(dot(n, _2911.xyz), -1.0f, 1.0f);\n    float _2980 = min(sqrt(1.0f - (_2961 * _2961)) / max(abs(dot(n, world - lpos)) / max(dot(_2911, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2983 = _2853.y;\n    float _2985;\n    if (_2983 > 0.0f)\n    {\n        _2985 = _2983;\n    }\n    else\n    {\n        _2985 = 1.5f * _2933;\n    }\n    float4 _3005 = float4(world + (n * (_2985 * sqrt(1.0f - (_2938 * _2938)))), 1.0f);\n    float _3009 = dot(_2911, _3005);\n    float _3012 = _2921.y;\n    if (_3009 < _3012)\n    {\n        return 1.0f;\n    }\n    float2 _3027 = float2(dot(fa_light_texel(param_4), _3005), dot(fa_light_texel(param_5), _3005)) / _3009.xx;\n    float _3029 = _3027.x;\n    bool _3032 = _3029 < _2916.x;\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3029 > _2916.z;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3027.y < _2916.y;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3059;\n    if (!_3050)\n    {\n        _3059 = _3027.y > _2916.w;\n    }\n    else\n    {\n        _3059 = _3050;\n    }\n    if (_3059)\n    {\n        return 1.0f;\n    }\n    float _3065 = _2853.x;\n    float _3067;\n    if (_3065 > 0.0f)\n    {\n        _3067 = _3065;\n    }\n    else\n    {\n        _3067 = 1.5f * _2933;\n    }\n    float2 param_9 = _3027;\n    float4 param_10 = _2916;\n    float param_11 = _3009 - (_3067 * (1.0f + (0.5f * _2980)));\n    float param_12 = _2933;\n    float param_13 = 1.0f;\n    float param_14 = _2921.z * 0.25f;\n    float param_15 = (_2933 * min(_2980, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3012, _2921.z);\n    int param_17 = int(_2848.z + 0.5f);\n    float param_18 = _2848.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3627 = _700_fa_ct_b.w > 0.5f;\n    bool _3633;\n    if (_3627)\n    {\n        _3633 = _700_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3633 = _3627;\n    }\n    bool _3639;\n    if (_3633)\n    {\n        _3639 = _2362_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3639 = _3633;\n    }\n    if (_3639)\n    {\n        int param = (int(_2362_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3651 = fa_light_texel(param);\n        float _3652 = _3651.z;\n        if (_3652 > 0.5f)\n        {\n            traced = true;\n            float _3665 = dot(_700_fa_ct_fwd.xyz, world) + _700_fa_ct_fwd.w;\n            float _3671 = ((0.00200000009499490261077880859375f * _3665) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3677 = float4(world, 1.0f);\n            float _3682 = dot(_700_fa_ct_vpw, _3677);\n            if (_3682 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3699 = float2(dot(_700_fa_ct_vpx, _3677), dot(_700_fa_ct_vpy, _3677)) / _3682.xx;\n                float _3704 = (_3699.x * 0.5f) + 0.5f;\n                float _3708;\n                if (_700_fa_ct_a.y > 0.5f)\n                {\n                    _3708 = (_3699.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3708 = 0.5f - (_3699.y * 0.5f);\n                }\n                bool _3724 = _3704 >= 0.0f;\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3704 < 1.0f;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3708 >= 0.0f;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                bool _3742;\n                if (_3736)\n                {\n                    _3742 = _3708 < 1.0f;\n                }\n                else\n                {\n                    _3742 = _3736;\n                }\n                if (_3742)\n                {\n                    int2 _3749 = int2(_700_fa_ct_a.zw);\n                    int2 _3760 = clamp(int2(float2(_3704, _3708) * _700_fa_ct_a.zw), int2(0, 0), _3749 - int2(1, 1));\n                    float _3764;\n                    if (_3652 < 1.5f)\n                    {\n                        _3764 = 1.0f;\n                    }\n                    else\n                    {\n                        _3764 = (_3652 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3779 = fa_screen_tex.Load(int3(_3760, 0));\n                    bool _3782 = _3779.w > 0.5f;\n                    bool _3792;\n                    if (_3782)\n                    {\n                        _3792 = abs(_3665 - _3779.x) <= _3671;\n                    }\n                    else\n                    {\n                        _3792 = _3782;\n                    }\n                    if (_3792)\n                    {\n                        best = mod(floor(_3779.z / _3764), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3760 + int2(-1, -1);\n                        int2 param_2 = _3749;\n                        float param_3 = _3665;\n                        float param_4 = _3671;\n                        float param_5 = _3764;\n                        float param_6 = best;\n                        float _3818 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3818;\n                        int2 param_7 = _3760 + int2(0, -1);\n                        int2 param_8 = _3749;\n                        float param_9 = _3665;\n                        float param_10 = _3671;\n                        float param_11 = _3764;\n                        float param_12 = _3818;\n                        float _3833 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3833;\n                        int2 param_13 = _3760 + int2(1, -1);\n                        int2 param_14 = _3749;\n                        float param_15 = _3665;\n                        float param_16 = _3671;\n                        float param_17 = _3764;\n                        float param_18 = _3833;\n                        float _3848 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3848;\n                        int2 param_19 = _3760 + int2(-1, 0);\n                        int2 param_20 = _3749;\n                        float param_21 = _3665;\n                        float param_22 = _3671;\n                        float param_23 = _3764;\n                        float param_24 = _3848;\n                        float _3863 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3863;\n                        int2 param_25 = _3760 + int2(1, 0);\n                        int2 param_26 = _3749;\n                        float param_27 = _3665;\n                        float param_28 = _3671;\n                        float param_29 = _3764;\n                        float param_30 = _3863;\n                        float _3878 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3878;\n                        int2 param_31 = _3760 + int2(-1, 1);\n                        int2 param_32 = _3749;\n                        float param_33 = _3665;\n                        float param_34 = _3671;\n                        float param_35 = _3764;\n                        float param_36 = _3878;\n                        float _3893 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3893;\n                        int2 param_37 = _3760 + int2(0, 1);\n                        int2 param_38 = _3749;\n                        float param_39 = _3665;\n                        float param_40 = _3671;\n                        float param_41 = _3764;\n                        float param_42 = _3893;\n                        float _3908 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3908;\n                        int2 param_43 = _3760 + int2(1, 1);\n                        int2 param_44 = _3749;\n                        float param_45 = _3665;\n                        float param_46 = _3671;\n                        float param_47 = _3764;\n                        float param_48 = _3908;\n                        float _3923 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3923;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3926 = !traced;\n    bool _3933;\n    if (!_3926)\n    {\n        _3933 = _700_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3933 = _3926;\n    }\n    if (_3933)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6085 = _700_fa_ct_a.x < 0.5f;\n    bool _6092;\n    if (!_6085)\n    {\n        _6092 = _2362_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6092 = _6085;\n    }\n    if (_6092)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2362_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6105 = fa_light_texel(param);\n    float _6106 = _6105.y;\n    float len = _6106;\n    if (_6106 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6118 = length(world - _700_fa_camera_pos.xyz);\n    float _6127 = 1.0f - smoothstep(0.5f * _700_fa_ct_b.x, _700_fa_ct_b.x, _6118);\n    if (_6127 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6133 = len;\n    float _6136 = min(_6133, 0.89999997615814208984375f * dist);\n    len = _6136;\n    float _6141 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6118);\n    float _6146 = _6141 + (0.5f * _6136);\n    float3 _6152 = world + (gn * _6141);\n    float _6154 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6215;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6169 = (float(k) + _6154) * 0.083333335816860198974609375f;\n        float3 _6177 = _6152 + (l * (_6169 * len));\n        float4 _6183 = float4(_6177, 1.0f);\n        float _6188 = dot(_700_fa_ct_vpw, _6183);\n        if (_6188 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6206 = float2(dot(_700_fa_ct_vpx, _6183), dot(_700_fa_ct_vpy, _6183)) / _6188.xx;\n        float _6210 = _6206.x * 0.5f;\n        float _6211 = _6210 + 0.5f;\n        if (_700_fa_ct_a.y > 0.5f)\n        {\n            _6215 = (_6206.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6215 = 0.5f - (_6206.y * 0.5f);\n        }\n        bool _6231 = _6211 < 0.0f;\n        bool _6238;\n        if (!_6231)\n        {\n            _6238 = _6211 >= 1.0f;\n        }\n        else\n        {\n            _6238 = _6231;\n        }\n        bool _6245;\n        if (!_6238)\n        {\n            _6245 = _6215 < 0.0f;\n        }\n        else\n        {\n            _6245 = _6238;\n        }\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6215 >= 1.0f;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        if (_6252)\n        {\n            break;\n        }\n        float4 _6276 = fa_screen_tex.Load(int3(clamp(int2(float2(_6211, _6215) * _700_fa_ct_a.zw), int2(0, 0), int2(_700_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6276.w < 0.5f)\n        {\n            continue;\n        }\n        float _6294 = (dot(_700_fa_ct_fwd.xyz, _6177) + _700_fa_ct_fwd.w) - _6276.x;\n        if ((_6294 > _6141) && (_6294 < _6146))\n        {\n            occ = max(occ, (1.0f - (_6169 * _6169)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6211, 0.5f - _6210), min(_6215, 1.0f - _6215))));\n        }\n    }\n    return 1.0f - (occ * _6127);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6956 = fa_baked_keep(param);\n    if (_6956 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11153 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11153;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6982 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11155 = _6982.color;\n    float _11156 = _6982.attenuation;\n    float _11157 = _6982.shadow;\n    bool _6985 = _6982.type == 0;\n    if (_6985 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6982.direction;\n        float _6996 = fa_shadow_factor(param_5, param_6);\n        _11157 = _6996;\n        _11155 *= _6996;\n    }\n    else\n    {\n        bool _7007 = _6982.type != 0;\n        bool _7013;\n        if (_7007)\n        {\n            _7013 = _11156 > 0.0f;\n        }\n        else\n        {\n            _7013 = _7007;\n        }\n        if (_7013)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6982.direction;\n            float _7032 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11157 = _7032;\n            _11155 *= _7032;\n        }\n    }\n    bool _7042 = _700_fa_ct_a.x > 0.5f;\n    bool _7048;\n    if (_7042)\n    {\n        _7048 = _11156 > 0.0f;\n    }\n    else\n    {\n        _7048 = _7042;\n    }\n    if (_7048)\n    {\n        float _7055;\n        if (_6985)\n        {\n            _7055 = 1000000000.0f;\n        }\n        else\n        {\n            _7055 = _6982._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6982.direction;\n        float param_18 = _7055;\n        float _7073 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11157 *= _7073;\n        _11155 *= _7073;\n    }\n    float _7086 = _11156;\n    float _7087 = _7086 * _6956;\n    _11156 = _7087;\n    float3 _7091 = _11155;\n    float3 _7092 = _7091 * _6956;\n    _11155 = _7092;\n    LightSample _11172 = { _6982.direction, _7092, _7087, _11157, _6982._distance, _6982.type };\n    return _11172;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7126 = v - (n * dot(v, n));\n    float3 t = _7126;\n    float _7130 = dot(_7126, _7126);\n    float l2 = _7130;\n    if (_7130 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7140;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7140 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7140 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7140;\n        l2 = dot(_7140, _7140);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7527;\n    if ((j == 0) || (j == 7))\n    {\n        _7527 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7537;\n        if ((j == 3) || (j == 4))\n        {\n            _7537 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7537 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7527 = _7537;\n    }\n    float _7558;\n    if ((j == 1) || (j == 2))\n    {\n        _7558 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7567;\n        if ((j == 5) || (j == 6))\n        {\n            _7567 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7567 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7558 = _7567;\n    }\n    return (pc + (ex * _7527)) + (ey * _7558);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7175 = dot(a, a);\n    float _7179 = dot(b, b);\n    if ((_7175 < 1.0000000195414813782625560981111e-24f) || (_7179 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7193 = a * rsqrt(_7175);\n    float3 _7198 = b * rsqrt(_7179);\n    float _7202 = dot(_7193, _7198);\n    float _7205 = abs(_7202);\n    float g = (((((((((((0.0416471660137176513671875f * _7205) - 0.1924748718738555908203125f) * _7205) + 0.4179156124591827392578125f) * _7205) - 0.616057217121124267578125f) * _7205) + 0.777722418308258056640625f) * _7205) - 0.999542415142059326171875f) * _7205) + 1.570791721343994140625f;\n    if (_7202 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7202 * _7202), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7193, _7198) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7262 = a.z > 0.0f;\n    bool _7266 = b.z > 0.0f;\n    if (_7262 && _7266)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7262 != _7266)\n        {\n            float3 _7301 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7301.z = 0.0f;\n            if (_7262)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7301;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7301;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7301;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7301;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7350 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7376 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7402 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7428 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7350;\n    float3 param_1 = _7376;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7376;\n    float3 param_7 = _7402;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7402;\n    float3 param_13 = _7428;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7428;\n    float3 param_19 = _7350;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7596 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7614;\n    for (int k = 0; k < (2 * _7596); k++)\n    {\n        bool _7611 = k >= _7596;\n        if (_7611)\n        {\n            _7614 = k - _7596;\n        }\n        else\n        {\n            _7614 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7596 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7660 = 2 * _7614;\n            int param_4 = _7660 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7660 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7660 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7697 = _7611.xxxx;\n        float4 param_16 = float4(_7697.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7697.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7697.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7697.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7708 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7611)\n        {\n            float2 _11425 = sum;\n            _11425.y = _11425.y + _7708;\n            sum = _11425;\n        }\n        else\n        {\n            float2 _11428 = sum;\n            _11428.x = _11428.x + _7708;\n            sum = _11428;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7732 = fa_light_base(param);\n    int param_1 = _7732;\n    int param_2 = _7732 + 1;\n    int param_3 = _7732 + 2;\n    int param_4 = _7732 + 4;\n    float4 _7754 = fa_light_texel(param_4);\n    int param_5 = _7732 + 5;\n    float4 _7759 = fa_light_texel(param_5);\n    int param_6 = _7732 + 6;\n    float4 _7764 = fa_light_texel(param_6);\n    float _7765 = _7764.w;\n    float3 _7770 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7772 = _7765 < 1.5f;\n    bool _7779;\n    if (_7772)\n    {\n        _7779 = dot(normalize(fa_light_texel(param_3).xyz), _7770) >= 0.0f;\n    }\n    else\n    {\n        _7779 = _7772;\n    }\n    if (_7779)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7788 = (_7765 > 0.5f) && _7772;\n    float _7792 = _7788 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7795 = _7754.xyz;\n    float _7797 = _7754.w;\n    float3 _7803 = _7759.xyz;\n    float _7805 = _7759.w;\n    float3 up = _7803 * (_7805 * _7792);\n    float _7811;\n    if (_7788)\n    {\n        _7811 = (3.1415927410125732421875f * _7797) * _7797;\n    }\n    else\n    {\n        _7811 = (4.0f * _7797) * _7805;\n    }\n    if (_7765 > 1.5f)\n    {\n        float3 _7837 = cross(_7795, -_7770);\n        float3 perp = _7837;\n        float _7841 = dot(_7837, _7837);\n        float3 _7844;\n        if (_7841 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7844 = perp * rsqrt(_7841);\n        }\n        else\n        {\n            _7844 = _7803;\n        }\n        perp = _7844;\n        up = _7844 * _7805;\n    }\n    float _7865 = max(_7811, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7875 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7875;\n    float3 param_10 = n;\n    float3 param_11 = _7770;\n    float3 param_12 = _7875;\n    float3 param_13 = n;\n    float3 param_14 = _7795 * (_7797 * _7792);\n    float3 param_15 = _7875;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7906 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7906;\n    float2 param_21 = _7906 + float2(64.0f, 0.0f);\n    float4 _7916 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7765;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7928 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7928.x) + (((f0 * _7916.x) + ((f90.xxx - f0) * _7916.y)) * _7928.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7770, _7770)) + _7865) / _7865) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5696 = 1.0f / alpha;\n    return ((2.0f + _5696) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5696)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5731 = max(dot(L.nc, l), 0.0f);\n    float _5737 = max(dot(L.nc, h), 0.0f);\n    float _5746 = ((_5737 * _5737) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5746) * _5746)) * (0.5f / max(lerp((2.0f * _5731) * L.coat_ndv, _5731 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5731)) * _5731;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7965;\n    if (L.sheen_on)\n    {\n        _7965 = L.sheen_scale;\n    }\n    else\n    {\n        _7965 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7965);\n    float3 _7978 = normalize(l + v);\n    int param = li;\n    float3 _7989 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7998 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7978), 0.0f);\n        float param_3 = _7998;\n        float param_4 = ndv;\n        result += ((L.sheen * _7989) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7998)) * _7998) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7978;\n        float param_8 = max(dot(v, _7978), 0.0f);\n        result += (_7989 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5599 = tdh / at;\n    float _5603 = bdh / ab;\n    float _5615 = ((_5599 * _5599) + (_5603 * _5603)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5615) * _5615);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5799 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5803 = max(_5799 * 0.25f, 1.0f);\n    float _5825 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5829 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5825) * pow(sqrt(max(1.0f - (_5825 * _5825), 0.0f)), _5799)) * (_5799 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5829) * pow(sqrt(max(1.0f - (_5829 * _5829), 0.0f)), _5803)) * (_5803 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5876 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5889 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5955 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5955) * _5955);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5889 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5876);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5889;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5889 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5876, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5876));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4861 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4864 = _4861.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4864 * _4864, exp2((-9.27999973297119140625f) * ndv)) * _4864) + _4861.y)) + _4861.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4292 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4299 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4306 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4312 = dot(bx.xyz, d);\n    float _4316 = dot(by.xyz, d);\n    float _4320 = dot(bz.xyz, d);\n    float _4326;\n    if (_4312 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4326 = (1.0f - _4292) / _4312;\n    }\n    else\n    {\n        float _4340;\n        if (_4312 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4340 = ((-1.0f) - _4292) / _4312;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0f;\n        }\n        _4326 = _4340;\n    }\n    float tx = _4326;\n    float _4357;\n    if (_4316 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4357 = (1.0f - _4299) / _4316;\n    }\n    else\n    {\n        float _4370;\n        if (_4316 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4370 = ((-1.0f) - _4299) / _4316;\n        }\n        else\n        {\n            _4370 = 1000000015047466219876688855040.0f;\n        }\n        _4357 = _4370;\n    }\n    float ty = _4357;\n    float _4386;\n    if (_4320 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4386 = (1.0f - _4306) / _4320;\n    }\n    else\n    {\n        float _4399;\n        if (_4320 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4399 = ((-1.0f) - _4306) / _4320;\n        }\n        else\n        {\n            _4399 = 1000000015047466219876688855040.0f;\n        }\n        _4386 = _4399;\n    }\n    float _4411 = tx;\n    float _4414 = (_4411 > 0.0f) ? _4411 : 1000000015047466219876688855040.0f;\n    tx = _4414;\n    float _4415 = ty;\n    float _4418 = (_4415 > 0.0f) ? _4415 : 1000000015047466219876688855040.0f;\n    ty = _4418;\n    float _4428 = min(_4414, min(_4418, (_4386 > 0.0f) ? _4386 : 1000000015047466219876688855040.0f));\n    if (_4428 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4444 = (fa_world_pos + (d * _4428)) - posw.xyz;\n    float3 _4449;\n    if (dot(_4444, _4444) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4449 = normalize(_4444);\n    }\n    else\n    {\n        _4449 = d;\n    }\n    return _4449;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4124;\n    if (lv == 0)\n    {\n        _4124 = 0.0f;\n    }\n    else\n    {\n        _4124 = res + 2.0f;\n    }\n    float _4134;\n    if (lv == 0)\n    {\n        _4134 = 0.0f;\n    }\n    else\n    {\n        _4134 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4124, _4134)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4180;\n    if (res > 64.5f)\n    {\n        _4180 = 5.0f;\n    }\n    else\n    {\n        _4180 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4195 = clamp(rough, 0.0f, 1.0f) * (_4180 - 1.0f);\n    int _4202 = int(min(floor(_4195), _4180 - 2.0f));\n    float _4207 = _4195 - float(_4202);\n    float3 param = d;\n    float2 _4211 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4202;\n    float2 param_4 = _4211;\n    float3 _4221 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4207 < 0.00200000009499490261077880859375f)\n    {\n        return _4221;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4202 + 1;\n    float2 param_8 = _4211;\n    return lerp(_4221, fa_probe_level(param_5, param_6, param_7, param_8), _4207.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4475 = (1.0f - _700_fa_rpa_tile.w) - _700_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4479 = _4475 > 0.0005000000237487256526947021484375f;\n    bool _4486;\n    if (_4479)\n    {\n        _4486 = _700_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4486 = _4479;\n    }\n    if (_4486)\n    {\n        float _4492 = rough * rough;\n        float _4523 = 0.60000002384185791015625f * _4492;\n        outc = lerp(lerp(_700_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_700_fa_env_horizon.xyz, _700_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4492)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4523, 0.0500000007450580596923828125f + _4523, d.y).xxx), ((_700_fa_env_sky.xyz + _700_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4492 * 0.60000002384185791015625f).xxx) * _4475;\n    }\n    float4 _4587;\n    float4 _4608;\n    float4 _4622;\n    float4 _4636;\n    float4 _4650;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _700_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4475;\n        bool _4577;\n        if (_4479)\n        {\n            _4577 = _700_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4577 = _4479;\n        }\n        bool run = _4577;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4587 = _700_fa_rpa_tile;\n            }\n            else\n            {\n                _4587 = _700_fa_rpb_tile;\n            }\n            origin = _4587.xy;\n            res = _4587.z;\n            wgt = _4587.w;\n            run = _4587.w > 0.0f;\n            if (t == 1)\n            {\n                _4608 = _700_fa_rpa_pos;\n            }\n            else\n            {\n                _4608 = _700_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4622 = _700_fa_rpa_bx;\n            }\n            else\n            {\n                _4622 = _700_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4636 = _700_fa_rpa_by;\n            }\n            else\n            {\n                _4636 = _700_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4650 = _700_fa_rpa_bz;\n            }\n            else\n            {\n                _4650 = _700_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4608;\n                float4 param_2 = _4622;\n                float4 param_3 = _4636;\n                float4 param_4 = _4650;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5419 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5419, _5419) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5419), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5447;\n            if (L.aniso >= 0.0f)\n            {\n                _5447 = L.b;\n            }\n            else\n            {\n                _5447 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5447, v), _5447), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5478 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5478.x) + (L.f90.xxx * _5478.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5548 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5548.x) + _5548.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_700_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_700_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6398 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6402 = fa_xm_origin(param_1);\n    float2 _6408 = (uv * _6398) - 0.5f.xx;\n    float2 _6411 = frac(_6408);\n    float2 _6414 = floor(_6408);\n    float2 param_2 = _6398;\n    float2 param_3 = _6402;\n    float2 param_4 = _6414;\n    float2 param_5 = _6398;\n    float2 param_6 = _6402;\n    float2 param_7 = _6414 + float2(1.0f, 0.0f);\n    float2 param_8 = _6398;\n    float2 param_9 = _6402;\n    float2 param_10 = _6414 + float2(0.0f, 1.0f);\n    float2 param_11 = _6398;\n    float2 param_12 = _6402;\n    float2 param_13 = _6414 + 1.0f.xx;\n    float3 _6456 = _6411.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6456), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6456), _6411.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6475 = max(_700_fa_tr_b.w - 1.0f, 0.0f);\n    float _6479 = clamp(lod, 0.0f, _6475);\n    int _6483 = int(floor(_6479));\n    int param = _6483;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6493 = float(_6483);\n    float _6494 = _6479 - _6493;\n    bool _6496 = _6494 > 0.001000000047497451305389404296875f;\n    bool _6503;\n    if (_6496)\n    {\n        _6503 = _6493 < _6475;\n    }\n    else\n    {\n        _6503 = _6496;\n    }\n    if (_6503)\n    {\n        int param_2 = _6483 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6494.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6529 = fa_env_brdf(param, param_1);\n    float3 _6553 = ((1.0f.xxx - clamp((f0 * _6529.x) + (f90.xxx * _6529.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6553;\n    float _6559 = max(s.thickness, 0.0f);\n    bool _6564 = _6559 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6564)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6559);\n    }\n    bool _6589 = _700_fa_tr_a.w > 1.5f;\n    bool _6595;\n    if (_6589)\n    {\n        _6595 = _700_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6595 = _6589;\n    }\n    bool _6602;\n    if (!_6595)\n    {\n        _6602 = _700_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6602 = _6595;\n    }\n    if (_6602)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6617 = float4(fa_world_pos, 1.0f);\n    float _6622 = dot(_700_fa_ct_vpw, _6617);\n    float2 uv0 = 0.5f.xx;\n    if (_6622 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6640 = float2(dot(_700_fa_ct_vpx, _6617), dot(_700_fa_ct_vpy, _6617)) / _6622.xx;\n        float _6648;\n        if (_700_fa_ct_a.y > 0.5f)\n        {\n            _6648 = (_6640.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6648 = 0.5f - (_6640.y * 0.5f);\n        }\n        uv0 = float2((_6640.x * 0.5f) + 0.5f, _6648);\n    }\n    if (_700_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6669 = fa_xm_size(param_2);\n        float2 _6677 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6669);\n        if (fa_screen_tex.Load(int3(int2(_6677), 0)).w > 0.5f)\n        {\n            int _6697 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6720 = abs(dx) > _6697;\n                    bool _6728;\n                    if (!_6720)\n                    {\n                        _6728 = abs(dy) > _6697;\n                    }\n                    else\n                    {\n                        _6728 = _6720;\n                    }\n                    if (_6728)\n                    {\n                        continue;\n                    }\n                    float4 _6749 = fa_screen_tex.Load(int3(int2(clamp(_6677 + float2(float(dx), float(dy)), 0.0f.xx, _6669 - 1.0f.xx)), 0));\n                    if (_6749.w > 0.5f)\n                    {\n                        acc += _6749.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6553 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6564)\n    {\n        float4 _6797 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6559), 1.0f);\n        float _6802 = dot(_700_fa_ct_vpw, _6797);\n        uv = 0.5f.xx;\n        if (_6802 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6819 = float2(dot(_700_fa_ct_vpx, _6797), dot(_700_fa_ct_vpy, _6797)) / _6802.xx;\n            float _6827;\n            if (_700_fa_ct_a.y > 0.5f)\n            {\n                _6827 = (_6819.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6827 = 0.5f - (_6819.y * 0.5f);\n            }\n            uv = float2((_6819.x * 0.5f) + 0.5f, _6827);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_700_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2362_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3321 = int(_2362_fa_shadow_cfg.x + 0.5f);\n    float _3331 = dot(world - _2362_fa_shadow_eye.xyz, _2362_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3336 = _3321 > 0;\n    bool _3345;\n    if (_3336)\n    {\n        int param = _3321 - 1;\n        _3345 = _3331 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3345 = _3336;\n    }\n    if (_3345)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3351 = _3321 > 1;\n        bool _3358;\n        if (_3351)\n        {\n            _3358 = _3331 > _2362_fa_shadow_split.x;\n        }\n        else\n        {\n            _3358 = _3351;\n        }\n        if (_3358)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3364 = _3321 > 2;\n        bool _3371;\n        if (_3364)\n        {\n            _3371 = _3331 > _2362_fa_shadow_split.y;\n        }\n        else\n        {\n            _3371 = _3364;\n        }\n        if (_3371)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3377 = _3321 > 3;\n        bool _3384;\n        if (_3377)\n        {\n            _3384 = _3331 > _2362_fa_shadow_split.z;\n        }\n        else\n        {\n            _3384 = _3377;\n        }\n        if (_3384)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8121 = int2(frag) & int2(3, 3);\n    int _8124 = _8121.x;\n    int _8127 = _8121.y;\n    int _8128 = _8127 & 1;\n    int _8141 = _8127 >> 1;\n    return (float((4 * ((2 * ((_8124 & 1) ^ _8128)) + _8128)) + ((2 * ((_8124 >> 1) ^ _8141)) + _8141)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8164 = _700_fa_retro.z > 0.5f;\n    if (_8164)\n    {\n        float3 param = c;\n        float3 _8169 = fa_linear_to_srgb(param);\n        c = _8169;\n    }\n    float _8174 = exp2(_700_fa_retro.x) - 1.0f;\n    float _8179;\n    if (_700_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8179 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8179 = 0.5f;\n    }\n    c = floor((c * _8174) + _8179.xxx) / _8174.xxx;\n    if (_8164)\n    {\n        float3 param_2 = c;\n        float3 _8205 = fa_srgb_to_linear(param_2);\n        c = _8205;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10676 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10676 = -_10676;\n    }\n    float2 param = fa_uv;\n    float2 _9943 = fa_retro_uv(param);\n    float3 _9953 = normalize(_700_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10689 = { fa_world_pos, _10676, fa_world_tangent, _9943, fa_vertex_color, _9953, gl_FrontFacing };\n    SurfaceInput param_2 = _10689;\n    Surface _9961 = fa_standard_surface(param_2);\n    float3 _10707 = _9961.albedo;\n    float _10708 = _9961.alpha;\n    float3 _10709 = _9961.normal;\n    float _10710 = _9961.metallic;\n    float _10711 = _9961.roughness;\n    float _10712 = _9961.occlusion;\n    float3 _10713 = _9961.emission;\n    float _10714 = _9961.clearcoat;\n    float _10715 = _9961.clearcoat_roughness;\n    float3 _10716 = _9961.sheen_color;\n    float _10717 = _9961.sheen_roughness;\n    float _10718 = _9961.anisotropy;\n    float _10719 = _9961.anisotropy_rotation;\n    float _10720 = _9961.specular;\n    float _10721 = _9961.ior;\n    float3 _10722 = _9961.specular_color;\n    float _10723 = _9961.transmission;\n    float _10724 = _9961.thickness;\n    float3 _10725 = _9961.attenuation_color;\n    float _10726 = _9961.attenuation_distance;\n    float _10727 = _9961.hair;\n    float _10728 = _9961.hair_shift;\n    float _10729 = _9961.hair_secondary_shift;\n    float3 _10730 = _9961.hair_secondary_color;\n    float _10731 = _9961.hair_wrap;\n    float2 _10732 = _9961.hair_flow;\n    SurfaceInput _10697 = { fa_world_pos, _10676, fa_world_tangent, _9943, fa_vertex_color, _9953, gl_FrontFacing };\n    SurfaceInput param_3 = _10697;\n    Surface param_4 = _9961;\n    surface(param_3, param_4);\n    _10707 = param_4.albedo;\n    _10708 = param_4.alpha;\n    _10709 = param_4.normal;\n    _10710 = param_4.metallic;\n    _10711 = param_4.roughness;\n    _10712 = param_4.occlusion;\n    _10713 = param_4.emission;\n    _10714 = param_4.clearcoat;\n    _10715 = param_4.clearcoat_roughness;\n    _10716 = param_4.sheen_color;\n    _10717 = param_4.sheen_roughness;\n    _10718 = param_4.anisotropy;\n    _10719 = param_4.anisotropy_rotation;\n    _10720 = param_4.specular;\n    _10721 = param_4.ior;\n    _10722 = param_4.specular_color;\n    _10723 = param_4.transmission;\n    _10724 = param_4.thickness;\n    _10725 = param_4.attenuation_color;\n    _10726 = param_4.attenuation_distance;\n    _10727 = param_4.hair;\n    _10728 = param_4.hair_shift;\n    _10729 = param_4.hair_secondary_shift;\n    _10730 = param_4.hair_secondary_color;\n    _10731 = param_4.hair_wrap;\n    _10732 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10676;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10707 = param_7;\n    _10709 = param_8;\n    if (_700_fa_emissive.w < 0.5f)\n    {\n        Surface _10838 = { _10707, _10708, _10709, _10710, _10711, _10712, _10713, _10714, _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732 };\n        Surface param_9 = _10838;\n        float3 param_10 = _10676;\n        fa_apply_weather(param_9, param_10);\n        _10707 = param_9.albedo;\n        _10708 = param_9.alpha;\n        _10709 = param_9.normal;\n        _10710 = param_9.metallic;\n        _10711 = param_9.roughness;\n        _10712 = param_9.occlusion;\n        _10713 = param_9.emission;\n        _10714 = param_9.clearcoat;\n        _10715 = param_9.clearcoat_roughness;\n        _10716 = param_9.sheen_color;\n        _10717 = param_9.sheen_roughness;\n        _10718 = param_9.anisotropy;\n        _10719 = param_9.anisotropy_rotation;\n        _10720 = param_9.specular;\n        _10721 = param_9.ior;\n        _10722 = param_9.specular_color;\n        _10723 = param_9.transmission;\n        _10724 = param_9.thickness;\n        _10725 = param_9.attenuation_color;\n        _10726 = param_9.attenuation_distance;\n        _10727 = param_9.hair;\n        _10728 = param_9.hair_shift;\n        _10729 = param_9.hair_secondary_shift;\n        _10730 = param_9.hair_secondary_color;\n        _10731 = param_9.hair_wrap;\n        _10732 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_700_fa_emissive.w > 0.5f)\n    {\n        result = _10707;\n    }\n    else\n    {\n        float3 _10013 = normalize(_10709);\n        float _10020 = clamp(_10710, 0.0f, 1.0f);\n        float _10024 = clamp(_10711, 0.0500000007450580596923828125f, 1.0f);\n        float _10028 = _10024 * _10024;\n        float _10032 = _10028 * _10028;\n        float _10037 = max(dot(_10013, _9953), 9.9999997473787516355514526367188e-05f);\n        float _10043 = 1.0f - _10020;\n        float _10044 = clamp(_10723, 0.0f, 1.0f) * _10043;\n        float3 _10053 = (_10707 * _10043) * (1.0f - _10044);\n        float3 _10060 = lerp(0.039999999105930328369140625f.xxx, _10707, _10020.xxx);\n        float3 f0 = _10060;\n        SurfaceInput _10705 = { fa_world_pos, _10676, fa_world_tangent, _9943, fa_vertex_color, _9953, gl_FrontFacing };\n        SurfaceInput param_11 = _10705;\n        Surface _10891 = { _10707, _10708, _10709, _10710, _10711, _10712, _10713, _10714, _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732 };\n        Surface param_12 = _10891;\n        float3 param_13 = _10013;\n        float3 param_14 = _9953;\n        float param_15 = _10020;\n        float param_16 = _10024;\n        float3 param_17 = _10060;\n        FaLayers _10076 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10013;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10053) * _10712;\n        if (_10076.on)\n        {\n            lit *= _10076.base_scale;\n        }\n        int _10098 = fa_cl_ndir + fa_cl_local;\n        float _10163;\n        for (int ln = 0; ln < _10098; ln++)\n        {\n            int param_19 = ln;\n            int _10111 = fa_cl_light(param_19);\n            int param_20 = _10111;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10111;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10676;\n            LightSample _10127 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10135 = max(dot(_10013, _10127.direction), 0.0f);\n            float _10141 = _10127.attenuation * _10127.shadow;\n            float3 _10146 = normalize(_10127.direction + _9953);\n            float _10151 = max(dot(_10013, _10146), 0.0f);\n            float _10156 = max(dot(_9953, _10146), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10076.on)\n                {\n                    _10163 = _10076.f90;\n                }\n                else\n                {\n                    _10163 = 1.0f;\n                }\n                int param_24 = _10111;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10013;\n                float3 param_27 = _9953;\n                float3 param_28 = _10053;\n                float3 param_29 = f0;\n                float param_30 = _10163;\n                float param_31 = _10024;\n                float param_32 = _10037;\n                float param_33 = _10141;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10076.on)\n                {\n                    FaLayers param_34 = _10076;\n                    float3 param_35 = area;\n                    int param_36 = _10111;\n                    float3 param_37 = _10013;\n                    float3 param_38 = _9953;\n                    float3 param_39 = _10127.direction;\n                    float param_40 = _10037;\n                    float param_41 = _10141;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10076.on)\n                {\n                    FaLayers param_42 = _10076;\n                    float3 param_43 = _10053;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10013;\n                    float3 param_46 = _9953;\n                    float3 param_47 = _10127.direction;\n                    float3 param_48 = _10146;\n                    float param_49 = _10135;\n                    float param_50 = _10037;\n                    float param_51 = _10151;\n                    float param_52 = _10156;\n                    float param_53 = _10028;\n                    float param_54 = _10032;\n                    int param_55 = _10111;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10141));\n                }\n                else\n                {\n                    float _10265 = ((_10151 * _10151) * (_10032 - 1.0f)) + 1.0f;\n                    int param_56 = _10111;\n                    lit += (((_10053 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10156, 5.0f))) * (((_10032 / ((3.1415927410125732421875f * _10265) * _10265)) * (0.5f / max(lerp((2.0f * _10135) * _10037, _10135 + _10037, _10028), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10135))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10135 * _10141));\n                }\n            }\n        }\n        FaLayers param_57 = _10076;\n        float3 param_58 = _10013;\n        float3 param_59 = _9953;\n        float3 param_60 = f0;\n        float param_61 = _10024;\n        float param_62 = _10712;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10044 > 0.0f)\n        {\n            float _10344;\n            if (_10076.on)\n            {\n                _10344 = _10076.f90;\n            }\n            else\n            {\n                _10344 = 1.0f;\n            }\n            float _10352;\n            if (_10076.on)\n            {\n                _10352 = _10076.base_scale;\n            }\n            else\n            {\n                _10352 = 1.0f;\n            }\n            Surface _10918 = { _10707, _10708, _10709, _10710, _10711, _10712, _10713, _10714, _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732 };\n            Surface param_63 = _10918;\n            float3 param_64 = _10013;\n            float3 param_65 = _9953;\n            float param_66 = _10024;\n            float3 param_67 = f0;\n            float param_68 = _10344;\n            float param_69 = _10352;\n            float param_70 = _10044;\n            float param_71 = fa_tr_blend;\n            float3 _10376 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10376;\n        }\n        result = lit;\n    }\n    float3 _10383 = result;\n    float3 _10384 = _10383 + _10713;\n    result = _10384;\n    float3 param_72 = _10384;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10393 = _700_fa_fog.w > 0.0f;\n    bool _10400;\n    if (!_10393)\n    {\n        _10400 = _700_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10400 = _10393;\n    }\n    if (_10400)\n    {\n        float3 _10409 = fa_world_pos - _700_fa_camera_pos.xyz;\n        float _10415 = dot(_10409, _700_fa_fog_c.xyz);\n        bool _10419 = _700_fa_fog_c.w > 0.5f;\n        float _10420;\n        if (_10419)\n        {\n            _10420 = _10415;\n        }\n        else\n        {\n            _10420 = length(_10409);\n        }\n        float _10432 = _10420 - _700_fa_fog_b.x;\n        if (_10432 > 0.0f)\n        {\n            float _10441 = _700_fa_fog.w * _10432;\n            float tau = _10441 * _10441;\n            if (_700_fa_fog_b.y > 0.0f)\n            {\n                float _10457;\n                if (_10419)\n                {\n                    _10457 = fa_world_pos.y - (_700_fa_fog_c.y * _10415);\n                }\n                else\n                {\n                    _10457 = _700_fa_camera_pos.y;\n                }\n                float _10478 = lerp(_10457, fa_world_pos.y, clamp(_700_fa_fog_b.x / _10420, 0.0f, 1.0f));\n                float _10482 = fa_world_pos.y - _10478;\n                float _10487 = _10478 - _700_fa_fog_b.z;\n                float _10492 = fa_world_pos.y - _700_fa_fog_b.z;\n                bool _10495 = _10487 <= 0.0f;\n                bool _10496 = !_10495;\n                bool _10502;\n                if (_10496)\n                {\n                    _10502 = _700_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10502 = _10495;\n                }\n                float _10503;\n                if (_10502)\n                {\n                    _10503 = _700_fa_fog_b.y;\n                }\n                else\n                {\n                    _10503 = _700_fa_fog_b.y * exp(-min(_700_fa_fog_b.w * _10487, 80.0f));\n                }\n                bool _10530;\n                if (_10496)\n                {\n                    _10530 = _700_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10530 = _10495;\n                }\n                float _10531;\n                if (_10530)\n                {\n                    _10531 = _700_fa_fog_b.y * _10487;\n                }\n                else\n                {\n                    _10531 = (_700_fa_fog_b.y * (1.0f - exp(-min(_700_fa_fog_b.w * _10487, 80.0f)))) / _700_fa_fog_b.w;\n                }\n                bool _10556 = _10492 <= 0.0f;\n                bool _10563;\n                if (!_10556)\n                {\n                    _10563 = _700_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10563 = _10556;\n                }\n                float _10564;\n                if (_10563)\n                {\n                    _10564 = _700_fa_fog_b.y * _10492;\n                }\n                else\n                {\n                    _10564 = (_700_fa_fog_b.y * (1.0f - exp(-min(_700_fa_fog_b.w * _10492, 80.0f)))) / _700_fa_fog_b.w;\n                }\n                float _10591;\n                if (abs(_10482) < 0.001000000047497451305389404296875f)\n                {\n                    _10591 = _10503;\n                }\n                else\n                {\n                    _10591 = (_10564 - _10531) / _10482;\n                }\n                tau += (_10432 * max(_10591, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_700_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10420 - _700_fa_retro_b.x) / max(_700_fa_retro_b.y - _700_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _700_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10644 = 1.0f - fa_tr_blend;\n        result /= _10644.xxx;\n        _10708 *= _10644;\n    }\n    if (_700_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10661 = fa_retro_depth(param_74);\n        result = _10661;\n    }\n    fa_frag_color = float4(result, _10708);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_170",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _87_fa_view_proj : packoffset(c0);\n    row_major float4x4 _87_fa_light_vp : packoffset(c4);\n    float4 _87_fa_uv_scale : packoffset(c8);\n    float4 _87_fa_time : packoffset(c9);\n    float4 _87_fa_lm_so : packoffset(c10);\n    float4 _87_fa_retro : packoffset(c11);\n    float4 _87_fa_weather : packoffset(c12);\n    float4 _87_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _193_speed : packoffset(c0);\n    float _193_fa_pad0 : packoffset(c0.y);\n    float _193_fa_pad1 : packoffset(c0.z);\n    float _193_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _344_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _347 = int(_344_fa_skin_info.y);\n    if (_347 < 0)\n    {\n        return;\n    }\n    int param = _347;\n    float4 _356 = fa_pal_texel(param);\n    int _362 = min(int(_356.x), 64);\n    int _366 = int(_356.y);\n    int _371 = max(int(_356.z), 1);\n    int _375 = int(_356.w);\n    int _378 = _375 & 1;\n    int _379 = 1 + _378;\n    int _383 = _379 + ((_375 >> 1) & 1);\n    if (gl_VertexIndex >= _366)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _423;\n    for (int i = 0; i < _362; i++)\n    {\n        int param_1 = (_347 + 1) + (i >> 1);\n        float4 _418 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _423 = _418.xy;\n        }\n        else\n        {\n            _423 = _418.zw;\n        }\n        int _441 = ((int(_423.x) * _366) + gl_VertexIndex) * _383;\n        int param_2 = _441;\n        int param_3 = _371;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _423.y);\n        if (shading)\n        {\n            if (_378 != 0)\n            {\n                int param_4 = _441 + 1;\n                int param_5 = _371;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _423.y);\n            }\n            if ((_375 & 2) != 0)\n            {\n                int param_6 = _441 + _379;\n                int param_7 = _371;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _423.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _500 = tangent;\n    float3 _502 = _500.xyz + dt;\n    tangent.x = _502.x;\n    tangent.y = _502.y;\n    tangent.z = _502.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _686 = { mul(float4(position, 1.0f), model).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _87_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _686;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_87_fa_time.x * _193_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _95 = _87_fa_retro.x > 0.0f;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0f;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87_fa_retro.x * _87_fa_retro.y, _87_fa_retro.x) * 0.5f;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / _120.xx) * _116) + 0.5f.xx) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _144;\n    if (_87_fa_retro.z > 0.5f)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _534 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _690 = _534.uv;\n    VertexData param_6 = _534;\n    vertex(param_6);\n    _690 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _87_fa_view_proj);\n    float4 _567 = fa_retro_snap(param_7);\n    float2 param_8 = _690;\n    float4 param_9 = _567;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _567;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_87",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_193",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_344",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _74_fa_view_proj : packoffset(c0);\n    row_major float4x4 _74_fa_light_vp : packoffset(c4);\n    float4 _74_fa_uv_scale : packoffset(c8);\n    float4 _74_fa_time : packoffset(c9);\n    float4 _74_fa_lm_so : packoffset(c10);\n    float4 _74_fa_retro : packoffset(c11);\n    float4 _74_fa_weather : packoffset(c12);\n    float4 _74_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _180_speed : packoffset(c0);\n    float _180_fa_pad0 : packoffset(c0.y);\n    float _180_fa_pad1 : packoffset(c0.z);\n    float _180_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _325_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_325_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _354 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _354;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _354 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _354 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _597 = { mul(float4(position, 1.0f), model).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * _74_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _597;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_74_fa_time.x * _180_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _82 = _74_fa_retro.x > 0.0f;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0f;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74_fa_retro.x * _74_fa_retro.y, _74_fa_retro.x) * 0.5f;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / _107.xx) * _103) + 0.5f.xx) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _131;\n    if (_74_fa_retro.z > 0.5f)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _448 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _601 = _448.uv;\n    VertexData param_6 = _448;\n    vertex(param_6);\n    _601 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _74_fa_view_proj);\n    float4 _481 = fa_retro_snap(param_7);\n    float2 param_8 = _601;\n    float4 param_9 = _481;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _481;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _562 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_562, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_74",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_180",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_325",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _199_speed : packoffset(c0);\n    float _199_fa_pad0 : packoffset(c0.y);\n    float _199_fa_pad1 : packoffset(c0.z);\n    float _199_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _344_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _472 = int(_344_fa_skin_info.y);\n    if (_472 < 0)\n    {\n        return;\n    }\n    int param = _472;\n    float4 _481 = fa_pal_texel(param);\n    int _487 = min(int(_481.x), 64);\n    int _491 = int(_481.y);\n    int _496 = max(int(_481.z), 1);\n    int _500 = int(_481.w);\n    int _503 = _500 & 1;\n    int _504 = 1 + _503;\n    int _508 = _504 + ((_500 >> 1) & 1);\n    if (gl_VertexIndex >= _491)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _548;\n    for (int i = 0; i < _487; i++)\n    {\n        int param_1 = (_472 + 1) + (i >> 1);\n        float4 _543 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _548 = _543.xy;\n        }\n        else\n        {\n            _548 = _543.zw;\n        }\n        int _566 = ((int(_548.x) * _491) + gl_VertexIndex) * _508;\n        int param_2 = _566;\n        int param_3 = _496;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _548.y);\n        if (shading)\n        {\n            if (_503 != 0)\n            {\n                int param_4 = _566 + 1;\n                int param_5 = _496;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _548.y);\n            }\n            if ((_500 & 2) != 0)\n            {\n                int param_6 = _566 + _504;\n                int param_7 = _496;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _548.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _625 = tangent;\n    float3 _627 = _625.xyz + dt;\n    tangent.x = _627.x;\n    tangent.y = _627.y;\n    tangent.z = _627.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_344_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _373 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _373;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _373 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _373 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _235 = cross(model[1].xyz, model[2].xyz);\n    float _239 = (dot(model[0].xyz, _235) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _823 = { mul(float4(position, 1.0f), model).xyz, (((_235 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _239, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _239), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _823;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_93_fa_time.x * _199_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _101 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _659 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _827 = _659.uv;\n    VertexData param_6 = _659;\n    vertex(param_6);\n    _827 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _93_fa_view_proj);\n    float4 _692 = fa_retro_snap(param_7);\n    float2 param_8 = _827;\n    float4 param_9 = _692;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _692;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _793 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_793, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_199",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_344",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _80_fa_view_proj : packoffset(c0);\n    row_major float4x4 _80_fa_light_vp : packoffset(c4);\n    float4 _80_fa_uv_scale : packoffset(c8);\n    float4 _80_fa_time : packoffset(c9);\n    float4 _80_fa_lm_so : packoffset(c10);\n    float4 _80_fa_retro : packoffset(c11);\n    float4 _80_fa_weather : packoffset(c12);\n    float4 _80_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _193_speed : packoffset(c0);\n    float _193_fa_pad0 : packoffset(c0.y);\n    float _193_fa_pad1 : packoffset(c0.z);\n    float _193_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _360_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _360_fa_vel_prev_vp : packoffset(c4);\n    float4 _360_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _80_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _623 = { mul(float4(position, 1.0f), model).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _80_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _623;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _193_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _80_fa_retro.x > 0.0f;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0f;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80_fa_retro.x * _80_fa_retro.y, _80_fa_retro.x) * 0.5f;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / _113.xx) * _109) + 0.5f.xx) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _137;\n    if (_80_fa_retro.z > 0.5f)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = _360_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _627 = _379.uv;\n    VertexData param_6 = _379;\n    vertex(param_6);\n    _627 = param_6.uv;\n    float4 _394 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_394, _80_fa_view_proj);\n    float4 _415 = fa_retro_snap(param_7);\n    float2 param_8 = _627;\n    float4 param_9 = _415;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_394, _80_fa_light_vp).z;\n    fa_pre_r0 = float3(_80_fa_light_vp[0].x, _80_fa_light_vp[1].x, _80_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80_fa_light_vp[0].y, _80_fa_light_vp[1].y, _80_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80_fa_light_vp[0].z, _80_fa_light_vp[1].z, _80_fa_light_vp[2].z);\n    gl_Position = _415;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_364)\n    {\n        fa_vtime.x = _360_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_394, _360_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _360_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n    float4 _194_fa_weather : packoffset(c58);\n    float4 _194_fa_weather2 : packoffset(c59);\n    float4 _194_fa_weather3 : packoffset(c60);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _938 = base_t;\n    _938.x = _253.x;\n    _938.y = _253.y;\n    _938.z = _253.z;\n    base_t = _938;\n    float4 _269 = (_938 * _194_fa_base_color) * i.vertex_color;\n    float3 _881 = i.world_normal;\n    float2 _904 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _904 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _946 = _332;\n            _946.x = _334.x;\n            _946.y = _334.y;\n            m = _946;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _946;\n            _881 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _949 = mrt;\n    _949.x = _365.x;\n    _949.y = _365.y;\n    _949.z = _365.z;\n    mrt = _949;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _886 = _194_fa_layers_a.x;\n    float _887 = _194_fa_layers_a.y;\n    float _890 = _194_fa_layers_a.z;\n    float _889 = _194_fa_layers_b.w;\n    float _892 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _886 *= _409.y;\n            _887 *= _409.z;\n            _889 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _890 *= mrt.x;\n            _892 *= mrt.w;\n        }\n    }\n    Surface _931 = { _269.xyz, _269.w, _881, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _886, _887, _194_fa_layers_b.xyz, _889, _890, _194_fa_layers_a.w, _892, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _904 };\n    return _931;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _752 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _752 = -_752;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _765 = { fa_world_pos, _752, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _765;\n    SurfaceInput _773 = { fa_world_pos, _752, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _773;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_80",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_193",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_360",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _110_fa_view_proj : packoffset(c0);\n    row_major float4x4 _110_fa_light_vp : packoffset(c4);\n    float4 _110_fa_uv_scale : packoffset(c8);\n    float4 _110_fa_time : packoffset(c9);\n    float4 _110_fa_lm_so : packoffset(c10);\n    float4 _110_fa_retro : packoffset(c11);\n    float4 _110_fa_weather : packoffset(c12);\n    float4 _110_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _221_speed : packoffset(c0);\n    float _221_fa_pad0 : packoffset(c0.y);\n    float _221_fa_pad1 : packoffset(c0.z);\n    float _221_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _371_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _755_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _755_fa_vel_prev_vp : packoffset(c4);\n    float4 _755_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _374 = int(_371_fa_skin_info.y);\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexIndex >= _393)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexIndex) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _110_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _257 = cross(model[1].xyz, model[2].xyz);\n    float _261 = (dot(model[0].xyz, _257) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1034 = { mul(float4(position, 1.0f), model).xyz, (((_257 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _261, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _261), texcoord0 * _110_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1034;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _221_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _117 = _110_fa_retro.x > 0.0f;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0f;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110_fa_retro.x * _110_fa_retro.y, _110_fa_retro.x) * 0.5f;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / _142.xx) * _138) + 0.5f.xx) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _166;\n    if (_110_fa_retro.z > 0.5f)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _556 = fa_pal_texel(param);\n    int _561 = min(int(_556.x), 64);\n    int _565 = int(_556.y);\n    int _570 = max(int(_556.z), 1);\n    int _574 = int(_556.w);\n    int _582 = (1 + (_574 & 1)) + ((_574 >> 1) & 1);\n    if (gl_VertexIndex >= _565)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _613;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _608 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _613 = _608.xy;\n        }\n        else\n        {\n            _613 = _608.zw;\n        }\n        int param_2 = ((int(_613.x) * _565) + gl_VertexIndex) * _582;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _613.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _649 = int(_371_fa_skin_info.z);\n    if (_649 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _649;\n    int param_1 = int(_371_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _759;\n    if (has_prev)\n    {\n        _759 = _755_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _759 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _774 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1038 = _774.uv;\n    VertexData param_6 = _774;\n    vertex(param_6);\n    _1038 = param_6.uv;\n    float4 _789 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_789, _110_fa_view_proj);\n    float4 _810 = fa_retro_snap(param_7);\n    float2 param_8 = _1038;\n    float4 param_9 = _810;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_789, _110_fa_light_vp).z;\n    fa_pre_r0 = float3(_110_fa_light_vp[0].x, _110_fa_light_vp[1].x, _110_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110_fa_light_vp[0].y, _110_fa_light_vp[1].y, _110_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110_fa_light_vp[0].z, _110_fa_light_vp[1].z, _110_fa_light_vp[2].z);\n    gl_Position = _810;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_759)\n    {\n        fa_vtime.x = _755_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_789, _755_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _755_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_221",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_371",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_755",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _100_fa_view_proj : packoffset(c0);\n    row_major float4x4 _100_fa_light_vp : packoffset(c4);\n    float4 _100_fa_uv_scale : packoffset(c8);\n    float4 _100_fa_time : packoffset(c9);\n    float4 _100_fa_lm_so : packoffset(c10);\n    float4 _100_fa_retro : packoffset(c11);\n    float4 _100_fa_weather : packoffset(c12);\n    float4 _100_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _211_speed : packoffset(c0);\n    float _211_fa_pad0 : packoffset(c0.y);\n    float _211_fa_pad1 : packoffset(c0.z);\n    float _211_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _355_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _641_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _641_fa_vel_prev_vp : packoffset(c4);\n    float4 _641_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_355_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _100_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _929 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _100_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _929;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _211_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _100_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100_fa_retro.x * _100_fa_retro.y, _100_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_100_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_355_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _503 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _503;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _503 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _503 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _831 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_831, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _645;\n    if (has_prev)\n    {\n        _645 = _641_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _645 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _660 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _933 = _660.uv;\n    VertexData param_6 = _660;\n    vertex(param_6);\n    _933 = param_6.uv;\n    float4 _675 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_675, _100_fa_view_proj);\n    float4 _696 = fa_retro_snap(param_7);\n    float2 param_8 = _933;\n    float4 param_9 = _696;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_675, _100_fa_light_vp).z;\n    fa_pre_r0 = float3(_100_fa_light_vp[0].x, _100_fa_light_vp[1].x, _100_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100_fa_light_vp[0].y, _100_fa_light_vp[1].y, _100_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100_fa_light_vp[0].z, _100_fa_light_vp[1].z, _100_fa_light_vp[2].z);\n    gl_Position = _696;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_645)\n    {\n        fa_vtime.x = _641_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_675, _641_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _641_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _891 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_891, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_100",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_211",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_355",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_641",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _124_fa_view_proj : packoffset(c0);\n    row_major float4x4 _124_fa_light_vp : packoffset(c4);\n    float4 _124_fa_uv_scale : packoffset(c8);\n    float4 _124_fa_time : packoffset(c9);\n    float4 _124_fa_lm_so : packoffset(c10);\n    float4 _124_fa_retro : packoffset(c11);\n    float4 _124_fa_weather : packoffset(c12);\n    float4 _124_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _235_speed : packoffset(c0);\n    float _235_fa_pad0 : packoffset(c0.y);\n    float _235_fa_pad1 : packoffset(c0.z);\n    float _235_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _379_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1002_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1002_fa_vel_prev_vp : packoffset(c4);\n    float4 _1002_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _626 = int(_379_fa_skin_info.y);\n    if (_626 < 0)\n    {\n        return;\n    }\n    int param = _626;\n    float4 _635 = fa_pal_texel(param);\n    int _641 = min(int(_635.x), 64);\n    int _645 = int(_635.y);\n    int _650 = max(int(_635.z), 1);\n    int _654 = int(_635.w);\n    int _657 = _654 & 1;\n    int _658 = 1 + _657;\n    int _662 = _658 + ((_654 >> 1) & 1);\n    if (gl_VertexIndex >= _645)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _702;\n    for (int i = 0; i < _641; i++)\n    {\n        int param_1 = (_626 + 1) + (i >> 1);\n        float4 _697 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int _720 = ((int(_702.x) * _645) + gl_VertexIndex) * _662;\n        int param_2 = _720;\n        int param_3 = _650;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _702.y);\n        if (shading)\n        {\n            if (_657 != 0)\n            {\n                int param_4 = _720 + 1;\n                int param_5 = _650;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _702.y);\n            }\n            if ((_654 & 2) != 0)\n            {\n                int param_6 = _720 + _658;\n                int param_7 = _650;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _702.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _779 = tangent;\n    float3 _781 = _779.xyz + dt;\n    tangent.x = _781.x;\n    tangent.y = _781.y;\n    tangent.z = _781.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_379_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _407 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _407;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _407 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _407 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _124_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _271 = cross(model[1].xyz, model[2].xyz);\n    float _275 = (dot(model[0].xyz, _271) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1307 = { mul(float4(position, 1.0f), model).xyz, (((_271 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _275, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _275), texcoord0 * _124_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1307;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _235_speed);\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _131 = _124_fa_retro.x > 0.0f;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0f;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124_fa_retro.x * _124_fa_retro.y, _124_fa_retro.x) * 0.5f;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / _156.xx) * _152) + 0.5f.xx) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _180;\n    if (_124_fa_retro.z > 0.5f)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_379_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _527 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _527;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _527 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _527 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _808 = fa_pal_texel(param);\n    int _813 = min(int(_808.x), 64);\n    int _817 = int(_808.y);\n    int _822 = max(int(_808.z), 1);\n    int _826 = int(_808.w);\n    int _834 = (1 + (_826 & 1)) + ((_826 >> 1) & 1);\n    if (gl_VertexIndex >= _817)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _865;\n    for (int i = 0; i < _813; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _860 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _865 = _860.xy;\n        }\n        else\n        {\n            _865 = _860.zw;\n        }\n        int param_2 = ((int(_865.x) * _817) + gl_VertexIndex) * _834;\n        int param_3 = _822;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _865.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _901 = int(_379_fa_skin_info.z);\n    if (_901 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _901;\n    int param_1 = int(_379_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1191 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1191, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1006;\n    if (has_prev)\n    {\n        _1006 = _1002_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1006 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1021 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1311 = _1021.uv;\n    VertexData param_6 = _1021;\n    vertex(param_6);\n    _1311 = param_6.uv;\n    float4 _1036 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_1036, _124_fa_view_proj);\n    float4 _1057 = fa_retro_snap(param_7);\n    float2 param_8 = _1311;\n    float4 param_9 = _1057;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_1036, _124_fa_light_vp).z;\n    fa_pre_r0 = float3(_124_fa_light_vp[0].x, _124_fa_light_vp[1].x, _124_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124_fa_light_vp[0].y, _124_fa_light_vp[1].y, _124_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124_fa_light_vp[0].z, _124_fa_light_vp[1].z, _124_fa_light_vp[2].z);\n    gl_Position = _1057;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1006)\n    {\n        fa_vtime.x = _1002_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1036, _1002_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1002_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1273 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1273, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_124",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_235",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_379",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1002",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _79_fa_view_proj : packoffset(c0);\n    row_major float4x4 _79_fa_light_vp : packoffset(c4);\n    float4 _79_fa_uv_scale : packoffset(c8);\n    float4 _79_fa_time : packoffset(c9);\n    float4 _79_fa_lm_so : packoffset(c10);\n    float4 _79_fa_retro : packoffset(c11);\n    float4 _79_fa_weather : packoffset(c12);\n    float4 _79_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _88_speed : packoffset(c0);\n    float _88_fa_pad0 : packoffset(c0.y);\n    float _88_fa_pad1 : packoffset(c0.z);\n    float _88_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _339 = { mul(float4(position, 1.0f), model).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _79_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _339;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_79_fa_time.x * _88_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _79_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "static float4 gl_FragCoord;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nvoid frag_main()\n{\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_79",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "hlsl_register_b_n": 4
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _102_fa_view_proj : packoffset(c0);\n    row_major float4x4 _102_fa_light_vp : packoffset(c4);\n    float4 _102_fa_uv_scale : packoffset(c8);\n    float4 _102_fa_time : packoffset(c9);\n    float4 _102_fa_lm_so : packoffset(c10);\n    float4 _102_fa_retro : packoffset(c11);\n    float4 _102_fa_weather : packoffset(c12);\n    float4 _102_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _111_speed : packoffset(c0);\n    float _111_fa_pad0 : packoffset(c0.y);\n    float _111_fa_pad1 : packoffset(c0.z);\n    float _111_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _267_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _270 = int(_267_fa_skin_info.y);\n    if (_270 < 0)\n    {\n        return;\n    }\n    int param = _270;\n    float4 _279 = fa_pal_texel(param);\n    int _285 = min(int(_279.x), 64);\n    int _289 = int(_279.y);\n    int _294 = max(int(_279.z), 1);\n    int _298 = int(_279.w);\n    int _301 = _298 & 1;\n    int _302 = 1 + _301;\n    int _306 = _302 + ((_298 >> 1) & 1);\n    if (gl_VertexIndex >= _289)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _346;\n    for (int i = 0; i < _285; i++)\n    {\n        int param_1 = (_270 + 1) + (i >> 1);\n        float4 _341 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _346 = _341.xy;\n        }\n        else\n        {\n            _346 = _341.zw;\n        }\n        int _364 = ((int(_346.x) * _289) + gl_VertexIndex) * _306;\n        int param_2 = _364;\n        int param_3 = _294;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _346.y);\n        if (shading)\n        {\n            if (_301 != 0)\n            {\n                int param_4 = _364 + 1;\n                int param_5 = _294;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _346.y);\n            }\n            if ((_298 & 2) != 0)\n            {\n                int param_6 = _364 + _302;\n                int param_7 = _294;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _346.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _423 = tangent;\n    float3 _425 = _423.xyz + dt;\n    tangent.x = _425.x;\n    tangent.y = _425.y;\n    tangent.z = _425.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _595 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _102_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _595;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_102_fa_time.x * _111_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _102_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_102",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_111",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_267",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _98_speed : packoffset(c0);\n    float _98_fa_pad0 : packoffset(c0.y);\n    float _98_fa_pad1 : packoffset(c0.z);\n    float _98_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _248_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_248_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _277 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _277;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _277 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _277 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _134 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _134) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _505 = { mul(float4(position, 1.0f), model).xyz, (((_134 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _505;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_89_fa_time.x * _98_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _424 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_424, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _89_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_89",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_98",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_248",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _117_speed : packoffset(c0);\n    float _117_fa_pad0 : packoffset(c0.y);\n    float _117_fa_pad1 : packoffset(c0.z);\n    float _117_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _267_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_267_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _296 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _296;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _296 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _296 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _395 = int(_267_fa_skin_info.y);\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    float4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexIndex >= _414)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        float4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexIndex) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _548 = tangent;\n    float3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _153 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _153) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _732 = { mul(float4(position, 1.0f), model).xyz, (((_153 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _732;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_108_fa_time.x * _117_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _635 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_635, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _108_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_108",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_117",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_267",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
