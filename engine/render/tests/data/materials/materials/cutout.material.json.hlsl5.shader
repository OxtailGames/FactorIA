{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "c7eb909ca971d30e34123fd377107ddde5a97932432a789e107062b226d76f43",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n    float4 _57_fa_wind_a : packoffset(c14);\n    float4 _57_fa_wind_b : packoffset(c15);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _421 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _421;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _428 = _278.world_pos;\n    fa_world_pos = _428;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 _305 = mul(float4(_428, 1.0f), _57_fa_view_proj);\n    float4 clip = _305;\n    float4 param_6 = _305;\n    float4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5031[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _689_fa_camera_pos : packoffset(c0);\n    float4 _689_fa_ambient : packoffset(c1);\n    float4 _689_fa_base_color : packoffset(c2);\n    float4 _689_fa_emissive : packoffset(c3);\n    float4 _689_fa_model_emissive : packoffset(c4);\n    float4 _689_fa_pbr : packoffset(c5);\n    float4 _689_fa_maps : packoffset(c6);\n    float4 _689_fa_fog : packoffset(c7);\n    float4 _689_fa_fog_b : packoffset(c8);\n    float4 _689_fa_fog_c : packoffset(c9);\n    float4 _689_fa_counts : packoffset(c10);\n    float4 _689_fa_env_sky : packoffset(c11);\n    float4 _689_fa_env_horizon : packoffset(c12);\n    float4 _689_fa_time : packoffset(c13);\n    float4 _689_fa_cl_vpx : packoffset(c14);\n    float4 _689_fa_cl_vpy : packoffset(c15);\n    float4 _689_fa_cl_vpw : packoffset(c16);\n    float4 _689_fa_cl_fwd : packoffset(c17);\n    float4 _689_fa_cl_grid : packoffset(c18);\n    float4 _689_fa_cl_info : packoffset(c19);\n    float4 _689_fa_layers_a : packoffset(c20);\n    float4 _689_fa_layers_b : packoffset(c21);\n    float4 _689_fa_layers_c : packoffset(c22);\n    float4 _689_fa_layers_d : packoffset(c23);\n    float4 _689_fa_ct_a : packoffset(c24);\n    float4 _689_fa_ct_b : packoffset(c25);\n    float4 _689_fa_ct_vpx : packoffset(c26);\n    float4 _689_fa_ct_vpy : packoffset(c27);\n    float4 _689_fa_ct_vpw : packoffset(c28);\n    float4 _689_fa_ct_fwd : packoffset(c29);\n    float4 _689_fa_tr_a : packoffset(c30);\n    float4 _689_fa_tr_b : packoffset(c31);\n    float4 _689_fa_probe_sh[9] : packoffset(c32);\n    float4 _689_fa_atlas : packoffset(c41);\n    float4 _689_fa_rpa_tile : packoffset(c42);\n    float4 _689_fa_rpa_pos : packoffset(c43);\n    float4 _689_fa_rpa_bx : packoffset(c44);\n    float4 _689_fa_rpa_by : packoffset(c45);\n    float4 _689_fa_rpa_bz : packoffset(c46);\n    float4 _689_fa_rpb_tile : packoffset(c47);\n    float4 _689_fa_rpb_pos : packoffset(c48);\n    float4 _689_fa_rpb_bx : packoffset(c49);\n    float4 _689_fa_rpb_by : packoffset(c50);\n    float4 _689_fa_rpb_bz : packoffset(c51);\n    float4 _689_fa_gi : packoffset(c52);\n    float4 _689_fa_gi_px : packoffset(c53);\n    float4 _689_fa_retro : packoffset(c54);\n    float4 _689_fa_retro_b : packoffset(c55);\n    float4 _689_fa_layers_e : packoffset(c56);\n    float4 _689_fa_layers_f : packoffset(c57);\n    float4 _689_fa_leaf_a : packoffset(c58);\n    float4 _689_fa_leaf_b : packoffset(c59);\n    float4 _689_fa_weather : packoffset(c60);\n    float4 _689_fa_weather2 : packoffset(c61);\n    float4 _689_fa_weather3 : packoffset(c62);\n    float4 _689_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2421_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2421_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2421_fa_shadow_info[4] : packoffset(c20);\n    float4 _2421_fa_shadow_split : packoffset(c24);\n    float4 _2421_fa_shadow_cfg : packoffset(c25);\n    float4 _2421_fa_shadow_bias : packoffset(c26);\n    float4 _2421_fa_shadow_eye : packoffset(c27);\n    float4 _2421_fa_shadow_fwd : packoffset(c28);\n    float4 _2421_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8163_alphaCutoff : packoffset(c0);\n    float _8163_fa_pad0 : packoffset(c0.y);\n    float _8163_fa_pad1 : packoffset(c0.z);\n    float _8163_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8225;\n    if (_689_fa_retro_b.z > 0.5f)\n    {\n        _8225 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8225 = uv;\n    }\n    return _8225;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1703 = _689_fa_cl_info.x < 0.0f;\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = _689_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    bool _1718;\n    if (!_1710)\n    {\n        _1718 = _689_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1718 = _1710;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = _689_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    bool _1732;\n    if (!_1725)\n    {\n        _1732 = _689_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1732 = _1725;\n    }\n    if (_1732)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1742 = float4(world_pos, 1.0f);\n    float _1748 = dot(_689_fa_cl_vpw, _1742);\n    if (!(_1748 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1770 = float2(dot(_689_fa_cl_vpx, _1742), dot(_689_fa_cl_vpy, _1742)) / _1748.xx;\n    int _1774 = int(_689_fa_cl_grid.x);\n    int _1778 = int(_689_fa_cl_grid.y);\n    int param = (int(_689_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_689_fa_cl_fwd.xyz, world_pos) + _689_fa_cl_fwd.w, _689_fa_cl_grid.w) / _689_fa_cl_grid.w) * _689_fa_cl_grid.z)), 0, int(_689_fa_cl_info.y) - 1) * _1778) + clamp(int(floor(((_1770.y * 0.5f) + 0.5f) * _689_fa_cl_grid.y)), 0, _1778 - 1)) * _1774)) + clamp(int(floor(((_1770.x * 0.5f) + 0.5f) * _689_fa_cl_grid.x)), 0, _1774 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1854 = fa_cluster_texel(param);\n    return int2(int(_1854.x), int(_1854.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6960 = dot(_689_fa_ct_fwd.xyz, world_pos) + _689_fa_ct_fwd.w;\n    float _6963 = fwidth(_6960);\n    bool _6966 = _689_fa_ct_b.y > 0.5f;\n    bool _6973;\n    if (!_6966)\n    {\n        _6973 = _689_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6973 = _6966;\n    }\n    if (_6973)\n    {\n        fa_rt_slope = min(1.5f * _6963, 0.100000001490116119384765625f * _6960);\n    }\n    fa_cl_ndir = int(_689_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6989 = fa_cluster_lookup(param);\n    fa_cl_slot = _6989.x;\n    fa_cl_local = _6989.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8209 = fa_linear_to_srgb(param);\n        c = _8209;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8217 = fa_srgb_to_linear(param_1);\n            c = _8217;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _605;\n    if (i.front_facing)\n    {\n        _605 = i.world_normal;\n    }\n    else\n    {\n        _605 = -i.world_normal;\n    }\n    float3 _629 = normalize(i.world_tangent.xyz - (_605 * dot(_605, i.world_tangent.xyz)));\n    float3 _656 = normalize(((_629 * m.x) + ((cross(_605, _629) * i.world_tangent.w) * m.y)) + (_605 * m.z));\n    float3 _659;\n    if (i.front_facing)\n    {\n        _659 = _656;\n    }\n    else\n    {\n        _659 = -_656;\n    }\n    return _659;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param = _689_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8357 = fa_tex_fix(param_2, param_3);\n    float4 _11704 = base_t;\n    _11704.x = _8357.x;\n    _11704.y = _8357.y;\n    _11704.z = _8357.z;\n    base_t = _11704;\n    float4 _8371 = (_11704 * _689_fa_base_color) * i.vertex_color;\n    float3 _11431 = i.world_normal;\n    float2 _11454 = 0.0f.xx;\n    if (_689_fa_maps.z > 0.5f)\n    {\n        float param_4 = _689_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8406 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8406 * 2.0f) - 1.0f.xxx;\n        bool _8413 = _689_fa_layers_f.w > 0.5f;\n        bool _8420;\n        if (_8413)\n        {\n            _8420 = _689_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8420 = _8413;\n        }\n        if (_8420)\n        {\n            _11454 = m.xy;\n        }\n        else\n        {\n            float3 _8429 = m;\n            float2 _8431 = _8429.xy * _689_fa_maps.x;\n            float3 _11712 = _8429;\n            _11712.x = _8431.x;\n            _11712.y = _8431.y;\n            m = _11712;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11712;\n            _11431 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param_10 = _689_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8461 = fa_tex_fix(param_12, param_13);\n    float4 _11715 = mrt;\n    _11715.x = _8461.x;\n    _11715.y = _8461.y;\n    _11715.z = _8461.z;\n    mrt = _11715;\n    float4 _8491 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w);\n    float param_14 = _689_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8491.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8502 = fa_tex_fix(param_16, param_17);\n    float param_18 = _689_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _689_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8534 = fa_tex_fix(param_20, param_21);\n    float _11436 = _689_fa_layers_a.x;\n    float _11437 = _689_fa_layers_a.y;\n    float _11440 = _689_fa_layers_a.z;\n    float _11439 = _689_fa_layers_b.w;\n    float _11442 = _689_fa_layers_c.x;\n    if (_689_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_689_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11436 *= _8502.y;\n            _11437 *= _8502.z;\n            _11439 *= _8491.w;\n        }\n        if (_689_fa_layers_c.z > 1.5f)\n        {\n            _11440 *= mrt.x;\n            _11442 *= mrt.w;\n        }\n    }\n    Surface _11481 = { _8371.xyz, _8371.w, _11431, clamp(_689_fa_pbr.x * _8461.z, 0.0f, 1.0f), clamp(_689_fa_pbr.y * _8461.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_689_fa_maps.y * (_8502.x - 1.0f)), _689_fa_emissive.xyz + (_689_fa_model_emissive.xyz * _8534), _11436, _11437, _689_fa_layers_b.xyz, _11439, _11440, _689_fa_layers_a.w, _11442, _689_fa_layers_c.y, _689_fa_layers_d.xyz, _689_fa_tr_a.x, _689_fa_tr_a.y, _689_fa_tr_b.xyz, _689_fa_tr_a.z, _689_fa_layers_e.x, _689_fa_layers_e.y, _689_fa_layers_e.z, _689_fa_layers_f.xyz, _689_fa_layers_e.w, _11454 };\n    return _11481;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1934 = rect.zw - rect.xy;\n    float2 _1938 = _1934 * atlas;\n    float2 _1942 = ddx * _1938;\n    float2 _1946 = ddy * _1938;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1934), clamp(0.5f * log2(max(max(dot(_1942, _1942), dot(_1946, _1946)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1979 = _689_fa_counts.y < 0.5f;\n    bool _1986;\n    if (!_1979)\n    {\n        _1986 = _689_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1986 = _1979;\n    }\n    if (_1986)\n    {\n        return;\n    }\n    float3 _1992 = ddx(world_pos);\n    float3 _1995 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1999 = fa_cluster_texel(param);\n    int _2003 = int(_1999.w);\n    if (_2003 < 1)\n    {\n        return;\n    }\n    int _2013 = int(_689_fa_counts.y + 0.5f);\n    int param_1 = _2013;\n    float4 _2017 = fa_light_texel(param_1);\n    float2 _2020 = _2017.yz;\n    int _2024 = int(_2017.w);\n    int param_2 = _2013 + 1;\n    float4 _2029 = fa_light_texel(param_2);\n    float _2030 = _2029.x;\n    int _2036 = int(_689_fa_counts.w + 0.5f) - 1;\n    int _2040 = int(_1999.z);\n    float3 _2305;\n    for (int k = 0; k < _2003; k++)\n    {\n        int _2053 = _2040 + k;\n        int param_3 = _2024 + (_2053 >> 2);\n        int _2070 = (_2013 + 2) + (int(fa_light_texel(param_3)[_2053 & 3]) * 7);\n        int param_4 = _2070 + 6;\n        float4 _2075 = fa_light_texel(param_4);\n        if (((int(_2075.w + 0.5f) >> _2036) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2070;\n        float4 _2090 = fa_light_texel(param_5);\n        int param_6 = _2070 + 1;\n        float4 _2095 = fa_light_texel(param_6);\n        int param_7 = _2070 + 2;\n        float4 _2100 = fa_light_texel(param_7);\n        float3 _2103 = _2090.xyz;\n        float _2108 = dot(_2103, world_pos) + _2090.w;\n        float3 _2110 = _2095.xyz;\n        float _2115 = dot(_2110, world_pos) + _2095.w;\n        float3 _2117 = _2100.xyz;\n        float _2122 = dot(_2117, world_pos) + _2100.w;\n        bool _2127 = abs(_2108) > 0.5f;\n        bool _2135;\n        if (!_2127)\n        {\n            _2135 = abs(_2115) > 0.5f;\n        }\n        else\n        {\n            _2135 = _2127;\n        }\n        bool _2143;\n        if (!_2135)\n        {\n            _2143 = abs(_2122) > 0.5f;\n        }\n        else\n        {\n            _2143 = _2135;\n        }\n        if (_2143)\n        {\n            continue;\n        }\n        float _2158 = clamp(dot(geo_normal, normalize(_2117)) * _2075.z, 0.0f, 1.0f);\n        if (_2158 <= 0.0f)\n        {\n            continue;\n        }\n        float _2178 = (clamp((0.5f - abs(_2122)) * 10.0f, 0.0f, 1.0f) * _2158) * _2075.x;\n        float2 _2186 = float2(_2108 + 0.5f, 0.5f - _2115);\n        float2 _2196 = float2(dot(_2103, _1992), dot(_2110, _1992));\n        float2 _2206 = float2(dot(_2103, _1995), dot(_2110, _1995));\n        int param_8 = _2070 + 5;\n        float4 _2211 = fa_light_texel(param_8);\n        int param_9 = _2070 + 3;\n        float4 _2216 = fa_light_texel(param_9);\n        int param_10 = _2070 + 4;\n        float4 _2221 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2211.xyz;\n        bool _2231 = _2216.z > _2216.x;\n        if (_2231)\n        {\n            float4 param_11 = _2216;\n            float2 param_12 = _2186;\n            float2 param_13 = _2020;\n            float2 param_14 = _2196;\n            float2 param_15 = _2206;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2030 > 0.5f) && (_2030 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2257 = fa_dc_to_linear(param_16);\n                float4 _11531 = tx;\n                _11531.x = _2257.x;\n                _11531.y = _2257.y;\n                _11531.z = _2257.z;\n                tx = _11531;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2178 * tex_a) * _2211.w, 0.0f, 1.0f).xxx);\n        if (_2221.z > _2221.x)\n        {\n            float4 param_17 = _2221;\n            float2 param_18 = _2186;\n            float2 param_19 = _2020;\n            float2 param_20 = _2196;\n            float2 param_21 = _2206;\n            float4 _2301 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2030 > 1.5f)\n            {\n                float3 param_22 = _2301.xyz;\n                float3 _2311 = fa_dc_to_srgb(param_22);\n                _2305 = _2311;\n            }\n            else\n            {\n                _2305 = _2301.xyz;\n            }\n            float3 _2320 = (_2305 * 2.0f) - 1.0f.xxx;\n            float2 _2325 = _2320.xy * _2075.y;\n            float3 _2347 = (normalize(_2103) * _2325.x) + (normalize(_2110) * _2325.y);\n            float3 _2350 = normalize(normal);\n            normal = normalize(lerp(_2350, normalize((_2350 * max(_2320.z, 0.0500000007450580596923828125f)) + (_2347 - (_2350 * dot(_2350, _2347)))), clamp(_2178 * (_2231 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8863 = ix < org.x;\n    bool _8872;\n    if (!_8863)\n    {\n        _8872 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8872 = _8863;\n    }\n    bool _8880;\n    if (!_8872)\n    {\n        _8880 = iz < org.y;\n    }\n    else\n    {\n        _8880 = _8872;\n    }\n    bool _8889;\n    if (!_8880)\n    {\n        _8889 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8889 = _8880;\n    }\n    if (_8889)\n    {\n        return 0.0f;\n    }\n    int _8899 = ((ix & 31) * 32) + (iz & 31);\n    int _8904 = base + (_8899 >> 2);\n    float4 _8915 = fa_light_tex.Load(int3(int2(_8904 & 1023, _8904 >> 10), 0));\n    int _8918 = _8899 & 3;\n    float _8922;\n    if (_8918 == 0)\n    {\n        _8922 = _8915.x;\n    }\n    else\n    {\n        float _8930;\n        if (_8918 == 1)\n        {\n            _8930 = _8915.y;\n        }\n        else\n        {\n            float _8938;\n            if (_8918 == 2)\n            {\n                _8938 = _8915.z;\n            }\n            else\n            {\n                _8938 = _8915.w;\n            }\n            _8930 = _8938;\n        }\n        _8922 = _8930;\n    }\n    return float(y < (_8922 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_689_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8968 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8973 = _8968.xz - 0.5f.xx;\n    float2 _8976 = floor(_8973);\n    float2 _8980 = _8973 - _8976;\n    int _8984 = int(_8976.x);\n    int _8988 = int(_8976.y);\n    int _8992 = int(_689_fa_weather3.x);\n    int2 _9000 = int2(int(_689_fa_weather3.y), int(_689_fa_weather3.z));\n    int param = _8984;\n    int param_1 = _8988;\n    float _9008 = _8968.y;\n    float param_2 = _9008;\n    int param_3 = _8992;\n    int2 param_4 = _9000;\n    int _9016 = _8984 + 1;\n    int param_5 = _9016;\n    int param_6 = _8988;\n    float param_7 = _9008;\n    int param_8 = _8992;\n    int2 param_9 = _9000;\n    int _9030 = _8988 + 1;\n    int param_10 = _8984;\n    int param_11 = _9030;\n    float param_12 = _9008;\n    int param_13 = _8992;\n    int2 param_14 = _9000;\n    int param_15 = _9016;\n    int param_16 = _9030;\n    float param_17 = _9008;\n    int param_18 = _8992;\n    int2 param_19 = _9000;\n    float _9060 = _8980.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9060), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9060), _8980.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _689_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8650 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8660 = _8650 + dot(_8650, _8650.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8660.x + _8660.y) * _8660.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8674 = floor(p);\n    float2 _8677 = frac(p);\n    float2 _8685 = (_8677 * _8677) * (3.0f.xx - (_8677 * 2.0f));\n    float2 _8690 = mod(_8674, period.xx);\n    float2 _8697 = mod(_8674 + 1.0f.xx, period.xx);\n    float2 param = _8690;\n    float2 param_1 = float2(_8697.x, _8690.y);\n    float _8709 = _8685.x;\n    float2 param_2 = float2(_8690.x, _8697.y);\n    float2 param_3 = _8697;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8709), lerp(fa_hash21(param_2), fa_hash21(param_3), _8709), _8685.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8752 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8752 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8760 = xz * 3.0f;\n    float2 _8766 = mod(floor(_8760), 3840.0f.xx);\n    float2 param = _8766 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8784 = frac(_8760) - 0.5f.xx;\n    float2 param_1 = _8766 + 3.0f.xx;\n    float2 param_2 = _8766 + 29.0f.xx;\n    float2 _8802 = _8784 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8766 + 17.0f.xx;\n    float _8814 = frac((_689_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8817 = length(_8802);\n    float _8822 = _8817 - (_8814 * 0.3499999940395355224609375f);\n    return (_8802 / max(_8817, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8822 * 70.0f) * (((1.0f - _8814) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8822)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8784.x), abs(_8784.y))))) * _8752);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9076 = clamp(_689_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9076;\n    float _9080 = clamp(_689_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9080;\n    float _9084 = clamp(_689_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9084;\n    if (((_9076 <= 0.0f) && (_9080 <= 0.0f)) && (_9084 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9102 = 1.0f - fa_shelter(param);\n    float _9104 = wet;\n    float _9105 = _9104 * _9102;\n    wet = _9105;\n    float _9107 = snow;\n    float _9108 = _9107 * _9102;\n    snow = _9108;\n    float _9110 = pud;\n    float _9111 = _9110 * _9102;\n    pud = _9111;\n    if (((_9105 <= 0.0f) && (_9108 <= 0.0f)) && (_9111 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9126 = s.normal;\n    float _9130 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9126).y);\n    float _9133 = s.metallic;\n    float _9135 = 1.0f - clamp(_9133, 0.0f, 1.0f);\n    float _9139 = 1.0f - _9130;\n    float _9140 = wet * _9139;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9140) * _9135));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9140);\n    float _9163 = (0.300000011920928955078125f * _9140) * _9135;\n    if (_9163 > s.clearcoat)\n    {\n        s.clearcoat = _9163;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9176;\n    if (pud > 0.0f)\n    {\n        _9176 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9176 = 0.0f;\n    }\n    if (_9176 > 0.0f)\n    {\n        float2 _9194 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9194 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9194 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9227 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9176) * _9139;\n        if (_9227 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9227.xxx);\n            float _9242 = clamp(_689_fa_weather2.x, 0.0f, 1.0f);\n            if (_9242 > 0.0f)\n            {\n                float2 param_5 = _9194;\n                float param_6 = _9242;\n                float param_7 = fa_footprint;\n                float2 _9254 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9254.x, 0.0f, _9254.y) * _9227);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9227));\n            s.metallic *= (1.0f - _9227);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9227);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9227);\n            s.clearcoat = max(s.clearcoat, _9227);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_689_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9130 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9139;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9130);\n    s.clearcoat *= _9139;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8163_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_689_fa_gi.w != 0.0f)\n    {\n        float _699 = fa_dither_noise();\n        bool _702;\n        if (_689_fa_gi.w > 0.0f)\n        {\n            _702 = _699 >= _689_fa_gi.w;\n        }\n        else\n        {\n            _702 = _699 < (-_689_fa_gi.w);\n        }\n        if (_702)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4956 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4964 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4967 = int(_4956);\n    int _4970 = int(_4964);\n    float _4980 = _4964 - float(_4970);\n    int _5035 = (_4967 * 9) + _4970;\n    int _5055 = ((_4967 + 1) * 9) + _4970;\n    return lerp(lerp(_5031[_5035], _5031[_5035 + 1], _4980), lerp(_5031[_5055], _5031[_5055 + 1], _4980), _4956 - float(_4967));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11340 = false;\n    float _11341 = 1.0f;\n    float _11342 = 1.0f;\n    float _11343 = 1.0f;\n    float _11344 = 0.0f;\n    float _11345 = 0.0f;\n    float _11346 = 0.0f;\n    float _11347 = 0.0f;\n    float _11349 = 1.0f;\n    bool _11350 = false;\n    float3 _11351 = 0.0f.xxx;\n    float _11352 = 1.0f;\n    float _11353 = 1.0f;\n    float _11354 = 1.0f;\n    float _11355 = 0.0f;\n    float _11356 = 0.0f;\n    float3 _11357 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11358 = float3(0.0f, 0.0f, 1.0f);\n    float _11359 = 1.0f;\n    float _11360 = 1.0f;\n    bool _11361 = false;\n    float _11362 = 0.0f;\n    float3 _11363 = float3(1.0f, 0.0f, 0.0f);\n    float _11364 = 0.0f;\n    float _11365 = 0.0f;\n    float3 _11366 = 1.0f.xxx;\n    float _11367 = 0.0f;\n    float _5115 = clamp(s.specular, 0.0f, 1.0f);\n    float _5119 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5124 = (_5115 != 1.0f) || (_5119 != 1.5f);\n    bool _5133;\n    if (!_5124)\n    {\n        _5133 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5133 = _5124;\n    }\n    if (_5133)\n    {\n        float _5141 = (_5119 - 1.0f) / (_5119 + 1.0f);\n        f0 = lerp(min((_5141 * _5141).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5115, s.albedo, metallic.xxx);\n        _11341 = lerp(_5115, 1.0f, metallic);\n        _11340 = true;\n    }\n    float _5168 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5168 > 0.0f)\n    {\n        float _5176 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11344 = _5168;\n        _11345 = _5176;\n        float _5183 = _5176 * _5176;\n        _11346 = _5183;\n        _11347 = _5183 * _5183;\n        float _5195 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11349 = _5195;\n        _11342 = 1.0f - (_5168 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5195, 0.0f, 1.0f), 5.0f))));\n        _11340 = true;\n    }\n    float3 _5214 = max(s.sheen_color, 0.0f.xxx);\n    float _5223 = max(_5214.x, max(_5214.y, _5214.z));\n    if (_5223 > 0.0f)\n    {\n        float _5231 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11350 = true;\n        _11351 = _5214;\n        _11352 = _5231;\n        _11353 = _5231 * _5231;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5231;\n        float _5248 = fa_sheen_albedo(param, param_1);\n        _11355 = _5248;\n        _11354 = 1.0f - min(_5223 * _5248, 1.0f);\n        _11340 = true;\n    }\n    _11343 = _11342 * _11354;\n    float _5267 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5267 != 0.0f)\n    {\n        float3 _5282 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5282;\n        if (dot(_5282, _5282) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5294 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5294.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5294.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5294.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5298 = t;\n        float3 _5299 = normalize(_5298);\n        t = _5299;\n        float3 _5324 = normalize((_5299 * cos(s.anisotropy_rotation)) + ((cross(n, _5299) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11357 = _5324;\n        _11358 = cross(n, _5324);\n        float _5334 = roughness * roughness;\n        float _5340 = lerp(_5334, 1.0f, _5267 * _5267);\n        bool _5342 = _5267 > 0.0f;\n        _11359 = _5342 ? _5340 : _5334;\n        _11360 = _5342 ? _5334 : _5340;\n        _11356 = _5267;\n        _11340 = true;\n    }\n    float _5359 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5359 > 0.0f)\n    {\n        float3 _5374 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5374;\n        if (dot(_5374, _5374) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5385 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5385.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5385.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5385.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5389 = t_1;\n        float3 _5390 = normalize(_5389);\n        t_1 = _5390;\n        float3 _5399 = cross(n, _5390) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11363 = normalize((t_1 * s.hair_flow.x) + (_5399 * s.hair_flow.y));\n        }\n        else\n        {\n            _11363 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5399 * sin(s.anisotropy_rotation)));\n        }\n        _11361 = true;\n        _11362 = _5359;\n        _11364 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11365 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11366 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11367 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5359;\n        _11340 = true;\n    }\n    FaLayers _11396 = { _11340, _11341, _11342, _11343, _11344, _11345, _11346, _11347, i.world_normal, _11349, _11350, _11351, _11352, _11353, _11354, _11355, _11356, _11357, _11358, _11359, _11360, _11361, _11362, _11363, _11364, _11365, _11366, _11367 };\n    return _11396;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4170_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4170_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_689_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4111 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4111;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_689_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4767 = (1.0f - _689_fa_rpa_tile.w) - _689_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4772 = _689_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4767 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4772)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _689_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4767;\n            }\n        }\n        else\n        {\n            amb = _689_fa_ambient.xyz * _4767;\n        }\n    }\n    bool _4823 = _689_fa_rpa_tile.w > 0.0f;\n    if (_4823)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _689_fa_rpa_tile.xy;\n            float param_4 = _689_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _689_fa_rpa_tile.w);\n        }\n    }\n    bool _4854 = _689_fa_rpb_tile.w > 0.0f;\n    if (_4854)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _689_fa_rpb_tile.xy;\n            float param_7 = _689_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _689_fa_rpb_tile.w);\n        }\n    }\n    if ((_4772 || _4823) || _4854)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4131 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4134 = _4131.x;\n    float _4136 = _4131.z;\n    float2 e = float2(_4134, _4136);\n    if (_4131.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4136)) * ((_4134 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4134)) * ((_4136 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9343 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9348 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9353 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9358 = fa_light_texel(param_3);\n    bool _9361 = _9358.z < 0.5f;\n    bool _9369;\n    if (!_9361)\n    {\n        _9369 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9369 = _9361;\n    }\n    if (_9369)\n    {\n        return 0.0f.xxx;\n    }\n    float _9376 = max(_9343.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9379 = _9348.xyz;\n    float3 _9383 = _9343.xyz;\n    float3 _9387 = (fa_world_pos - _9383) / _9376.xxx;\n    float3 _9396 = min(_9387 + 0.5f.xxx, (_9379 - 0.5f.xxx) - _9387);\n    float _9405 = min(_9396.x, min(_9396.y, _9396.z));\n    if (!(_9405 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9420 = _9379 - 1.0f.xxx;\n    float3 _9421 = clamp(_9387, 0.0f.xxx, _9420);\n    float3 _9429 = min(floor(_9421), max(_9379 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9433 = _9421 - _9429;\n    float3 _9444 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9376));\n    int _9449 = int(_9353.y + 0.5f);\n    float _9454 = 0.3257350027561187744140625f * n.y;\n    float _9458 = 0.3257350027561187744140625f * n.z;\n    float _9462 = 0.3257350027561187744140625f * n.x;\n    float _9469 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9476 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9485 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9492 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9505 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9512 = 8 + int(_9358.w);\n    float _9539;\n    float _9552;\n    float _9566;\n    for (int k = 0; k < _9512; k++)\n    {\n        float _9525 = float(k & 1);\n        float _9529 = float((k >> 1) & 1);\n        float _9533 = float((k >> 2) & 1);\n        if (_9525 > 0.5f)\n        {\n            _9539 = _9433.x;\n        }\n        else\n        {\n            _9539 = 1.0f - _9433.x;\n        }\n        if (_9529 > 0.5f)\n        {\n            _9552 = _9433.y;\n        }\n        else\n        {\n            _9552 = 1.0f - _9433.y;\n        }\n        if (_9533 > 0.5f)\n        {\n            _9566 = _9433.z;\n        }\n        else\n        {\n            _9566 = 1.0f - _9433.z;\n        }\n        float _9576 = (_9539 * _9552) * _9566;\n        if (!(_9576 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9589 = min(_9429 + float3(_9525, _9529, _9533), _9420);\n        int _9609 = int(((_9353.x + _9589.x) + (_9348.x * (_9589.y + (_9348.y * _9589.z)))) + 0.5f);\n        float2 _9624 = float2(float(_9609 % _9449) * 10.0f, 1024.0f + (float(_9609 / _9449) * 11.0f));\n        float2 param_4 = _9624 + float2(9.5f, 10.5f);\n        float4 _9632 = fa_gi_fetch(param_4);\n        bool _9635 = _9632.y < 0.5f;\n        bool _9644;\n        if (!_9635)\n        {\n            _9644 = _9632.x > _9358.y;\n        }\n        else\n        {\n            _9644 = _9635;\n        }\n        if (_9644)\n        {\n            continue;\n        }\n        float3 _9656 = _9444 - (_9383 + (_9589 * _9376));\n        float _9659 = length(_9656);\n        float3 _9665 = _9656 / max(_9659, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9675 = max(9.9999997473787516355514526367188e-05f, (dot(-_9665, n) + 1.0f) * 0.5f);\n        float w = _9576 * (_9675 * _9675);\n        float3 param_5 = _9665;\n        float2 param_6 = (_9624 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9694 = fa_gi_fetch(param_6);\n        float _9701 = _9659 / max(_9353.z, 9.9999997473787516355514526367188e-05f);\n        float _9704 = _9694.x;\n        if (_9701 > _9704)\n        {\n            float _9717 = max(_9694.y - (_9704 * _9704), 0.0f);\n            float _9722 = _9701 - _9704;\n            float _9731 = _9717 / max(_9717 + (_9722 * _9722), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9731 * _9731) * _9731);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9624 + float2(0.5f, 10.5f);\n        float2 param_8 = _9624 + float2(1.5f, 10.5f);\n        float2 param_9 = _9624 + float2(2.5f, 10.5f);\n        float2 param_10 = _9624 + float2(3.5f, 10.5f);\n        float2 param_11 = _9624 + float2(4.5f, 10.5f);\n        float2 param_12 = _9624 + float2(5.5f, 10.5f);\n        float2 param_13 = _9624 + float2(6.5f, 10.5f);\n        float2 param_14 = _9624 + float2(7.5f, 10.5f);\n        float2 param_15 = _9624 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9454)) + (fa_gi_fetch(param_9).xyz * _9458)) + (fa_gi_fetch(param_10).xyz * _9462)) + (fa_gi_fetch(param_11).xyz * _9469)) + (fa_gi_fetch(param_12).xyz * _9476)) + (fa_gi_fetch(param_13).xyz * _9485)) + (fa_gi_fetch(param_14).xyz * _9492)) + (fa_gi_fetch(param_15).xyz * _9505)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9405 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9854;\n    if (_689_fa_gi.z > 0.5f)\n    {\n        _9854 = _9358.x;\n    }\n    else\n    {\n        _9854 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9353.w * _9854);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9878 = normalize(_689_fa_camera_pos.xyz - fa_world_pos);\n    int _9883 = int(_689_fa_gi.x + 0.5f);\n    int _9888 = int(_689_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9888) && (k < 8); k++)\n    {\n        int param = _9883 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9878;\n        float3 _9913 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9918 = param_3 * left;\n        acc += (_9913 * _9918);\n        left -= _9918;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_689_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9947 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9947;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_689_fa_gi_px.x > 0.5f)\n    {\n        float4 _9989 = float4(fa_world_pos, 1.0f);\n        float2 _10008 = float2(dot(_689_fa_ct_vpx, _9989), dot(_689_fa_ct_vpy, _9989)) / max(dot(_689_fa_ct_vpw, _9989), 9.9999997473787516355514526367188e-05f).xx;\n        float _10017;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _10017 = (_10008.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10017 = 0.5f - (_10008.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10008.x * 0.5f) + 0.5f, _10017) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_689_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _689_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_689_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_689_fa_cl_info.x) + int(_689_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_689_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6930;\n    if (fa_lm.z > 0.5f)\n    {\n        _6930 = 0.0f;\n    }\n    else\n    {\n        _6930 = 1.0f - clamp(_689_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6941 = _6930 < 1.0f;\n    bool _6947;\n    if (_6941)\n    {\n        int param = li;\n        _6947 = fa_light_baked(param);\n    }\n    else\n    {\n        _6947 = _6941;\n    }\n    return _6947 ? _6930 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7162 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7168;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7168 = normalize(_7162);\n    }\n    else\n    {\n        _7168 = normalize(_7162 - world_pos);\n    }\n    float3 _7183;\n    if (dot(gn, _7168) < 0.0f)\n    {\n        _7183 = -gn;\n    }\n    else\n    {\n        _7183 = gn;\n    }\n    return _7183;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _833_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _833_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _952 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _965 = (c - (ru * hx)) - p;\n        float3 _971 = ru * (2.0f * hx);\n        float _977 = max(dot(_971, _971), 9.9999999392252902907785028219223e-09f);\n        float _981 = dot(_965, _971);\n        float t = clamp((-_981) / _977, 0.0f, 1.0f);\n        if (_952)\n        {\n            float _996 = dot(r, _971);\n            float _1002 = _977 - (_996 * _996);\n            if (abs(_1002) > (9.9999997473787516355514526367188e-06f * _977))\n            {\n                t = clamp(((dot(r, _965) * _996) - _981) / _1002, 0.0f, 1.0f);\n            }\n        }\n        return (p + _965) + (_971 * t);\n    }\n    float3 q = p;\n    float _1034 = dot(r, axis);\n    bool _1042;\n    if (_952)\n    {\n        _1042 = abs(_1034) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1042 = _952;\n    }\n    if (_1042)\n    {\n        float _1052 = dot(c - p, axis) / _1034;\n        if (_1052 > 0.0f)\n        {\n            q = p + (r * _1052);\n        }\n    }\n    float3 _1065 = q - c;\n    float2 xy = float2(dot(_1065, ru), dot(_1065, uu));\n    if (shape > 0.5f)\n    {\n        float _1080 = length(xy);\n        if (_1080 > hx)\n        {\n            xy *= (hx / _1080);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _719 = abs(d);\n    float _721 = _719.x;\n    float _723 = _719.y;\n    bool _724 = _721 >= _723;\n    bool _732;\n    if (_724)\n    {\n        _732 = _721 >= _719.z;\n    }\n    else\n    {\n        _732 = _724;\n    }\n    int _733;\n    if (_732)\n    {\n        _733 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _747;\n        if (_723 >= _719.z)\n        {\n            _747 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _747 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _733 = _747;\n    }\n    return _733;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _872 = dot(d, right);\n    float _876 = dot(d, up);\n    float _887;\n    if (((_872 * _872) + (_876 * _876)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _887 = atan2(_876, _872) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _887 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_887 - floor(_887)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1118 = fa_light_base(param);\n    bool _1122 = _689_fa_ambient.w > 4.5f;\n    int param_1 = _1118;\n    float4 _1126 = fa_light_texel(param_1);\n    int param_2 = _1118 + 1;\n    float4 _1131 = fa_light_texel(param_2);\n    float _1134 = _1131.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1146 = _1122 && (_1134 > 2.5f);\n    fa_light_is_area = _1146;\n    bool _1148 = _1134 < 0.5f;\n    float3 l;\n    if (_1148)\n    {\n        l = normalize(_1126.xyz);\n        if (_1122)\n        {\n            int param_3 = _1118 + 6;\n            float4 _1162 = fa_light_texel(param_3);\n            if (_1162.z > 0.5f)\n            {\n                int param_4 = _1118 + 4;\n                float4 _1172 = fa_light_texel(param_4);\n                int param_5 = _1118 + 5;\n                float4 _1177 = fa_light_texel(param_5);\n                float2 param_6 = _1162.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1172.xyz) * _1172.w, (-dot(world_pos, _1177.xyz)) * _1177.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1207 = _1126.xyz;\n        float3 _1209 = _1207 - world_pos;\n        float3 to_light = _1209;\n        float _1212 = length(_1209);\n        float reach = _1212;\n        bool front = true;\n        if (_1146)\n        {\n            int param_8 = _1118 + 7;\n            reach = max(_1212 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1118 + 4;\n            float4 _1236 = fa_light_texel(param_9);\n            int param_10 = _1118 + 5;\n            float4 _1241 = fa_light_texel(param_10);\n            int param_11 = _1118 + 6;\n            float4 _1246 = fa_light_texel(param_11);\n            float _1247 = _1246.w;\n            int param_12 = _1118 + 2;\n            float3 _1254 = normalize(fa_light_texel(param_12).xyz);\n            bool _1256 = _1247 > 1.5f;\n            bool _1264;\n            if (!_1256)\n            {\n                _1264 = dot(_1254, to_light) < 0.0f;\n            }\n            else\n            {\n                _1264 = _1256;\n            }\n            front = _1264;\n            float3 r = 0.0f.xxx;\n            float3 _1273 = _689_fa_camera_pos.xyz - world_pos;\n            bool _1277 = dot(n, n) > 0.5f;\n            bool _1285;\n            if (_1277)\n            {\n                _1285 = dot(_1273, _1273) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1285 = _1277;\n            }\n            if (_1285)\n            {\n                r = reflect(-normalize(_1273), normalize(n));\n            }\n            float3 param_13 = _1207;\n            float3 param_14 = _1254;\n            float3 param_15 = _1236.xyz;\n            float3 param_16 = _1241.xyz;\n            float param_17 = _1236.w;\n            float param_18 = _1241.w;\n            float param_19 = _1247;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1321 = length(to_light);\n        dist = _1321;\n        l = to_light / max(_1321, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1335 = reach / max(_1126.w, 0.001000000047497451305389404296875f);\n        float _1341 = clamp(1.0f - (_1335 * _1335), 0.0f, 1.0f);\n        float _1343;\n        if (front)\n        {\n            _1343 = _1341 * _1341;\n        }\n        else\n        {\n            _1343 = 0.0f;\n        }\n        atten = _1343;\n        bool _1354 = _1134 < 2.5f;\n        if ((_1134 > 1.5f) && _1354)\n        {\n            int param_22 = _1118 + 2;\n            float4 _1362 = fa_light_texel(param_22);\n            float _1372 = _1362.w;\n            int param_23 = _1118 + 3;\n            float4 _1377 = fa_light_texel(param_23);\n            float _1378 = _1377.x;\n            float cos_inner = _1378;\n            if (_1378 > 1.5f)\n            {\n                cos_inner = lerp(_1372, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1372, cos_inner, dot(-l, normalize(_1362.xyz)));\n        }\n        if (_1122 && (_1134 < 1.5f))\n        {\n            int param_24 = _1118 + 6;\n            float4 _1402 = fa_light_texel(param_24);\n            if (_1402.z > 0.5f)\n            {\n                float3 _1410 = -to_light;\n                int param_25 = _1118 + 4;\n                int param_26 = _1118 + 5;\n                float3 _1424 = fa_light_texel(param_25).xyz;\n                float3 _1428 = fa_light_texel(param_26).xyz;\n                float3 _1437 = float3(dot(_1410, _1424), dot(_1410, _1428), dot(_1410, cross(_1424, _1428)));\n                float3 param_27 = _1437;\n                int _1441 = fa_cube_face(param_27);\n                int param_28 = _1441;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1468 = float2(dot(_1437, cross(param_29, param_30)), dot(_1437, param_30)) / max(dot(_1437, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1472 = _1441 / 3;\n                float2 param_31 = _1402.xy + (float2(float(_1441 - (_1472 * 3)), float(_1472)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1468.x), 0.5f - (0.5f * _1468.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1118 + 7;\n            float4 _1502 = fa_light_texel(param_33);\n            if (_1502.z > 0.5f)\n            {\n                int param_34 = _1118 + 2;\n                int param_35 = _1118 + 4;\n                int param_36 = _1118 + 5;\n                float2 param_37 = _1502.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1122 && _1354)\n            {\n                int param_42 = _1118 + 6;\n                float4 _1549 = fa_light_texel(param_42);\n                int param_43 = _1118 + 7;\n                float4 _1554 = fa_light_texel(param_43);\n                bool _1557 = _1549.z > 0.5f;\n                bool _1564;\n                if (!_1557)\n                {\n                    _1564 = _1554.z > 0.5f;\n                }\n                else\n                {\n                    _1564 = _1557;\n                }\n                if (_1564)\n                {\n                    int param_44 = _1118 + 2;\n                    float4 _1571 = fa_light_texel(param_44);\n                    float3 _1575 = normalize(_1571.xyz);\n                    int param_45 = _1118 + 4;\n                    float4 _1580 = fa_light_texel(param_45);\n                    int param_46 = _1118 + 5;\n                    float4 _1585 = fa_light_texel(param_46);\n                    if (_1557)\n                    {\n                        float3 _1593 = -to_light;\n                        float _1600 = _1571.w;\n                        float _1616 = 0.5f / max(dot(_1593, _1575) * (sqrt(max(1.0f - (_1600 * _1600), 0.0f)) / max(_1600, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1549.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1593, _1580.xyz) * _1616), 0.5f - (dot(_1593, _1585.xyz) * _1616));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1554.z > 0.5f)\n                    {\n                        float2 param_49 = _1554.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1575;\n                        float3 param_52 = _1580.xyz;\n                        float3 param_53 = _1585.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11328 = _1131.xyz * atten;\n    if (_1122)\n    {\n        _11328 *= fa_light_tint;\n    }\n    int _1685;\n    if (_1148)\n    {\n        _1685 = 0;\n    }\n    else\n    {\n        _1685 = ((_1134 > 1.5f) && (_1134 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11339 = { l, _11328, atten, 1.0f, dist, _1685 };\n    return _11339;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2411;\n    if (i == 0)\n    {\n        _2411 = _2421_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2427;\n        if (i == 1)\n        {\n            _2427 = _2421_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2435;\n            if (i == 2)\n            {\n                _2435 = _2421_fa_shadow_split.z;\n            }\n            else\n            {\n                _2435 = _2421_fa_shadow_split.w;\n            }\n            _2427 = _2435;\n        }\n        _2411 = _2427;\n    }\n    return _2411;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2468 = fa_shadow_depth(param, param_1);\n    float _2472;\n    if (conv.x < 0.5f)\n    {\n        _2472 = _2468;\n    }\n    else\n    {\n        _2472 = (conv.y * conv.z) / (conv.z - (_2468 * (conv.z - conv.y)));\n    }\n    return _2472;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2518 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2524 = float2(cos(_2518), sin(_2518));\n    float2 dir = _2524;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2533;\n        if (k < 0.0f)\n        {\n            _2533 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2533 = k;\n        }\n        float _2552 = clamp((_2533 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2571 = sqrt((float(i) + 0.5f) * 0.0625f) * _2552;\n            float2 param_3 = uv + (dir * (_2421_fa_shadow_bias.zw * _2571));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2585 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2585 < (zr - (_2571 * plane)))\n            {\n                sum += _2585;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2613 = sum / cnt;\n        float _2623;\n        if (k < 0.0f)\n        {\n            _2623 = (-k) / max(_2613, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2623 = k;\n        }\n        radius = clamp(((max(zr - _2613, 0.0f) * unit) * _2623) / texel_m, 1.5f, 16.0f);\n        dir = _2524;\n    }\n    float lit = 0.0f;\n    int _2649 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2649; i_1++)\n    {\n        float _2668 = sqrt((float(i_1) + 0.5f) / float(_2649)) * radius;\n        float2 param_7 = uv + (dir * (_2421_fa_shadow_bias.zw * _2668));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2668 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2649);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2714 = max(_2421_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2719 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2725 = sqrt(1.0f - (_2719 * _2719));\n    float _2733 = min(_2725 / max(_2719, 0.20000000298023223876953125f), 4.0f);\n    float _2738;\n    if (_2421_fa_shadow_bias.y > 0.0f)\n    {\n        _2738 = _2421_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2738 = 1.5f * _2421_fa_shadow_info[ci].x;\n    }\n    float4 _2763 = mul(float4(world + (n * (_2738 * _2725)), 1.0f), _2421_fa_shadow_mat[ci]);\n    float _2770 = _2763.x;\n    bool _2773 = _2770 < _2421_fa_shadow_rect[ci].x;\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2770 > _2421_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2763.y < _2421_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2800;\n    if (!_2791)\n    {\n        _2800 = _2763.y > _2421_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2800 = _2791;\n    }\n    bool _2807;\n    if (!_2800)\n    {\n        _2807 = _2763.z > 1.0f;\n    }\n    else\n    {\n        _2807 = _2800;\n    }\n    if (_2807)\n    {\n        return -1.0f;\n    }\n    float _2815;\n    if (_2421_fa_shadow_bias.x > 0.0f)\n    {\n        _2815 = _2421_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2815 = 1.5f * _2421_fa_shadow_info[ci].x;\n    }\n    float2 param = _2763.xy;\n    float4 param_1 = _2421_fa_shadow_rect[ci];\n    float param_2 = _2763.z - ((_2815 * (1.0f + (0.5f * _2733))) / _2714);\n    float param_3 = _2421_fa_shadow_info[ci].x;\n    float param_4 = _2714;\n    float param_5 = _2714 * 0.25f;\n    float param_6 = ((_2421_fa_shadow_info[ci].x * min(_2733, 3.0f)) * 0.5f) / _2714;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2421_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2421_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_689_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3193 = int(_2421_fa_shadow_cfg.x + 0.5f);\n    if (_3193 < 1)\n    {\n        return 1.0f;\n    }\n    float _3208 = dot(world - _2421_fa_shadow_eye.xyz, _2421_fa_shadow_fwd.xyz);\n    int param = _3193 - 1;\n    if (_3208 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3220 = _3193 > 1;\n    bool _3227;\n    if (_3220)\n    {\n        _3227 = _3208 > _2421_fa_shadow_split.x;\n    }\n    else\n    {\n        _3227 = _3220;\n    }\n    if (_3227)\n    {\n        ci = 1;\n    }\n    bool _3231 = _3193 > 2;\n    bool _3238;\n    if (_3231)\n    {\n        _3238 = _3208 > _2421_fa_shadow_split.y;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    if (_3238)\n    {\n        ci = 2;\n    }\n    bool _3242 = _3193 > 3;\n    bool _3249;\n    if (_3242)\n    {\n        _3249 = _3208 > _2421_fa_shadow_split.z;\n    }\n    else\n    {\n        _3249 = _3242;\n    }\n    if (_3249)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3260 = min(_3193, 4);\n    float _3301;\n    for (int c = ci; c < _3260; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3280 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3280;\n            break;\n        }\n        if (_3280 < 0.0f)\n        {\n            continue;\n        }\n        s = _3280;\n        ci = c;\n        if (_2421_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3301 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3301 = _2421_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3320 = _2421_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3301, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3208 - (fa_shadow_split_at(param_7) - _3320)) / _3320, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3352;\n        if ((ci + 1) < _3193)\n        {\n            _3352 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3352 = 1.0f;\n        }\n        s = lerp(s, _3352, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3460 = _689_fa_ct_b.y > 0.5f;\n    bool _3466;\n    if (_3460)\n    {\n        _3466 = _689_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3466 = _3460;\n    }\n    if (_3466)\n    {\n        float _3480 = dot(_689_fa_ct_fwd.xyz, fa_world_pos) + _689_fa_ct_fwd.w;\n        float4 _3488 = float4(fa_world_pos, 1.0f);\n        float _3494 = dot(_689_fa_ct_vpw, _3488);\n        if (_3494 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3513 = float2(dot(_689_fa_ct_vpx, _3488), dot(_689_fa_ct_vpy, _3488)) / _3494.xx;\n            float _3518 = (_3513.x * 0.5f) + 0.5f;\n            float _3522;\n            if (_689_fa_ct_a.y > 0.5f)\n            {\n                _3522 = (_3513.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3522 = 0.5f - (_3513.y * 0.5f);\n            }\n            bool _3538 = _3518 >= 0.0f;\n            bool _3544;\n            if (_3538)\n            {\n                _3544 = _3518 < 1.0f;\n            }\n            else\n            {\n                _3544 = _3538;\n            }\n            bool _3550;\n            if (_3544)\n            {\n                _3550 = _3522 >= 0.0f;\n            }\n            else\n            {\n                _3550 = _3544;\n            }\n            bool _3556;\n            if (_3550)\n            {\n                _3556 = _3522 < 1.0f;\n            }\n            else\n            {\n                _3556 = _3550;\n            }\n            if (_3556)\n            {\n                float4 _3581 = fa_screen_tex.Load(int3(clamp(int2(float2(_3518, _3522) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3584 = _3581.w > 0.5f;\n                bool _3600;\n                if (_3584)\n                {\n                    _3600 = abs(_3480 - _3581.x) <= (((0.00200000009499490261077880859375f * _3480) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3600 = _3584;\n                }\n                if (_3600)\n                {\n                    rt_hit = true;\n                    rt_vis = _3581.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3607 = !rt_hit;\n    bool _3614;\n    if (!_3607)\n    {\n        _3614 = _689_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3614 = _3607;\n    }\n    if (_3614)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3630;\n        if (_689_fa_ct_b.z > 0.5f)\n        {\n            _3630 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3630 = rt_vis;\n        }\n        return _3630;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3653 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3656 = _3653.w > 0.5f;\n    bool _3666;\n    if (_3656)\n    {\n        _3666 = abs(d - _3653.x) <= tol;\n    }\n    else\n    {\n        _3666 = _3656;\n    }\n    if (_3666)\n    {\n        best = min(best, mod(floor(_3653.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2873 = _689_fa_pbr.z < 0.5f;\n    bool _2880;\n    if (!_2873)\n    {\n        _2880 = _2421_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2880 = _2873;\n    }\n    if (_2880)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2893 = fa_light_texel(param);\n    float _2894 = _2893.x;\n    if (_2894 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2903 = int(_2894 + 0.5f);\n    int param_1 = _2903;\n    float4 _2907 = fa_light_texel(param_1);\n    int param_2 = _2903 + 1;\n    float4 _2912 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2915 = _2907.y;\n    if (_2915 > 0.0f)\n    {\n        float _2932 = 1.0f - smoothstep(0.75f * _2915, _2915, length(world - _2421_fa_shadow_eye.xyz));\n        fade = _2932;\n        if (_2932 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2907.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2956 = (_2903 + 2) + (face * 6);\n    int param_4 = _2956;\n    int param_5 = _2956 + 1;\n    int param_6 = _2956 + 3;\n    float4 _2970 = fa_light_texel(param_6);\n    int param_7 = _2956 + 4;\n    float4 _2975 = fa_light_texel(param_7);\n    int param_8 = _2956 + 5;\n    float4 _2980 = fa_light_texel(param_8);\n    float _2992 = _2980.x * max(dot(_2970, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2997 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3020 = clamp(dot(n, _2970.xyz), -1.0f, 1.0f);\n    float _3039 = min(sqrt(1.0f - (_3020 * _3020)) / max(abs(dot(n, world - lpos)) / max(dot(_2970, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3042 = _2912.y;\n    float _3044;\n    if (_3042 > 0.0f)\n    {\n        _3044 = _3042;\n    }\n    else\n    {\n        _3044 = 1.5f * _2992;\n    }\n    float4 _3064 = float4(world + (n * (_3044 * sqrt(1.0f - (_2997 * _2997)))), 1.0f);\n    float _3068 = dot(_2970, _3064);\n    float _3071 = _2980.y;\n    if (_3068 < _3071)\n    {\n        return 1.0f;\n    }\n    float2 _3086 = float2(dot(fa_light_texel(param_4), _3064), dot(fa_light_texel(param_5), _3064)) / _3068.xx;\n    float _3088 = _3086.x;\n    bool _3091 = _3088 < _2975.x;\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3088 > _2975.z;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3086.y < _2975.y;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    bool _3118;\n    if (!_3109)\n    {\n        _3118 = _3086.y > _2975.w;\n    }\n    else\n    {\n        _3118 = _3109;\n    }\n    if (_3118)\n    {\n        return 1.0f;\n    }\n    float _3124 = _2912.x;\n    float _3126;\n    if (_3124 > 0.0f)\n    {\n        _3126 = _3124;\n    }\n    else\n    {\n        _3126 = 1.5f * _2992;\n    }\n    float2 param_9 = _3086;\n    float4 param_10 = _2975;\n    float param_11 = _3068 - (_3126 * (1.0f + (0.5f * _3039)));\n    float param_12 = _2992;\n    float param_13 = 1.0f;\n    float param_14 = _2980.z * 0.25f;\n    float param_15 = (_2992 * min(_3039, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3071, _2980.z);\n    int param_17 = int(_2907.z + 0.5f);\n    float param_18 = _2907.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3686 = _689_fa_ct_b.w > 0.5f;\n    bool _3692;\n    if (_3686)\n    {\n        _3692 = _689_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3692 = _3686;\n    }\n    bool _3698;\n    if (_3692)\n    {\n        _3698 = _2421_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3698 = _3692;\n    }\n    if (_3698)\n    {\n        int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3710 = fa_light_texel(param);\n        float _3711 = _3710.z;\n        if (_3711 > 0.5f)\n        {\n            traced = true;\n            float _3724 = dot(_689_fa_ct_fwd.xyz, world) + _689_fa_ct_fwd.w;\n            float _3730 = ((0.00200000009499490261077880859375f * _3724) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3736 = float4(world, 1.0f);\n            float _3741 = dot(_689_fa_ct_vpw, _3736);\n            if (_3741 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3758 = float2(dot(_689_fa_ct_vpx, _3736), dot(_689_fa_ct_vpy, _3736)) / _3741.xx;\n                float _3763 = (_3758.x * 0.5f) + 0.5f;\n                float _3767;\n                if (_689_fa_ct_a.y > 0.5f)\n                {\n                    _3767 = (_3758.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3767 = 0.5f - (_3758.y * 0.5f);\n                }\n                bool _3783 = _3763 >= 0.0f;\n                bool _3789;\n                if (_3783)\n                {\n                    _3789 = _3763 < 1.0f;\n                }\n                else\n                {\n                    _3789 = _3783;\n                }\n                bool _3795;\n                if (_3789)\n                {\n                    _3795 = _3767 >= 0.0f;\n                }\n                else\n                {\n                    _3795 = _3789;\n                }\n                bool _3801;\n                if (_3795)\n                {\n                    _3801 = _3767 < 1.0f;\n                }\n                else\n                {\n                    _3801 = _3795;\n                }\n                if (_3801)\n                {\n                    int2 _3808 = int2(_689_fa_ct_a.zw);\n                    int2 _3819 = clamp(int2(float2(_3763, _3767) * _689_fa_ct_a.zw), int2(0, 0), _3808 - int2(1, 1));\n                    float _3823;\n                    if (_3711 < 1.5f)\n                    {\n                        _3823 = 1.0f;\n                    }\n                    else\n                    {\n                        _3823 = (_3711 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3838 = fa_screen_tex.Load(int3(_3819, 0));\n                    bool _3841 = _3838.w > 0.5f;\n                    bool _3851;\n                    if (_3841)\n                    {\n                        _3851 = abs(_3724 - _3838.x) <= _3730;\n                    }\n                    else\n                    {\n                        _3851 = _3841;\n                    }\n                    if (_3851)\n                    {\n                        best = mod(floor(_3838.z / _3823), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3819 + int2(-1, -1);\n                        int2 param_2 = _3808;\n                        float param_3 = _3724;\n                        float param_4 = _3730;\n                        float param_5 = _3823;\n                        float param_6 = best;\n                        float _3877 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3877;\n                        int2 param_7 = _3819 + int2(0, -1);\n                        int2 param_8 = _3808;\n                        float param_9 = _3724;\n                        float param_10 = _3730;\n                        float param_11 = _3823;\n                        float param_12 = _3877;\n                        float _3892 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3892;\n                        int2 param_13 = _3819 + int2(1, -1);\n                        int2 param_14 = _3808;\n                        float param_15 = _3724;\n                        float param_16 = _3730;\n                        float param_17 = _3823;\n                        float param_18 = _3892;\n                        float _3907 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3907;\n                        int2 param_19 = _3819 + int2(-1, 0);\n                        int2 param_20 = _3808;\n                        float param_21 = _3724;\n                        float param_22 = _3730;\n                        float param_23 = _3823;\n                        float param_24 = _3907;\n                        float _3922 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3922;\n                        int2 param_25 = _3819 + int2(1, 0);\n                        int2 param_26 = _3808;\n                        float param_27 = _3724;\n                        float param_28 = _3730;\n                        float param_29 = _3823;\n                        float param_30 = _3922;\n                        float _3937 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3937;\n                        int2 param_31 = _3819 + int2(-1, 1);\n                        int2 param_32 = _3808;\n                        float param_33 = _3724;\n                        float param_34 = _3730;\n                        float param_35 = _3823;\n                        float param_36 = _3937;\n                        float _3952 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3952;\n                        int2 param_37 = _3819 + int2(0, 1);\n                        int2 param_38 = _3808;\n                        float param_39 = _3724;\n                        float param_40 = _3730;\n                        float param_41 = _3823;\n                        float param_42 = _3952;\n                        float _3967 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3967;\n                        int2 param_43 = _3819 + int2(1, 1);\n                        int2 param_44 = _3808;\n                        float param_45 = _3724;\n                        float param_46 = _3730;\n                        float param_47 = _3823;\n                        float param_48 = _3967;\n                        float _3982 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3982;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3985 = !traced;\n    bool _3992;\n    if (!_3985)\n    {\n        _3992 = _689_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3992 = _3985;\n    }\n    if (_3992)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6144 = _689_fa_ct_a.x < 0.5f;\n    bool _6151;\n    if (!_6144)\n    {\n        _6151 = _2421_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6151 = _6144;\n    }\n    if (_6151)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2421_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6164 = fa_light_texel(param);\n    float _6165 = _6164.y;\n    float len = _6165;\n    if (_6165 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6177 = length(world - _689_fa_camera_pos.xyz);\n    float _6186 = 1.0f - smoothstep(0.5f * _689_fa_ct_b.x, _689_fa_ct_b.x, _6177);\n    if (_6186 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6192 = len;\n    float _6195 = min(_6192, 0.89999997615814208984375f * dist);\n    len = _6195;\n    float _6200 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6177);\n    float _6205 = _6200 + (0.5f * _6195);\n    float3 _6211 = world + (gn * _6200);\n    float _6213 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6274;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6228 = (float(k) + _6213) * 0.083333335816860198974609375f;\n        float3 _6236 = _6211 + (l * (_6228 * len));\n        float4 _6242 = float4(_6236, 1.0f);\n        float _6247 = dot(_689_fa_ct_vpw, _6242);\n        if (_6247 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6265 = float2(dot(_689_fa_ct_vpx, _6242), dot(_689_fa_ct_vpy, _6242)) / _6247.xx;\n        float _6269 = _6265.x * 0.5f;\n        float _6270 = _6269 + 0.5f;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _6274 = (_6265.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6274 = 0.5f - (_6265.y * 0.5f);\n        }\n        bool _6290 = _6270 < 0.0f;\n        bool _6297;\n        if (!_6290)\n        {\n            _6297 = _6270 >= 1.0f;\n        }\n        else\n        {\n            _6297 = _6290;\n        }\n        bool _6304;\n        if (!_6297)\n        {\n            _6304 = _6274 < 0.0f;\n        }\n        else\n        {\n            _6304 = _6297;\n        }\n        bool _6311;\n        if (!_6304)\n        {\n            _6311 = _6274 >= 1.0f;\n        }\n        else\n        {\n            _6311 = _6304;\n        }\n        if (_6311)\n        {\n            break;\n        }\n        float4 _6335 = fa_screen_tex.Load(int3(clamp(int2(float2(_6270, _6274) * _689_fa_ct_a.zw), int2(0, 0), int2(_689_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6335.w < 0.5f)\n        {\n            continue;\n        }\n        float _6353 = (dot(_689_fa_ct_fwd.xyz, _6236) + _689_fa_ct_fwd.w) - _6335.x;\n        if ((_6353 > _6200) && (_6353 < _6205))\n        {\n            occ = max(occ, (1.0f - (_6228 * _6228)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6270, 0.5f - _6269), min(_6274, 1.0f - _6274))));\n        }\n    }\n    return 1.0f - (occ * _6186);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7015 = fa_baked_keep(param);\n    if (_7015 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11409 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11409;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7041 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11411 = _7041.color;\n    float _11412 = _7041.attenuation;\n    float _11413 = _7041.shadow;\n    bool _7044 = _7041.type == 0;\n    if (_7044 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7041.direction;\n        float _7055 = fa_shadow_factor(param_5, param_6);\n        _11413 = _7055;\n        _11411 *= _7055;\n    }\n    else\n    {\n        bool _7066 = _7041.type != 0;\n        bool _7072;\n        if (_7066)\n        {\n            _7072 = _11412 > 0.0f;\n        }\n        else\n        {\n            _7072 = _7066;\n        }\n        if (_7072)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7041.direction;\n            float _7091 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11413 = _7091;\n            _11411 *= _7091;\n        }\n    }\n    bool _7101 = _689_fa_ct_a.x > 0.5f;\n    bool _7107;\n    if (_7101)\n    {\n        _7107 = _11412 > 0.0f;\n    }\n    else\n    {\n        _7107 = _7101;\n    }\n    if (_7107)\n    {\n        float _7114;\n        if (_7044)\n        {\n            _7114 = 1000000000.0f;\n        }\n        else\n        {\n            _7114 = _7041._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7041.direction;\n        float param_18 = _7114;\n        float _7132 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11413 *= _7132;\n        _11411 *= _7132;\n    }\n    float _7145 = _11412;\n    float _7146 = _7145 * _7015;\n    _11412 = _7146;\n    float3 _7150 = _11411;\n    float3 _7151 = _7150 * _7015;\n    _11411 = _7151;\n    LightSample _11428 = { _7041.direction, _7151, _7146, _11413, _7041._distance, _7041.type };\n    return _11428;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7222 = v - (n * dot(v, n));\n    float3 t = _7222;\n    float _7226 = dot(_7222, _7222);\n    float l2 = _7226;\n    if (_7226 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7236;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7236 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7236 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7236;\n        l2 = dot(_7236, _7236);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7623;\n    if ((j == 0) || (j == 7))\n    {\n        _7623 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7633;\n        if ((j == 3) || (j == 4))\n        {\n            _7633 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7633 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7623 = _7633;\n    }\n    float _7654;\n    if ((j == 1) || (j == 2))\n    {\n        _7654 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 5) || (j == 6))\n        {\n            _7663 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7663 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7654 = _7663;\n    }\n    return (pc + (ex * _7623)) + (ey * _7654);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7271 = dot(a, a);\n    float _7275 = dot(b, b);\n    if ((_7271 < 1.0000000195414813782625560981111e-24f) || (_7275 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7289 = a * rsqrt(_7271);\n    float3 _7294 = b * rsqrt(_7275);\n    float _7298 = dot(_7289, _7294);\n    float _7301 = abs(_7298);\n    float g = (((((((((((0.0416471660137176513671875f * _7301) - 0.1924748718738555908203125f) * _7301) + 0.4179156124591827392578125f) * _7301) - 0.616057217121124267578125f) * _7301) + 0.777722418308258056640625f) * _7301) - 0.999542415142059326171875f) * _7301) + 1.570791721343994140625f;\n    if (_7298 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7298 * _7298), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7289, _7294) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7358 = a.z > 0.0f;\n    bool _7362 = b.z > 0.0f;\n    if (_7358 && _7362)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7358 != _7362)\n        {\n            float3 _7397 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7397.z = 0.0f;\n            if (_7358)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7397;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7397;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7397;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7397;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7446 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7472 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7498 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7524 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7446;\n    float3 param_1 = _7472;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7472;\n    float3 param_7 = _7498;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7498;\n    float3 param_13 = _7524;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7524;\n    float3 param_19 = _7446;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7692 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7710;\n    for (int k = 0; k < (2 * _7692); k++)\n    {\n        bool _7707 = k >= _7692;\n        if (_7707)\n        {\n            _7710 = k - _7692;\n        }\n        else\n        {\n            _7710 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7692 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7756 = 2 * _7710;\n            int param_4 = _7756 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7756 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7756 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7793 = _7707.xxxx;\n        float4 param_16 = float4(_7793.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7793.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7793.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7793.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7804 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7707)\n        {\n            float2 _11681 = sum;\n            _11681.y = _11681.y + _7804;\n            sum = _11681;\n        }\n        else\n        {\n            float2 _11684 = sum;\n            _11684.x = _11684.x + _7804;\n            sum = _11684;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7828 = fa_light_base(param);\n    int param_1 = _7828;\n    int param_2 = _7828 + 1;\n    int param_3 = _7828 + 2;\n    int param_4 = _7828 + 4;\n    float4 _7850 = fa_light_texel(param_4);\n    int param_5 = _7828 + 5;\n    float4 _7855 = fa_light_texel(param_5);\n    int param_6 = _7828 + 6;\n    float4 _7860 = fa_light_texel(param_6);\n    float _7861 = _7860.w;\n    float3 _7866 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7868 = _7861 < 1.5f;\n    bool _7875;\n    if (_7868)\n    {\n        _7875 = dot(normalize(fa_light_texel(param_3).xyz), _7866) >= 0.0f;\n    }\n    else\n    {\n        _7875 = _7868;\n    }\n    if (_7875)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7884 = (_7861 > 0.5f) && _7868;\n    float _7888 = _7884 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7891 = _7850.xyz;\n    float _7893 = _7850.w;\n    float3 _7899 = _7855.xyz;\n    float _7901 = _7855.w;\n    float3 up = _7899 * (_7901 * _7888);\n    float _7907;\n    if (_7884)\n    {\n        _7907 = (3.1415927410125732421875f * _7893) * _7893;\n    }\n    else\n    {\n        _7907 = (4.0f * _7893) * _7901;\n    }\n    if (_7861 > 1.5f)\n    {\n        float3 _7933 = cross(_7891, -_7866);\n        float3 perp = _7933;\n        float _7937 = dot(_7933, _7933);\n        float3 _7940;\n        if (_7937 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7940 = perp * rsqrt(_7937);\n        }\n        else\n        {\n            _7940 = _7899;\n        }\n        perp = _7940;\n        up = _7940 * _7901;\n    }\n    float _7961 = max(_7907, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7971 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7971;\n    float3 param_10 = n;\n    float3 param_11 = _7866;\n    float3 param_12 = _7971;\n    float3 param_13 = n;\n    float3 param_14 = _7891 * (_7893 * _7888);\n    float3 param_15 = _7971;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8002 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8002;\n    float2 param_21 = _8002 + float2(64.0f, 0.0f);\n    float4 _8012 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7861;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8024 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8024.x) + (((f0 * _8012.x) + ((f90.xxx - f0) * _8012.y)) * _8024.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7866, _7866)) + _7961) / _7961) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5755 = 1.0f / alpha;\n    return ((2.0f + _5755) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5755)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5790 = max(dot(L.nc, l), 0.0f);\n    float _5796 = max(dot(L.nc, h), 0.0f);\n    float _5805 = ((_5796 * _5796) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5805) * _5805)) * (0.5f / max(lerp((2.0f * _5790) * L.coat_ndv, _5790 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5790)) * _5790;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8061;\n    if (L.sheen_on)\n    {\n        _8061 = L.sheen_scale;\n    }\n    else\n    {\n        _8061 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8061);\n    float3 _8074 = normalize(l + v);\n    int param = li;\n    float3 _8085 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8094 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8074), 0.0f);\n        float param_3 = _8094;\n        float param_4 = ndv;\n        result += ((L.sheen * _8085) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8094)) * _8094) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8074;\n        float param_8 = max(dot(v, _8074), 0.0f);\n        result += (_8085 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5658 = tdh / at;\n    float _5662 = bdh / ab;\n    float _5674 = ((_5658 * _5658) + (_5662 * _5662)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5674) * _5674);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5858 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5862 = max(_5858 * 0.25f, 1.0f);\n    float _5884 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5888 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5884) * pow(sqrt(max(1.0f - (_5884 * _5884), 0.0f)), _5858)) * (_5858 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5888) * pow(sqrt(max(1.0f - (_5888 * _5888), 0.0f)), _5862)) * (_5862 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5935 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5948 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6014 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6014) * _6014);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5935);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5948;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5948 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5935, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5935));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4920 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4923 = _4920.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4923 * _4923, exp2((-9.27999973297119140625f) * ndv)) * _4923) + _4920.y)) + _4920.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4351 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4358 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4365 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4371 = dot(bx.xyz, d);\n    float _4375 = dot(by.xyz, d);\n    float _4379 = dot(bz.xyz, d);\n    float _4385;\n    if (_4371 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4385 = (1.0f - _4351) / _4371;\n    }\n    else\n    {\n        float _4399;\n        if (_4371 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4399 = ((-1.0f) - _4351) / _4371;\n        }\n        else\n        {\n            _4399 = 1000000015047466219876688855040.0f;\n        }\n        _4385 = _4399;\n    }\n    float tx = _4385;\n    float _4416;\n    if (_4375 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4416 = (1.0f - _4358) / _4375;\n    }\n    else\n    {\n        float _4429;\n        if (_4375 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4429 = ((-1.0f) - _4358) / _4375;\n        }\n        else\n        {\n            _4429 = 1000000015047466219876688855040.0f;\n        }\n        _4416 = _4429;\n    }\n    float ty = _4416;\n    float _4445;\n    if (_4379 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4445 = (1.0f - _4365) / _4379;\n    }\n    else\n    {\n        float _4458;\n        if (_4379 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4458 = ((-1.0f) - _4365) / _4379;\n        }\n        else\n        {\n            _4458 = 1000000015047466219876688855040.0f;\n        }\n        _4445 = _4458;\n    }\n    float _4470 = tx;\n    float _4473 = (_4470 > 0.0f) ? _4470 : 1000000015047466219876688855040.0f;\n    tx = _4473;\n    float _4474 = ty;\n    float _4477 = (_4474 > 0.0f) ? _4474 : 1000000015047466219876688855040.0f;\n    ty = _4477;\n    float _4487 = min(_4473, min(_4477, (_4445 > 0.0f) ? _4445 : 1000000015047466219876688855040.0f));\n    if (_4487 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4503 = (fa_world_pos + (d * _4487)) - posw.xyz;\n    float3 _4508;\n    if (dot(_4503, _4503) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4508 = normalize(_4503);\n    }\n    else\n    {\n        _4508 = d;\n    }\n    return _4508;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4183;\n    if (lv == 0)\n    {\n        _4183 = 0.0f;\n    }\n    else\n    {\n        _4183 = res + 2.0f;\n    }\n    float _4193;\n    if (lv == 0)\n    {\n        _4193 = 0.0f;\n    }\n    else\n    {\n        _4193 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4183, _4193)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4239;\n    if (res > 64.5f)\n    {\n        _4239 = 5.0f;\n    }\n    else\n    {\n        _4239 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4254 = clamp(rough, 0.0f, 1.0f) * (_4239 - 1.0f);\n    int _4261 = int(min(floor(_4254), _4239 - 2.0f));\n    float _4266 = _4254 - float(_4261);\n    float3 param = d;\n    float2 _4270 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4261;\n    float2 param_4 = _4270;\n    float3 _4280 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4266 < 0.00200000009499490261077880859375f)\n    {\n        return _4280;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4261 + 1;\n    float2 param_8 = _4270;\n    return lerp(_4280, fa_probe_level(param_5, param_6, param_7, param_8), _4266.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4534 = (1.0f - _689_fa_rpa_tile.w) - _689_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4538 = _4534 > 0.0005000000237487256526947021484375f;\n    bool _4545;\n    if (_4538)\n    {\n        _4545 = _689_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4545 = _4538;\n    }\n    if (_4545)\n    {\n        float _4551 = rough * rough;\n        float _4582 = 0.60000002384185791015625f * _4551;\n        outc = lerp(lerp(_689_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_689_fa_env_horizon.xyz, _689_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4551)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4582, 0.0500000007450580596923828125f + _4582, d.y).xxx), ((_689_fa_env_sky.xyz + _689_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4551 * 0.60000002384185791015625f).xxx) * _4534;\n    }\n    float4 _4646;\n    float4 _4667;\n    float4 _4681;\n    float4 _4695;\n    float4 _4709;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _689_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4534;\n        bool _4636;\n        if (_4538)\n        {\n            _4636 = _689_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4636 = _4538;\n        }\n        bool run = _4636;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4646 = _689_fa_rpa_tile;\n            }\n            else\n            {\n                _4646 = _689_fa_rpb_tile;\n            }\n            origin = _4646.xy;\n            res = _4646.z;\n            wgt = _4646.w;\n            run = _4646.w > 0.0f;\n            if (t == 1)\n            {\n                _4667 = _689_fa_rpa_pos;\n            }\n            else\n            {\n                _4667 = _689_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4681 = _689_fa_rpa_bx;\n            }\n            else\n            {\n                _4681 = _689_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4695 = _689_fa_rpa_by;\n            }\n            else\n            {\n                _4695 = _689_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4709 = _689_fa_rpa_bz;\n            }\n            else\n            {\n                _4709 = _689_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4667;\n                float4 param_2 = _4681;\n                float4 param_3 = _4695;\n                float4 param_4 = _4709;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5478 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5478, _5478) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5478), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5506;\n            if (L.aniso >= 0.0f)\n            {\n                _5506 = L.b;\n            }\n            else\n            {\n                _5506 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5506, v), _5506), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5537 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5537.x) + (L.f90.xxx * _5537.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5607 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5607.x) + _5607.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_689_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_689_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6457 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6461 = fa_xm_origin(param_1);\n    float2 _6467 = (uv * _6457) - 0.5f.xx;\n    float2 _6470 = frac(_6467);\n    float2 _6473 = floor(_6467);\n    float2 param_2 = _6457;\n    float2 param_3 = _6461;\n    float2 param_4 = _6473;\n    float2 param_5 = _6457;\n    float2 param_6 = _6461;\n    float2 param_7 = _6473 + float2(1.0f, 0.0f);\n    float2 param_8 = _6457;\n    float2 param_9 = _6461;\n    float2 param_10 = _6473 + float2(0.0f, 1.0f);\n    float2 param_11 = _6457;\n    float2 param_12 = _6461;\n    float2 param_13 = _6473 + 1.0f.xx;\n    float3 _6515 = _6470.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6515), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6515), _6470.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6534 = max(_689_fa_tr_b.w - 1.0f, 0.0f);\n    float _6538 = clamp(lod, 0.0f, _6534);\n    int _6542 = int(floor(_6538));\n    int param = _6542;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6552 = float(_6542);\n    float _6553 = _6538 - _6552;\n    bool _6555 = _6553 > 0.001000000047497451305389404296875f;\n    bool _6562;\n    if (_6555)\n    {\n        _6562 = _6552 < _6534;\n    }\n    else\n    {\n        _6562 = _6555;\n    }\n    if (_6562)\n    {\n        int param_2 = _6542 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6553.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6588 = fa_env_brdf(param, param_1);\n    float3 _6612 = ((1.0f.xxx - clamp((f0 * _6588.x) + (f90.xxx * _6588.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6612;\n    float _6618 = max(s.thickness, 0.0f);\n    bool _6623 = _6618 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6623)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6618);\n    }\n    bool _6648 = _689_fa_tr_a.w > 1.5f;\n    bool _6654;\n    if (_6648)\n    {\n        _6654 = _689_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6654 = _6648;\n    }\n    bool _6661;\n    if (!_6654)\n    {\n        _6661 = _689_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6661 = _6654;\n    }\n    if (_6661)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6676 = float4(fa_world_pos, 1.0f);\n    float _6681 = dot(_689_fa_ct_vpw, _6676);\n    float2 uv0 = 0.5f.xx;\n    if (_6681 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6699 = float2(dot(_689_fa_ct_vpx, _6676), dot(_689_fa_ct_vpy, _6676)) / _6681.xx;\n        float _6707;\n        if (_689_fa_ct_a.y > 0.5f)\n        {\n            _6707 = (_6699.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6707 = 0.5f - (_6699.y * 0.5f);\n        }\n        uv0 = float2((_6699.x * 0.5f) + 0.5f, _6707);\n    }\n    if (_689_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6728 = fa_xm_size(param_2);\n        float2 _6736 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6728);\n        if (fa_screen_tex.Load(int3(int2(_6736), 0)).w > 0.5f)\n        {\n            int _6756 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6779 = abs(dx) > _6756;\n                    bool _6787;\n                    if (!_6779)\n                    {\n                        _6787 = abs(dy) > _6756;\n                    }\n                    else\n                    {\n                        _6787 = _6779;\n                    }\n                    if (_6787)\n                    {\n                        continue;\n                    }\n                    float4 _6808 = fa_screen_tex.Load(int3(int2(clamp(_6736 + float2(float(dx), float(dy)), 0.0f.xx, _6728 - 1.0f.xx)), 0));\n                    if (_6808.w > 0.5f)\n                    {\n                        acc += _6808.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6612 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6623)\n    {\n        float4 _6856 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6618), 1.0f);\n        float _6861 = dot(_689_fa_ct_vpw, _6856);\n        uv = 0.5f.xx;\n        if (_6861 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6878 = float2(dot(_689_fa_ct_vpx, _6856), dot(_689_fa_ct_vpy, _6856)) / _6861.xx;\n            float _6886;\n            if (_689_fa_ct_a.y > 0.5f)\n            {\n                _6886 = (_6878.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6886 = 0.5f - (_6878.y * 0.5f);\n            }\n            uv = float2((_6878.x * 0.5f) + 0.5f, _6886);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_689_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2421_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3380 = int(_2421_fa_shadow_cfg.x + 0.5f);\n    float _3390 = dot(world - _2421_fa_shadow_eye.xyz, _2421_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3395 = _3380 > 0;\n    bool _3404;\n    if (_3395)\n    {\n        int param = _3380 - 1;\n        _3404 = _3390 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3404 = _3395;\n    }\n    if (_3404)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3410 = _3380 > 1;\n        bool _3417;\n        if (_3410)\n        {\n            _3417 = _3390 > _2421_fa_shadow_split.x;\n        }\n        else\n        {\n            _3417 = _3410;\n        }\n        if (_3417)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3423 = _3380 > 2;\n        bool _3430;\n        if (_3423)\n        {\n            _3430 = _3390 > _2421_fa_shadow_split.y;\n        }\n        else\n        {\n            _3430 = _3423;\n        }\n        if (_3430)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3436 = _3380 > 3;\n        bool _3443;\n        if (_3436)\n        {\n            _3443 = _3390 > _2421_fa_shadow_split.z;\n        }\n        else\n        {\n            _3443 = _3436;\n        }\n        if (_3443)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8241 = int2(frag) & int2(3, 3);\n    int _8244 = _8241.x;\n    int _8247 = _8241.y;\n    int _8248 = _8247 & 1;\n    int _8261 = _8247 >> 1;\n    return (float((4 * ((2 * ((_8244 & 1) ^ _8248)) + _8248)) + ((2 * ((_8244 >> 1) ^ _8261)) + _8261)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8284 = _689_fa_retro.z > 0.5f;\n    if (_8284)\n    {\n        float3 param = c;\n        float3 _8289 = fa_linear_to_srgb(param);\n        c = _8289;\n    }\n    float _8294 = exp2(_689_fa_retro.x) - 1.0f;\n    float _8299;\n    if (_689_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8299 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8299 = 0.5f;\n    }\n    c = floor((c * _8294) + _8299.xxx) / _8294.xxx;\n    if (_8284)\n    {\n        float3 param_2 = c;\n        float3 _8325 = fa_srgb_to_linear(param_2);\n        c = _8325;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10932 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10932 = -_10932;\n    }\n    float2 param = fa_uv;\n    float2 _10123 = fa_retro_uv(param);\n    float3 _10133 = normalize(_689_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10945 = { fa_world_pos, _10932, fa_world_tangent, _10123, fa_vertex_color, _10133, gl_FrontFacing };\n    SurfaceInput param_2 = _10945;\n    Surface _10141 = fa_standard_surface(param_2);\n    float3 _10963 = _10141.albedo;\n    float _10964 = _10141.alpha;\n    float3 _10965 = _10141.normal;\n    float _10966 = _10141.metallic;\n    float _10967 = _10141.roughness;\n    float _10968 = _10141.occlusion;\n    float3 _10969 = _10141.emission;\n    float _10970 = _10141.clearcoat;\n    float _10971 = _10141.clearcoat_roughness;\n    float3 _10972 = _10141.sheen_color;\n    float _10973 = _10141.sheen_roughness;\n    float _10974 = _10141.anisotropy;\n    float _10975 = _10141.anisotropy_rotation;\n    float _10976 = _10141.specular;\n    float _10977 = _10141.ior;\n    float3 _10978 = _10141.specular_color;\n    float _10979 = _10141.transmission;\n    float _10980 = _10141.thickness;\n    float3 _10981 = _10141.attenuation_color;\n    float _10982 = _10141.attenuation_distance;\n    float _10983 = _10141.hair;\n    float _10984 = _10141.hair_shift;\n    float _10985 = _10141.hair_secondary_shift;\n    float3 _10986 = _10141.hair_secondary_color;\n    float _10987 = _10141.hair_wrap;\n    float2 _10988 = _10141.hair_flow;\n    SurfaceInput _10953 = { fa_world_pos, _10932, fa_world_tangent, _10123, fa_vertex_color, _10133, gl_FrontFacing };\n    SurfaceInput param_3 = _10953;\n    Surface param_4 = _10141;\n    surface(param_3, param_4);\n    _10963 = param_4.albedo;\n    _10964 = param_4.alpha;\n    _10965 = param_4.normal;\n    _10966 = param_4.metallic;\n    _10967 = param_4.roughness;\n    _10968 = param_4.occlusion;\n    _10969 = param_4.emission;\n    _10970 = param_4.clearcoat;\n    _10971 = param_4.clearcoat_roughness;\n    _10972 = param_4.sheen_color;\n    _10973 = param_4.sheen_roughness;\n    _10974 = param_4.anisotropy;\n    _10975 = param_4.anisotropy_rotation;\n    _10976 = param_4.specular;\n    _10977 = param_4.ior;\n    _10978 = param_4.specular_color;\n    _10979 = param_4.transmission;\n    _10980 = param_4.thickness;\n    _10981 = param_4.attenuation_color;\n    _10982 = param_4.attenuation_distance;\n    _10983 = param_4.hair;\n    _10984 = param_4.hair_shift;\n    _10985 = param_4.hair_secondary_shift;\n    _10986 = param_4.hair_secondary_color;\n    _10987 = param_4.hair_wrap;\n    _10988 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10932;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10963 = param_7;\n    _10965 = param_8;\n    if (_689_fa_emissive.w < 0.5f)\n    {\n        Surface _11094 = { _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977, _10978, _10979, _10980, _10981, _10982, _10983, _10984, _10985, _10986, _10987, _10988 };\n        Surface param_9 = _11094;\n        float3 param_10 = _10932;\n        fa_apply_weather(param_9, param_10);\n        _10963 = param_9.albedo;\n        _10964 = param_9.alpha;\n        _10965 = param_9.normal;\n        _10966 = param_9.metallic;\n        _10967 = param_9.roughness;\n        _10968 = param_9.occlusion;\n        _10969 = param_9.emission;\n        _10970 = param_9.clearcoat;\n        _10971 = param_9.clearcoat_roughness;\n        _10972 = param_9.sheen_color;\n        _10973 = param_9.sheen_roughness;\n        _10974 = param_9.anisotropy;\n        _10975 = param_9.anisotropy_rotation;\n        _10976 = param_9.specular;\n        _10977 = param_9.ior;\n        _10978 = param_9.specular_color;\n        _10979 = param_9.transmission;\n        _10980 = param_9.thickness;\n        _10981 = param_9.attenuation_color;\n        _10982 = param_9.attenuation_distance;\n        _10983 = param_9.hair;\n        _10984 = param_9.hair_shift;\n        _10985 = param_9.hair_secondary_shift;\n        _10986 = param_9.hair_secondary_color;\n        _10987 = param_9.hair_wrap;\n        _10988 = param_9.hair_flow;\n    }\n    float param_11 = _10964;\n    float _10180 = fa_alpha_clip(param_11);\n    _10964 = _10180;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_689_fa_emissive.w > 0.5f)\n    {\n        result = _10963;\n    }\n    else\n    {\n        float3 _10199 = normalize(_10965);\n        float _10206 = clamp(_10966, 0.0f, 1.0f);\n        float _10210 = clamp(_10967, 0.0500000007450580596923828125f, 1.0f);\n        float _10214 = _10210 * _10210;\n        float _10218 = _10214 * _10214;\n        float _10223 = max(dot(_10199, _10133), 9.9999997473787516355514526367188e-05f);\n        float _10229 = 1.0f - _10206;\n        float _10230 = clamp(_10979, 0.0f, 1.0f) * _10229;\n        float3 _10239 = (_10963 * _10229) * (1.0f - _10230);\n        float3 _10246 = lerp(0.039999999105930328369140625f.xxx, _10963, _10206.xxx);\n        float3 f0 = _10246;\n        SurfaceInput _10961 = { fa_world_pos, _10932, fa_world_tangent, _10123, fa_vertex_color, _10133, gl_FrontFacing };\n        SurfaceInput param_12 = _10961;\n        Surface _11147 = { _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977, _10978, _10979, _10980, _10981, _10982, _10983, _10984, _10985, _10986, _10987, _10988 };\n        Surface param_13 = _11147;\n        float3 param_14 = _10199;\n        float3 param_15 = _10133;\n        float param_16 = _10206;\n        float param_17 = _10210;\n        float3 param_18 = _10246;\n        FaLayers _10262 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10199;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10239) * _10968;\n        if (_10262.on)\n        {\n            lit *= _10262.base_scale;\n        }\n        int _10284 = fa_cl_ndir + fa_cl_local;\n        float _10372;\n        for (int ln = 0; ln < _10284; ln++)\n        {\n            int param_20 = ln;\n            int _10297 = fa_cl_light(param_20);\n            int param_21 = _10297;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _10932;\n            bool _10310 = _689_fa_leaf_a.x > 0.0f;\n            bool _10317;\n            if (_10310)\n            {\n                int param_22 = _10297;\n                _10317 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10317 = _10310;\n            }\n            if (_10317)\n            {\n                int param_23 = _10297;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _10932;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10297;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10336 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10343 = dot(_10199, _10336.direction);\n            float _10344 = max(_10343, 0.0f);\n            float _10350 = _10336.attenuation * _10336.shadow;\n            float3 _10355 = normalize(_10336.direction + _10133);\n            float _10360 = max(dot(_10199, _10355), 0.0f);\n            float _10365 = max(dot(_10133, _10355), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10262.on)\n                {\n                    _10372 = _10262.f90;\n                }\n                else\n                {\n                    _10372 = 1.0f;\n                }\n                int param_29 = _10297;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10199;\n                float3 param_32 = _10133;\n                float3 param_33 = _10239;\n                float3 param_34 = f0;\n                float param_35 = _10372;\n                float param_36 = _10210;\n                float param_37 = _10223;\n                float param_38 = _10350;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10262.on)\n                {\n                    FaLayers param_39 = _10262;\n                    float3 param_40 = area;\n                    int param_41 = _10297;\n                    float3 param_42 = _10199;\n                    float3 param_43 = _10133;\n                    float3 param_44 = _10336.direction;\n                    float param_45 = _10223;\n                    float param_46 = _10350;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10262.on)\n                {\n                    FaLayers param_47 = _10262;\n                    float3 param_48 = _10239;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10199;\n                    float3 param_51 = _10133;\n                    float3 param_52 = _10336.direction;\n                    float3 param_53 = _10355;\n                    float param_54 = _10344;\n                    float param_55 = _10223;\n                    float param_56 = _10360;\n                    float param_57 = _10365;\n                    float param_58 = _10214;\n                    float param_59 = _10218;\n                    int param_60 = _10297;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10350));\n                }\n                else\n                {\n                    float _10474 = ((_10360 * _10360) * (_10218 - 1.0f)) + 1.0f;\n                    int param_61 = _10297;\n                    lit += (((_10239 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10365, 5.0f))) * (((_10218 / ((3.1415927410125732421875f * _10474) * _10474)) * (0.5f / max(lerp((2.0f * _10344) * _10223, _10344 + _10223, _10214), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10344))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10344 * _10350));\n                }\n            }\n            if (_10310 && (!fa_light_is_area))\n            {\n                float _10542 = clamp(-_10343, 0.0f, 1.0f);\n                if (_10542 > 0.0f)\n                {\n                    int param_62 = _10297;\n                    lit += (((_10239 * _689_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10350 * _10542) * pow(clamp(dot(_10133, -_10336.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _689_fa_leaf_a.y)) * _689_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_63 = _10262;\n        float3 param_64 = _10199;\n        float3 param_65 = _10133;\n        float3 param_66 = f0;\n        float param_67 = _10210;\n        float param_68 = _10968;\n        lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n        if (_10230 > 0.0f)\n        {\n            float _10603;\n            if (_10262.on)\n            {\n                _10603 = _10262.f90;\n            }\n            else\n            {\n                _10603 = 1.0f;\n            }\n            float _10611;\n            if (_10262.on)\n            {\n                _10611 = _10262.base_scale;\n            }\n            else\n            {\n                _10611 = 1.0f;\n            }\n            Surface _11174 = { _10963, _10964, _10965, _10966, _10967, _10968, _10969, _10970, _10971, _10972, _10973, _10974, _10975, _10976, _10977, _10978, _10979, _10980, _10981, _10982, _10983, _10984, _10985, _10986, _10987, _10988 };\n            Surface param_69 = _11174;\n            float3 param_70 = _10199;\n            float3 param_71 = _10133;\n            float param_72 = _10210;\n            float3 param_73 = f0;\n            float param_74 = _10603;\n            float param_75 = _10611;\n            float param_76 = _10230;\n            float param_77 = fa_tr_blend;\n            float3 _10635 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n            fa_tr_blend = param_77;\n            lit += _10635;\n        }\n        result = lit;\n    }\n    float3 _10642 = result;\n    float3 _10643 = _10642 + _10969;\n    result = _10643;\n    float3 param_78 = _10643;\n    float3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _10652 = _689_fa_fog.w > 0.0f;\n    bool _10659;\n    if (!_10652)\n    {\n        _10659 = _689_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10659 = _10652;\n    }\n    if (_10659)\n    {\n        float3 _10668 = fa_world_pos - _689_fa_camera_pos.xyz;\n        float _10674 = dot(_10668, _689_fa_fog_c.xyz);\n        bool _10678 = _689_fa_fog_c.w > 0.5f;\n        float _10679;\n        if (_10678)\n        {\n            _10679 = _10674;\n        }\n        else\n        {\n            _10679 = length(_10668);\n        }\n        float _10691 = _10679 - _689_fa_fog_b.x;\n        if (_10691 > 0.0f)\n        {\n            float _10700 = _689_fa_fog.w * _10691;\n            float tau = _10700 * _10700;\n            if (_689_fa_fog_b.y > 0.0f)\n            {\n                float _10716;\n                if (_10678)\n                {\n                    _10716 = fa_world_pos.y - (_689_fa_fog_c.y * _10674);\n                }\n                else\n                {\n                    _10716 = _689_fa_camera_pos.y;\n                }\n                float _10737 = lerp(_10716, fa_world_pos.y, clamp(_689_fa_fog_b.x / _10679, 0.0f, 1.0f));\n                float _10741 = fa_world_pos.y - _10737;\n                float _10746 = _10737 - _689_fa_fog_b.z;\n                float _10751 = fa_world_pos.y - _689_fa_fog_b.z;\n                bool _10754 = _10746 <= 0.0f;\n                bool _10755 = !_10754;\n                bool _10761;\n                if (_10755)\n                {\n                    _10761 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10761 = _10754;\n                }\n                float _10762;\n                if (_10761)\n                {\n                    _10762 = _689_fa_fog_b.y;\n                }\n                else\n                {\n                    _10762 = _689_fa_fog_b.y * exp(-min(_689_fa_fog_b.w * _10746, 80.0f));\n                }\n                bool _10789;\n                if (_10755)\n                {\n                    _10789 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10789 = _10754;\n                }\n                float _10790;\n                if (_10789)\n                {\n                    _10790 = _689_fa_fog_b.y * _10746;\n                }\n                else\n                {\n                    _10790 = (_689_fa_fog_b.y * (1.0f - exp(-min(_689_fa_fog_b.w * _10746, 80.0f)))) / _689_fa_fog_b.w;\n                }\n                bool _10815 = _10751 <= 0.0f;\n                bool _10822;\n                if (!_10815)\n                {\n                    _10822 = _689_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10822 = _10815;\n                }\n                float _10823;\n                if (_10822)\n                {\n                    _10823 = _689_fa_fog_b.y * _10751;\n                }\n                else\n                {\n                    _10823 = (_689_fa_fog_b.y * (1.0f - exp(-min(_689_fa_fog_b.w * _10751, 80.0f)))) / _689_fa_fog_b.w;\n                }\n                float _10850;\n                if (abs(_10741) < 0.001000000047497451305389404296875f)\n                {\n                    _10850 = _10762;\n                }\n                else\n                {\n                    _10850 = (_10823 - _10790) / _10741;\n                }\n                tau += (_10691 * max(_10850, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_689_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10679 - _689_fa_retro_b.x) / max(_689_fa_retro_b.y - _689_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _689_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10903 = 1.0f - fa_tr_blend;\n        result /= _10903.xxx;\n        _10964 *= _10903;\n    }\n    if (_689_fa_retro.x > 0.0f)\n    {\n        float3 param_80 = result;\n        float3 _10920 = fa_retro_depth(param_80);\n        result = _10920;\n    }\n    fa_frag_color = float4(result, _10964);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_8163",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _335_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(_335_fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexIndex >= _367)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexIndex) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _731 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _731;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _97 = _89_fa_retro.x > 0.0f;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _738 = _574.world_pos;\n    fa_world_pos = _738;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    float4 _601 = mul(float4(_738, 1.0f), _89_fa_view_proj);\n    float4 clip = _601;\n    float4 param_6 = _601;\n    float4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 16,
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
            "inst_name": "_8163",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n    float4 _69_fa_wind_a : packoffset(c14);\n    float4 _69_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _348 = abs(weights[i]);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * _348);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * _348);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * _348);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _589 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _589;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _438 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _596 = _438.world_pos;\n    fa_world_pos = _596;\n    fa_world_normal = _438.world_normal;\n    fa_world_tangent = _438.world_tangent;\n    fa_vertex_color = _438.color;\n    float4 _465 = mul(float4(_596, 1.0f), _69_fa_view_proj);\n    float4 clip = _465;\n    float4 param_6 = _465;\n    float4 _468 = fa_retro_snap(param_6);\n    clip = _468;\n    float2 param_7 = _438.uv;\n    float4 param_8 = _468;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _549 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_549, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "inst_name": "_8163",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n    float4 _95_fa_wind_a : packoffset(c14);\n    float4 _95_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _335_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _175 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_175 >> 16) & 255), float((_175 >> 8) & 255), float(_175 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _469 = int(_335_fa_skin_info.y);\n    return (_469 == (-2)) ? fa_anim_header : _469;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _479 = fa_morph_header();\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    float4 _488 = fa_pal_texel(param);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (gl_VertexIndex >= _498)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        float4 _550 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + gl_VertexIndex) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _632 = tangent;\n    float3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n    bool _648;\n    if (shading)\n    {\n        _648 = int(_335_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _648 = shading;\n    }\n    if (_648)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_507 & 2) != 0)\n        {\n            float4 _664 = tangent;\n            float4 _666 = tangent;\n            float4 _671 = tangent;\n            float3 _673 = _671.xyz * rsqrt(max(dot(_664.xyz, _666.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _673.x;\n            tangent.y = _673.y;\n            tangent.z = _673.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_335_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _374 = abs(weights[i]);\n        int param = _369;\n        r0 += (fa_pal_texel(param) * _374);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1) * _374);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2) * _374);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _871 = { mul(float4(position, 1.0f), model).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _871;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _103 = _95_fa_retro.x > 0.0f;\n    bool _110;\n    if (_103)\n    {\n        _110 = p.w > 0.0f;\n    }\n    else\n    {\n        _110 = _103;\n    }\n    if (_110)\n    {\n        float2 _124 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _125 = p;\n        float _128 = p.w;\n        float _139 = p.w;\n        float2 _140 = (floor(((_125.xy / _128.xx) * _124) + 0.5f.xx) / _124) * _139;\n        p.x = _140.x;\n        p.y = _140.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _152;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _152 = uv * p.w;\n    }\n    else\n    {\n        _152 = uv;\n    }\n    return _152;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _705 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _878 = _705.world_pos;\n    fa_world_pos = _878;\n    fa_world_normal = _705.world_normal;\n    fa_world_tangent = _705.world_tangent;\n    fa_vertex_color = _705.color;\n    float4 _732 = mul(float4(_878, 1.0f), _95_fa_view_proj);\n    float4 clip = _732;\n    float4 param_6 = _732;\n    float4 _735 = fa_retro_snap(param_6);\n    clip = _735;\n    float2 param_7 = _705.uv;\n    float4 param_8 = _735;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _836 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_836, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_95",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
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
            "inst_name": "_8163",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n    float4 _75_fa_wind_a : packoffset(c14);\n    float4 _75_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _614 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _614;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _621 = _362.world_pos;\n    float4 _373 = float4(_621, 1.0f);\n    fa_world_pos = _621;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = mul(_373, _75_fa_view_proj);\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_621 + mul(_462, fa_prev_model()).xyz) - mul(_462, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _162_fa_camera_pos : packoffset(c0);\n    float4 _162_fa_ambient : packoffset(c1);\n    float4 _162_fa_base_color : packoffset(c2);\n    float4 _162_fa_emissive : packoffset(c3);\n    float4 _162_fa_model_emissive : packoffset(c4);\n    float4 _162_fa_pbr : packoffset(c5);\n    float4 _162_fa_maps : packoffset(c6);\n    float4 _162_fa_fog : packoffset(c7);\n    float4 _162_fa_fog_b : packoffset(c8);\n    float4 _162_fa_fog_c : packoffset(c9);\n    float4 _162_fa_counts : packoffset(c10);\n    float4 _162_fa_env_sky : packoffset(c11);\n    float4 _162_fa_env_horizon : packoffset(c12);\n    float4 _162_fa_time : packoffset(c13);\n    float4 _162_fa_cl_vpx : packoffset(c14);\n    float4 _162_fa_cl_vpy : packoffset(c15);\n    float4 _162_fa_cl_vpw : packoffset(c16);\n    float4 _162_fa_cl_fwd : packoffset(c17);\n    float4 _162_fa_cl_grid : packoffset(c18);\n    float4 _162_fa_cl_info : packoffset(c19);\n    float4 _162_fa_layers_a : packoffset(c20);\n    float4 _162_fa_layers_b : packoffset(c21);\n    float4 _162_fa_layers_c : packoffset(c22);\n    float4 _162_fa_layers_d : packoffset(c23);\n    float4 _162_fa_ct_a : packoffset(c24);\n    float4 _162_fa_ct_b : packoffset(c25);\n    float4 _162_fa_ct_vpx : packoffset(c26);\n    float4 _162_fa_ct_vpy : packoffset(c27);\n    float4 _162_fa_ct_vpw : packoffset(c28);\n    float4 _162_fa_ct_fwd : packoffset(c29);\n    float4 _162_fa_tr_a : packoffset(c30);\n    float4 _162_fa_tr_b : packoffset(c31);\n    float4 _162_fa_probe_sh[9] : packoffset(c32);\n    float4 _162_fa_atlas : packoffset(c41);\n    float4 _162_fa_rpa_tile : packoffset(c42);\n    float4 _162_fa_rpa_pos : packoffset(c43);\n    float4 _162_fa_rpa_bx : packoffset(c44);\n    float4 _162_fa_rpa_by : packoffset(c45);\n    float4 _162_fa_rpa_bz : packoffset(c46);\n    float4 _162_fa_rpb_tile : packoffset(c47);\n    float4 _162_fa_rpb_pos : packoffset(c48);\n    float4 _162_fa_rpb_bx : packoffset(c49);\n    float4 _162_fa_rpb_by : packoffset(c50);\n    float4 _162_fa_rpb_bz : packoffset(c51);\n    float4 _162_fa_gi : packoffset(c52);\n    float4 _162_fa_gi_px : packoffset(c53);\n    float4 _162_fa_retro : packoffset(c54);\n    float4 _162_fa_retro_b : packoffset(c55);\n    float4 _162_fa_layers_e : packoffset(c56);\n    float4 _162_fa_layers_f : packoffset(c57);\n    float4 _162_fa_leaf_a : packoffset(c58);\n    float4 _162_fa_leaf_b : packoffset(c59);\n    float4 _162_fa_weather : packoffset(c60);\n    float4 _162_fa_weather2 : packoffset(c61);\n    float4 _162_fa_weather3 : packoffset(c62);\n    float4 _162_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _211_alphaCutoff : packoffset(c0);\n    float _211_fa_pad0 : packoffset(c0.y);\n    float _211_fa_pad1 : packoffset(c0.z);\n    float _211_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _288;\n    if (_162_fa_retro_b.z > 0.5f)\n    {\n        _288 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _288 = uv;\n    }\n    return _288;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _271 = fa_linear_to_srgb(param);\n        c = _271;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _280 = fa_srgb_to_linear(param_1);\n            c = _280;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _100 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _128 = normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _131;\n    if (i.front_facing)\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param = _162_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _333 = fa_tex_fix(param_2, param_3);\n    float4 _1029 = base_t;\n    _1029.x = _333.x;\n    _1029.y = _333.y;\n    _1029.z = _333.z;\n    base_t = _1029;\n    float4 _349 = (_1029 * _162_fa_base_color) * i.vertex_color;\n    float3 _972 = i.world_normal;\n    float2 _995 = 0.0f.xx;\n    if (_162_fa_maps.z > 0.5f)\n    {\n        float param_4 = _162_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _387 = fa_tex_fix(param_6, param_7);\n        float3 m = (_387 * 2.0f) - 1.0f.xxx;\n        bool _394 = _162_fa_layers_f.w > 0.5f;\n        bool _401;\n        if (_394)\n        {\n            _401 = _162_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _995 = m.xy;\n        }\n        else\n        {\n            float3 _410 = m;\n            float2 _412 = _410.xy * _162_fa_maps.x;\n            float3 _1037 = _410;\n            _1037.x = _412.x;\n            _1037.y = _412.y;\n            m = _1037;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1037;\n            _972 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_10 = _162_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _443 = fa_tex_fix(param_12, param_13);\n    float4 _1040 = mrt;\n    _1040.x = _443.x;\n    _1040.y = _443.y;\n    _1040.z = _443.z;\n    mrt = _1040;\n    float4 _475 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w);\n    float param_14 = _162_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _475.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _487 = fa_tex_fix(param_16, param_17);\n    float param_18 = _162_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _162_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _519 = fa_tex_fix(param_20, param_21);\n    float _977 = _162_fa_layers_a.x;\n    float _978 = _162_fa_layers_a.y;\n    float _981 = _162_fa_layers_a.z;\n    float _980 = _162_fa_layers_b.w;\n    float _983 = _162_fa_layers_c.x;\n    if (_162_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_162_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _977 *= _487.y;\n            _978 *= _487.z;\n            _980 *= _475.w;\n        }\n        if (_162_fa_layers_c.z > 1.5f)\n        {\n            _981 *= mrt.x;\n            _983 *= mrt.w;\n        }\n    }\n    Surface _1022 = { _349.xyz, _349.w, _972, clamp(_162_fa_pbr.x * _443.z, 0.0f, 1.0f), clamp(_162_fa_pbr.y * _443.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_162_fa_maps.y * (_487.x - 1.0f)), _162_fa_emissive.xyz + (_162_fa_model_emissive.xyz * _519), _977, _978, _162_fa_layers_b.xyz, _980, _981, _162_fa_layers_a.w, _983, _162_fa_layers_c.y, _162_fa_layers_d.xyz, _162_fa_tr_a.x, _162_fa_tr_a.y, _162_fa_tr_b.xyz, _162_fa_tr_a.z, _162_fa_layers_e.x, _162_fa_layers_e.y, _162_fa_layers_e.z, _162_fa_layers_f.xyz, _162_fa_layers_e.w, _995 };\n    return _1022;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _211_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_162_fa_gi.w != 0.0f)\n    {\n        float _172 = fa_dither_noise();\n        bool _175;\n        if (_162_fa_gi.w > 0.0f)\n        {\n            _175 = _172 >= _162_fa_gi.w;\n        }\n        else\n        {\n            _175 = _172 < (-_162_fa_gi.w);\n        }\n        if (_175)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _843 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _843 = -_843;\n    }\n    float2 param = fa_uv;\n    float2 _689 = fa_retro_uv(param);\n    float3 _699 = normalize(_162_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _856 = { fa_world_pos, _843, fa_world_tangent, _689, fa_vertex_color, _699, gl_FrontFacing };\n    SurfaceInput param_1 = _856;\n    Surface _704 = fa_standard_surface(param_1);\n    float3 _867 = _704.normal;\n    SurfaceInput _864 = { fa_world_pos, _843, fa_world_tangent, _689, fa_vertex_color, _699, gl_FrontFacing };\n    SurfaceInput param_2 = _864;\n    Surface param_3 = _704;\n    surface(param_2, param_3);\n    _867 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _714 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _720 = normalize(_867);\n    float3 _735 = normalize(float3(dot(fa_pre_r0, _720), dot(fa_pre_r1, _720), dot(fa_pre_r2, _720)));\n    float _747 = _735.z;\n    float2 e = _735.xy / ((abs(_735.x) + abs(_735.y)) + abs(_747)).xx;\n    if (_747 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _790 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _797;\n    if (_790)\n    {\n        _797 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _797 = _790;\n    }\n    if (_797)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _112_fa_view_proj : packoffset(c0);\n    row_major float4x4 _112_fa_light_vp : packoffset(c4);\n    float4 _112_fa_uv_scale : packoffset(c8);\n    float4 _112_fa_time : packoffset(c9);\n    float4 _112_fa_lm_so : packoffset(c10);\n    float4 _112_fa_retro : packoffset(c11);\n    float4 _112_fa_weather : packoffset(c12);\n    float4 _112_fa_weather2 : packoffset(c13);\n    float4 _112_fa_wind_a : packoffset(c14);\n    float4 _112_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _361_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _797_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _797_fa_vel_prev_vp : packoffset(c4);\n    float4 _797_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(_361_fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexIndex >= _393)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexIndex) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _112_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1086 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1086;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _119 = _112_fa_retro.x > 0.0f;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0f;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112_fa_retro.x * _112_fa_retro.y, _112_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_112_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexIndex >= _604)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexIndex) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _688 = int(_361_fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1093 = _816.world_pos;\n    float4 _827 = float4(_1093, 1.0f);\n    fa_world_pos = _1093;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = mul(_827, _112_fa_view_proj);\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_827, _112_fa_light_vp).z;\n    fa_pre_r0 = float3(_112_fa_light_vp[0].x, _112_fa_light_vp[1].x, _112_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112_fa_light_vp[0].y, _112_fa_light_vp[1].y, _112_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112_fa_light_vp[0].z, _112_fa_light_vp[1].z, _112_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_827, _797_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1093 + mul(_915, fa_prev_model()).xyz) - mul(_915, model).xyz, 1.0f), _797_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 16,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n    float4 _95_fa_wind_a : packoffset(c14);\n    float4 _95_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _636_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _636_fa_vel_prev_vp : packoffset(c4);\n    float4 _636_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _371 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _376 = abs(weights[i]);\n        int param = _371;\n        r0 += (fa_pal_texel(param) * _376);\n        int param_1 = _371 + 1;\n        r1 += (fa_pal_texel(param_1) * _376);\n        int param_2 = _371 + 2;\n        r2 += (fa_pal_texel(param_2) * _376);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _928 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _928;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _497 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _502 = abs(weights[i]);\n        int param = _497;\n        r0 += (fa_prev_pal_texel(param) * _502);\n        int param_1 = _497 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * _502);\n        int param_2 = _497 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * _502);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _825 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_825, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _640;\n    if (has_prev)\n    {\n        _640 = _636_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _640 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _935 = _655.world_pos;\n    float4 _666 = float4(_935, 1.0f);\n    fa_world_pos = _935;\n    fa_world_normal = _655.world_normal;\n    fa_world_tangent = _655.world_tangent;\n    fa_vertex_color = _655.color;\n    float4 _685 = mul(_666, _95_fa_view_proj);\n    float4 clip = _685;\n    float4 param_6 = _685;\n    float4 _691 = fa_retro_snap(param_6);\n    clip = _691;\n    float2 param_7 = _655.uv;\n    float4 param_8 = _691;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_666, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_640)\n    {\n        float4 _755 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_666, _636_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_935 + mul(_755, fa_prev_model()).xyz) - mul(_755, model).xyz, 1.0f), _636_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _885 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_885, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "inst_name": "_636",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _126_fa_view_proj : packoffset(c0);\n    row_major float4x4 _126_fa_light_vp : packoffset(c4);\n    float4 _126_fa_uv_scale : packoffset(c8);\n    float4 _126_fa_time : packoffset(c9);\n    float4 _126_fa_lm_so : packoffset(c10);\n    float4 _126_fa_retro : packoffset(c11);\n    float4 _126_fa_weather : packoffset(c12);\n    float4 _126_fa_weather2 : packoffset(c13);\n    float4 _126_fa_wind_a : packoffset(c14);\n    float4 _126_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _369_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1056_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1056_fa_vel_prev_vp : packoffset(c4);\n    float4 _1056_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _628 = int(_369_fa_skin_info.y);\n    return (_628 == (-2)) ? fa_anim_header : _628;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _638 = fa_morph_header();\n    if (_638 < 0)\n    {\n        return;\n    }\n    int param = _638;\n    float4 _647 = fa_pal_texel(param);\n    int _653 = min(int(_647.x), 64);\n    int _657 = int(_647.y);\n    int _662 = max(int(_647.z), 1);\n    int _666 = int(_647.w);\n    int _669 = _666 & 1;\n    int _670 = 1 + _669;\n    int _674 = _670 + ((_666 >> 1) & 1);\n    if (gl_VertexIndex >= _657)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _714;\n    for (int i = 0; i < _653; i++)\n    {\n        int param_1 = (_638 + 1) + (i >> 1);\n        float4 _709 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _714 = _709.xy;\n        }\n        else\n        {\n            _714 = _709.zw;\n        }\n        int _732 = ((int(_714.x) * _657) + gl_VertexIndex) * _674;\n        int param_2 = _732;\n        int param_3 = _662;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _714.y);\n        if (shading)\n        {\n            if (_669 != 0)\n            {\n                int param_4 = _732 + 1;\n                int param_5 = _662;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _714.y);\n            }\n            if ((_666 & 2) != 0)\n            {\n                int param_6 = _732 + _670;\n                int param_7 = _662;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _714.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _791 = tangent;\n    float3 _793 = _791.xyz + dt;\n    tangent.x = _793.x;\n    tangent.y = _793.y;\n    tangent.z = _793.z;\n    bool _807;\n    if (shading)\n    {\n        _807 = int(_369_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _807 = shading;\n    }\n    if (_807)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_666 & 2) != 0)\n        {\n            float4 _823 = tangent;\n            float4 _825 = tangent;\n            float4 _830 = tangent;\n            float3 _832 = _830.xyz * rsqrt(max(dot(_823.xyz, _825.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _832.x;\n            tangent.y = _832.y;\n            tangent.z = _832.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_369_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _402 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _407 = abs(weights[i]);\n        int param = _402;\n        r0 += (fa_pal_texel(param) * _407);\n        int param_1 = _402 + 1;\n        r1 += (fa_pal_texel(param_1) * _407);\n        int param_2 = _402 + 2;\n        r2 += (fa_pal_texel(param_2) * _407);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _126_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1365 = { mul(float4(position, 1.0f), model).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _126_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1365;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _133 = _126_fa_retro.x > 0.0f;\n    bool _140;\n    if (_133)\n    {\n        _140 = p.w > 0.0f;\n    }\n    else\n    {\n        _140 = _133;\n    }\n    if (_140)\n    {\n        float2 _154 = float2(_126_fa_retro.x * _126_fa_retro.y, _126_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_126_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_369_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _528 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _533 = abs(weights[i]);\n        int param = _528;\n        r0 += (fa_prev_pal_texel(param) * _533);\n        int param_1 = _528 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * _533);\n        int param_2 = _528 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * _533);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _859 = fa_pal_texel(param);\n    int _864 = min(int(_859.x), 64);\n    int _868 = int(_859.y);\n    int _873 = max(int(_859.z), 1);\n    int _877 = int(_859.w);\n    int _885 = (1 + (_877 & 1)) + ((_877 >> 1) & 1);\n    if (gl_VertexIndex >= _868)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _916;\n    for (int i = 0; i < _864; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _911 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _916 = _911.xy;\n        }\n        else\n        {\n            _916 = _911.zw;\n        }\n        int param_2 = ((int(_916.x) * _868) + gl_VertexIndex) * _885;\n        int param_3 = _873;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _916.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _952 = int(_369_fa_skin_info.z);\n    int hp = _952;\n    if (_952 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1244 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1244, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1060;\n    if (has_prev)\n    {\n        _1060 = _1056_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1060 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1075 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1372 = _1075.world_pos;\n    float4 _1086 = float4(_1372, 1.0f);\n    fa_world_pos = _1372;\n    fa_world_normal = _1075.world_normal;\n    fa_world_tangent = _1075.world_tangent;\n    fa_vertex_color = _1075.color;\n    float4 _1105 = mul(_1086, _126_fa_view_proj);\n    float4 clip = _1105;\n    float4 param_6 = _1105;\n    float4 _1111 = fa_retro_snap(param_6);\n    clip = _1111;\n    float2 param_7 = _1075.uv;\n    float4 param_8 = _1111;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1086, _126_fa_light_vp).z;\n    fa_pre_r0 = float3(_126_fa_light_vp[0].x, _126_fa_light_vp[1].x, _126_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126_fa_light_vp[0].y, _126_fa_light_vp[1].y, _126_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126_fa_light_vp[0].z, _126_fa_light_vp[1].z, _126_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1060)\n    {\n        float4 _1174 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1086, _1056_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1372 + mul(_1174, fa_prev_model()).xyz) - mul(_1174, model).xyz, 1.0f), _1056_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1326 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1326, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_126",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1056",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _330 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _330;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_313, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _228_fa_camera_pos : packoffset(c0);\n    float4 _228_fa_ambient : packoffset(c1);\n    float4 _228_fa_base_color : packoffset(c2);\n    float4 _228_fa_emissive : packoffset(c3);\n    float4 _228_fa_model_emissive : packoffset(c4);\n    float4 _228_fa_pbr : packoffset(c5);\n    float4 _228_fa_maps : packoffset(c6);\n    float4 _228_fa_fog : packoffset(c7);\n    float4 _228_fa_fog_b : packoffset(c8);\n    float4 _228_fa_fog_c : packoffset(c9);\n    float4 _228_fa_counts : packoffset(c10);\n    float4 _228_fa_env_sky : packoffset(c11);\n    float4 _228_fa_env_horizon : packoffset(c12);\n    float4 _228_fa_time : packoffset(c13);\n    float4 _228_fa_cl_vpx : packoffset(c14);\n    float4 _228_fa_cl_vpy : packoffset(c15);\n    float4 _228_fa_cl_vpw : packoffset(c16);\n    float4 _228_fa_cl_fwd : packoffset(c17);\n    float4 _228_fa_cl_grid : packoffset(c18);\n    float4 _228_fa_cl_info : packoffset(c19);\n    float4 _228_fa_layers_a : packoffset(c20);\n    float4 _228_fa_layers_b : packoffset(c21);\n    float4 _228_fa_layers_c : packoffset(c22);\n    float4 _228_fa_layers_d : packoffset(c23);\n    float4 _228_fa_ct_a : packoffset(c24);\n    float4 _228_fa_ct_b : packoffset(c25);\n    float4 _228_fa_ct_vpx : packoffset(c26);\n    float4 _228_fa_ct_vpy : packoffset(c27);\n    float4 _228_fa_ct_vpw : packoffset(c28);\n    float4 _228_fa_ct_fwd : packoffset(c29);\n    float4 _228_fa_tr_a : packoffset(c30);\n    float4 _228_fa_tr_b : packoffset(c31);\n    float4 _228_fa_probe_sh[9] : packoffset(c32);\n    float4 _228_fa_atlas : packoffset(c41);\n    float4 _228_fa_rpa_tile : packoffset(c42);\n    float4 _228_fa_rpa_pos : packoffset(c43);\n    float4 _228_fa_rpa_bx : packoffset(c44);\n    float4 _228_fa_rpa_by : packoffset(c45);\n    float4 _228_fa_rpa_bz : packoffset(c46);\n    float4 _228_fa_rpb_tile : packoffset(c47);\n    float4 _228_fa_rpb_pos : packoffset(c48);\n    float4 _228_fa_rpb_bx : packoffset(c49);\n    float4 _228_fa_rpb_by : packoffset(c50);\n    float4 _228_fa_rpb_bz : packoffset(c51);\n    float4 _228_fa_gi : packoffset(c52);\n    float4 _228_fa_gi_px : packoffset(c53);\n    float4 _228_fa_retro : packoffset(c54);\n    float4 _228_fa_retro_b : packoffset(c55);\n    float4 _228_fa_layers_e : packoffset(c56);\n    float4 _228_fa_layers_f : packoffset(c57);\n    float4 _228_fa_leaf_a : packoffset(c58);\n    float4 _228_fa_leaf_b : packoffset(c59);\n    float4 _228_fa_weather : packoffset(c60);\n    float4 _228_fa_weather2 : packoffset(c61);\n    float4 _228_fa_weather3 : packoffset(c62);\n    float4 _228_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _616_alphaCutoff : packoffset(c0);\n    float _616_fa_pad0 : packoffset(c0.y);\n    float _616_fa_pad1 : packoffset(c0.z);\n    float _616_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _193 = fa_linear_to_srgb(param);\n        c = _193;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _202 = fa_srgb_to_linear(param_1);\n            c = _202;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _59;\n    if (i.front_facing)\n    {\n        _59 = i.world_normal;\n    }\n    else\n    {\n        _59 = -i.world_normal;\n    }\n    float3 _84 = normalize(i.world_tangent.xyz - (_59 * dot(_59, i.world_tangent.xyz)));\n    float3 _112 = normalize(((_84 * m.x) + ((cross(_59, _84) * i.world_tangent.w) * m.y)) + (_59 * m.z));\n    float3 _115;\n    if (i.front_facing)\n    {\n        _115 = _112;\n    }\n    else\n    {\n        _115 = -_112;\n    }\n    return _115;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param = _228_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _244 = fa_tex_fix(param_2, param_3);\n    float4 _819 = base_t;\n    _819.x = _244.x;\n    _819.y = _244.y;\n    _819.z = _244.z;\n    base_t = _819;\n    float4 _260 = (_819 * _228_fa_base_color) * i.vertex_color;\n    float3 _768 = i.world_normal;\n    float2 _791 = 0.0f.xx;\n    if (_228_fa_maps.z > 0.5f)\n    {\n        float param_4 = _228_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _299 = fa_tex_fix(param_6, param_7);\n        float3 m = (_299 * 2.0f) - 1.0f.xxx;\n        bool _306 = _228_fa_layers_f.w > 0.5f;\n        bool _313;\n        if (_306)\n        {\n            _313 = _228_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _313 = _306;\n        }\n        if (_313)\n        {\n            _791 = m.xy;\n        }\n        else\n        {\n            float3 _322 = m;\n            float2 _324 = _322.xy * _228_fa_maps.x;\n            float3 _827 = _322;\n            _827.x = _324.x;\n            _827.y = _324.y;\n            m = _827;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _827;\n            _768 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param_10 = _228_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _355 = fa_tex_fix(param_12, param_13);\n    float4 _830 = mrt;\n    _830.x = _355.x;\n    _830.y = _355.y;\n    _830.z = _355.z;\n    mrt = _830;\n    float4 _387 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w);\n    float param_14 = _228_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _387.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _399 = fa_tex_fix(param_16, param_17);\n    float param_18 = _228_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _228_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _431 = fa_tex_fix(param_20, param_21);\n    float _773 = _228_fa_layers_a.x;\n    float _774 = _228_fa_layers_a.y;\n    float _777 = _228_fa_layers_a.z;\n    float _776 = _228_fa_layers_b.w;\n    float _779 = _228_fa_layers_c.x;\n    if (_228_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_228_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _773 *= _399.y;\n            _774 *= _399.z;\n            _776 *= _387.w;\n        }\n        if (_228_fa_layers_c.z > 1.5f)\n        {\n            _777 *= mrt.x;\n            _779 *= mrt.w;\n        }\n    }\n    Surface _818 = { _260.xyz, _260.w, _768, clamp(_228_fa_pbr.x * _355.z, 0.0f, 1.0f), clamp(_228_fa_pbr.y * _355.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_228_fa_maps.y * (_399.x - 1.0f)), _228_fa_emissive.xyz + (_228_fa_model_emissive.xyz * _431), _773, _774, _228_fa_layers_b.xyz, _776, _777, _228_fa_layers_a.w, _779, _228_fa_layers_c.y, _228_fa_layers_d.xyz, _228_fa_tr_a.x, _228_fa_tr_a.y, _228_fa_tr_b.xyz, _228_fa_tr_a.z, _228_fa_layers_e.x, _228_fa_layers_e.y, _228_fa_layers_e.z, _228_fa_layers_f.xyz, _228_fa_layers_e.w, _791 };\n    return _818;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _639 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _639 = -_639;\n    }\n    float3 _600 = normalize(_228_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _652 = { fa_world_pos, _639, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing };\n    SurfaceInput param = _652;\n    SurfaceInput _660 = { fa_world_pos, _639, fa_world_tangent, fa_uv, fa_vertex_color, _600, gl_FrontFacing };\n    SurfaceInput param_1 = _660;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _616_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_625, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _172_fa_view_proj : packoffset(c0);\n    row_major float4x4 _172_fa_light_vp : packoffset(c4);\n    float4 _172_fa_uv_scale : packoffset(c8);\n    float4 _172_fa_time : packoffset(c9);\n    float4 _172_fa_lm_so : packoffset(c10);\n    float4 _172_fa_retro : packoffset(c11);\n    float4 _172_fa_weather : packoffset(c12);\n    float4 _172_fa_weather2 : packoffset(c13);\n    float4 _172_fa_wind_a : packoffset(c14);\n    float4 _172_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _231_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_231_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _266 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _271 = abs(weights[i]);\n        int param = _266;\n        r0 += (fa_pal_texel(param) * _271);\n        int param_1 = _266 + 1;\n        r1 += (fa_pal_texel(param_1) * _271);\n        int param_2 = _266 + 2;\n        r2 += (fa_pal_texel(param_2) * _271);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _61 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_61 >> 16) & 255), float((_61 >> 8) & 255), float(_61 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _111 = cross(model[1].xyz, model[2].xyz);\n    float _116 = (dot(model[0].xyz, _111) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _499 = { mul(float4(position, 1.0f), model).xyz, (((_111 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _116, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _116), texcoord0 * _172_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _499;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _414 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_414, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _437 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _482 = _437.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _437.world_normal;\n    fa_world_tangent = _437.world_tangent;\n    fa_uv = _437.uv;\n    fa_vertex_color = _437.color;\n    gl_Position = mul(float4(_482, 1.0f), _172_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _198_fa_view_proj : packoffset(c0);\n    row_major float4x4 _198_fa_light_vp : packoffset(c4);\n    float4 _198_fa_uv_scale : packoffset(c8);\n    float4 _198_fa_time : packoffset(c9);\n    float4 _198_fa_lm_so : packoffset(c10);\n    float4 _198_fa_retro : packoffset(c11);\n    float4 _198_fa_weather : packoffset(c12);\n    float4 _198_fa_weather2 : packoffset(c13);\n    float4 _198_fa_wind_a : packoffset(c14);\n    float4 _198_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_257_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _292 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _297 = abs(weights[i]);\n        int param = _292;\n        r0 += (fa_pal_texel(param) * _297);\n        int param_1 = _292 + 1;\n        r1 += (fa_pal_texel(param_1) * _297);\n        int param_2 = _292 + 2;\n        r2 += (fa_pal_texel(param_2) * _297);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _87 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_87 >> 16) & 255), float((_87 >> 8) & 255), float(_87 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_257_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _473 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _555 = tangent;\n    float3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n    bool _571;\n    if (shading)\n    {\n        _571 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _571 = shading;\n    }\n    if (_571)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _587 = tangent;\n            float4 _589 = tangent;\n            float4 _594 = tangent;\n            float3 _596 = _594.xyz * rsqrt(max(dot(_587.xyz, _589.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _596.x;\n            tangent.y = _596.y;\n            tangent.z = _596.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _137 = cross(model[1].xyz, model[2].xyz);\n    float _142 = (dot(model[0].xyz, _137) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _782 = { mul(float4(position, 1.0f), model).xyz, (((_137 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _142, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _142), texcoord0 * _198_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _782;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _681 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_681, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _720 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _765 = _720.world_pos;\n    fa_world_pos = _765;\n    fa_world_normal = _720.world_normal;\n    fa_world_tangent = _720.world_tangent;\n    fa_uv = _720.uv;\n    fa_vertex_color = _720.color;\n    gl_Position = mul(float4(_765, 1.0f), _198_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_198",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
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
