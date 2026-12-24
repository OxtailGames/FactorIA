{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "c7eb909ca971d30e34123fd377107ddde5a97932432a789e107062b226d76f43",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _57_fa_view_proj : packoffset(c0);\n    row_major float4x4 _57_fa_light_vp : packoffset(c4);\n    float4 _57_fa_uv_scale : packoffset(c8);\n    float4 _57_fa_time : packoffset(c9);\n    float4 _57_fa_lm_so : packoffset(c10);\n    float4 _57_fa_retro : packoffset(c11);\n    float4 _57_fa_weather : packoffset(c12);\n    float4 _57_fa_weather2 : packoffset(c13);\n    float4 _57_fa_wind_a : packoffset(c14);\n    float4 _57_fa_wind_b : packoffset(c15);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _412 = { mul(float4(position, 1.0f), model).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _412;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _66 = _57_fa_retro.x > 0.0f;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0f;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57_fa_retro.x * _57_fa_retro.y, _57_fa_retro.x) * 0.5f;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / _91.xx) * _87) + 0.5f.xx) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _115;\n    if (_57_fa_retro.z > 0.5f)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 _305 = mul(float4(_419, 1.0f), _57_fa_view_proj);\n    float4 clip = _305;\n    float4 param_6 = _305;\n    float4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _487_fa_camera_pos : packoffset(c0);\n    float4 _487_fa_ambient : packoffset(c1);\n    float4 _487_fa_base_color : packoffset(c2);\n    float4 _487_fa_emissive : packoffset(c3);\n    float4 _487_fa_model_emissive : packoffset(c4);\n    float4 _487_fa_pbr : packoffset(c5);\n    float4 _487_fa_maps : packoffset(c6);\n    float4 _487_fa_fog : packoffset(c7);\n    float4 _487_fa_fog_b : packoffset(c8);\n    float4 _487_fa_fog_c : packoffset(c9);\n    float4 _487_fa_counts : packoffset(c10);\n    float4 _487_fa_env_sky : packoffset(c11);\n    float4 _487_fa_env_horizon : packoffset(c12);\n    float4 _487_fa_time : packoffset(c13);\n    float4 _487_fa_cl_vpx : packoffset(c14);\n    float4 _487_fa_cl_vpy : packoffset(c15);\n    float4 _487_fa_cl_vpw : packoffset(c16);\n    float4 _487_fa_cl_fwd : packoffset(c17);\n    float4 _487_fa_cl_grid : packoffset(c18);\n    float4 _487_fa_cl_info : packoffset(c19);\n    float4 _487_fa_layers_a : packoffset(c20);\n    float4 _487_fa_layers_b : packoffset(c21);\n    float4 _487_fa_layers_c : packoffset(c22);\n    float4 _487_fa_layers_d : packoffset(c23);\n    float4 _487_fa_ct_a : packoffset(c24);\n    float4 _487_fa_ct_b : packoffset(c25);\n    float4 _487_fa_ct_vpx : packoffset(c26);\n    float4 _487_fa_ct_vpy : packoffset(c27);\n    float4 _487_fa_ct_vpw : packoffset(c28);\n    float4 _487_fa_ct_fwd : packoffset(c29);\n    float4 _487_fa_tr_a : packoffset(c30);\n    float4 _487_fa_tr_b : packoffset(c31);\n    float4 _487_fa_probe_sh[9] : packoffset(c32);\n    float4 _487_fa_atlas : packoffset(c41);\n    float4 _487_fa_rpa_tile : packoffset(c42);\n    float4 _487_fa_rpa_pos : packoffset(c43);\n    float4 _487_fa_rpa_bx : packoffset(c44);\n    float4 _487_fa_rpa_by : packoffset(c45);\n    float4 _487_fa_rpa_bz : packoffset(c46);\n    float4 _487_fa_rpb_tile : packoffset(c47);\n    float4 _487_fa_rpb_pos : packoffset(c48);\n    float4 _487_fa_rpb_bx : packoffset(c49);\n    float4 _487_fa_rpb_by : packoffset(c50);\n    float4 _487_fa_rpb_bz : packoffset(c51);\n    float4 _487_fa_gi : packoffset(c52);\n    float4 _487_fa_gi_px : packoffset(c53);\n    float4 _487_fa_retro : packoffset(c54);\n    float4 _487_fa_retro_b : packoffset(c55);\n    float4 _487_fa_layers_e : packoffset(c56);\n    float4 _487_fa_layers_f : packoffset(c57);\n    float4 _487_fa_leaf_a : packoffset(c58);\n    float4 _487_fa_leaf_b : packoffset(c59);\n    float4 _487_fa_weather : packoffset(c60);\n    float4 _487_fa_weather2 : packoffset(c61);\n    float4 _487_fa_weather3 : packoffset(c62);\n    float4 _487_fa_weather4 : packoffset(c63);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2139_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2139_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2139_fa_shadow_info[4] : packoffset(c20);\n    float4 _2139_fa_shadow_split : packoffset(c24);\n    float4 _2139_fa_shadow_cfg : packoffset(c25);\n    float4 _2139_fa_shadow_bias : packoffset(c26);\n    float4 _2139_fa_shadow_eye : packoffset(c27);\n    float4 _2139_fa_shadow_fwd : packoffset(c28);\n    float4 _2139_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4631;\n    if (_487_fa_retro_b.z > 0.5f)\n    {\n        _4631 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4631 = uv;\n    }\n    return _4631;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1415 = _487_fa_cl_info.x < 0.0f;\n    bool _1422;\n    if (!_1415)\n    {\n        _1422 = _487_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1422 = _1415;\n    }\n    bool _1430;\n    if (!_1422)\n    {\n        _1430 = _487_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1430 = _1422;\n    }\n    bool _1437;\n    if (!_1430)\n    {\n        _1437 = _487_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1437 = _1430;\n    }\n    bool _1444;\n    if (!_1437)\n    {\n        _1444 = _487_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1444 = _1437;\n    }\n    if (_1444)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1454 = float4(world_pos, 1.0f);\n    float _1460 = dot(_487_fa_cl_vpw, _1454);\n    if (!(_1460 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1482 = float2(dot(_487_fa_cl_vpx, _1454), dot(_487_fa_cl_vpy, _1454)) / _1460.xx;\n    int _1486 = int(_487_fa_cl_grid.x);\n    int _1490 = int(_487_fa_cl_grid.y);\n    int param = (int(_487_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_487_fa_cl_fwd.xyz, world_pos) + _487_fa_cl_fwd.w, _487_fa_cl_grid.w) / _487_fa_cl_grid.w) * _487_fa_cl_grid.z)), 0, int(_487_fa_cl_info.y) - 1) * _1490) + clamp(int(floor(((_1482.y * 0.5f) + 0.5f) * _487_fa_cl_grid.y)), 0, _1490 - 1)) * _1486)) + clamp(int(floor(((_1482.x * 0.5f) + 0.5f) * _487_fa_cl_grid.x)), 0, _1486 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1566 = fa_cluster_texel(param);\n    return int2(int(_1566.x), int(_1566.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4376 = dot(_487_fa_ct_fwd.xyz, world_pos) + _487_fa_ct_fwd.w;\n    float _4379 = fwidth(_4376);\n    bool _4382 = _487_fa_ct_b.y > 0.5f;\n    bool _4389;\n    if (!_4382)\n    {\n        _4389 = _487_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4389 = _4382;\n    }\n    if (_4389)\n    {\n        fa_rt_slope = min(1.5f * _4379, 0.100000001490116119384765625f * _4376);\n    }\n    fa_cl_ndir = int(_487_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4405 = fa_cluster_lookup(param);\n    fa_cl_slot = _4405.x;\n    fa_cl_local = _4405.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4615 = fa_linear_to_srgb(param);\n        c = _4615;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4623 = fa_srgb_to_linear(param_1);\n            c = _4623;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _370;\n    if (i.front_facing)\n    {\n        _370 = i.world_normal;\n    }\n    else\n    {\n        _370 = -i.world_normal;\n    }\n    float3 _394 = normalize(i.world_tangent.xyz - (_370 * dot(_370, i.world_tangent.xyz)));\n    float3 _421 = normalize(((_394 * m.x) + ((cross(_370, _394) * i.world_tangent.w) * m.y)) + (_370 * m.z));\n    float3 _424;\n    if (i.front_facing)\n    {\n        _424 = _421;\n    }\n    else\n    {\n        _424 = -_421;\n    }\n    return _424;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _487_fa_env_horizon.w);\n    float param = _487_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4763 = fa_tex_fix(param_2, param_3);\n    float4 _7540 = base_t;\n    _7540.x = _4763.x;\n    _7540.y = _4763.y;\n    _7540.z = _4763.z;\n    base_t = _7540;\n    float4 _4777 = (_7540 * _487_fa_base_color) * i.vertex_color;\n    float3 _7336 = i.world_normal;\n    float2 _7359 = 0.0f.xx;\n    if (_487_fa_maps.z > 0.5f)\n    {\n        float param_4 = _487_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _487_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _4813 = fa_tex_fix(param_6, param_7);\n        float3 m = (_4813 * 2.0f) - 1.0f.xxx;\n        bool _4820 = _487_fa_layers_f.w > 0.5f;\n        bool _4827;\n        if (_4820)\n        {\n            _4827 = _487_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _4827 = _4820;\n        }\n        if (_4827)\n        {\n            _7359 = m.xy;\n        }\n        else\n        {\n            float3 _4836 = m;\n            float2 _4838 = _4836.xy * _487_fa_maps.x;\n            float3 _7548 = _4836;\n            _7548.x = _4838.x;\n            _7548.y = _4838.y;\n            m = _7548;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7548;\n            _7336 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _487_fa_env_horizon.w);\n    float param_10 = _487_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _4868 = fa_tex_fix(param_12, param_13);\n    float4 _7551 = mrt;\n    _7551.x = _4868.x;\n    _7551.y = _4868.y;\n    _7551.z = _4868.z;\n    mrt = _7551;\n    float4 _4898 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _487_fa_env_horizon.w);\n    float param_14 = _487_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _4898.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _4909 = fa_tex_fix(param_16, param_17);\n    float param_18 = _487_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _487_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _4941 = fa_tex_fix(param_20, param_21);\n    float _7341 = _487_fa_layers_a.x;\n    float _7342 = _487_fa_layers_a.y;\n    float _7345 = _487_fa_layers_a.z;\n    float _7344 = _487_fa_layers_b.w;\n    float _7347 = _487_fa_layers_c.x;\n    if (_487_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_487_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _7341 *= _4909.y;\n            _7342 *= _4909.z;\n            _7344 *= _4898.w;\n        }\n        if (_487_fa_layers_c.z > 1.5f)\n        {\n            _7345 *= mrt.x;\n            _7347 *= mrt.w;\n        }\n    }\n    Surface _7386 = { _4777.xyz, _4777.w, _7336, clamp(_487_fa_pbr.x * _4868.z, 0.0f, 1.0f), clamp(_487_fa_pbr.y * _4868.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_487_fa_maps.y * (_4909.x - 1.0f)), _487_fa_emissive.xyz + (_487_fa_model_emissive.xyz * _4941), _7341, _7342, _487_fa_layers_b.xyz, _7344, _7345, _487_fa_layers_a.w, _7347, _487_fa_layers_c.y, _487_fa_layers_d.xyz, _487_fa_tr_a.x, _487_fa_tr_a.y, _487_fa_tr_b.xyz, _487_fa_tr_a.z, _487_fa_layers_e.x, _487_fa_layers_e.y, _487_fa_layers_e.z, _487_fa_layers_f.xyz, _487_fa_layers_e.w, _7359 };\n    return _7386;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1646 = rect.zw - rect.xy;\n    float2 _1650 = _1646 * atlas;\n    float2 _1654 = ddx * _1650;\n    float2 _1658 = ddy * _1650;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1646), clamp(0.5f * log2(max(max(dot(_1654, _1654), dot(_1658, _1658)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1691 = _487_fa_counts.y < 0.5f;\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _487_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    if (_1698)\n    {\n        return;\n    }\n    float3 _1704 = ddx(world_pos);\n    float3 _1707 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1711 = fa_cluster_texel(param);\n    int _1715 = int(_1711.w);\n    if (_1715 < 1)\n    {\n        return;\n    }\n    int _1725 = int(_487_fa_counts.y + 0.5f);\n    int param_1 = _1725;\n    float4 _1729 = fa_light_texel(param_1);\n    float2 _1732 = _1729.yz;\n    int _1736 = int(_1729.w);\n    int param_2 = _1725 + 1;\n    float4 _1741 = fa_light_texel(param_2);\n    float _1742 = _1741.x;\n    int _1748 = int(_487_fa_counts.w + 0.5f) - 1;\n    int _1752 = int(_1711.z);\n    float3 _2017;\n    for (int k = 0; k < _1715; k++)\n    {\n        int _1765 = _1752 + k;\n        int param_3 = _1736 + (_1765 >> 2);\n        int _1782 = (_1725 + 2) + (int(fa_light_texel(param_3)[_1765 & 3]) * 7);\n        int param_4 = _1782 + 6;\n        float4 _1787 = fa_light_texel(param_4);\n        if (((int(_1787.w + 0.5f) >> _1748) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1782;\n        float4 _1802 = fa_light_texel(param_5);\n        int param_6 = _1782 + 1;\n        float4 _1807 = fa_light_texel(param_6);\n        int param_7 = _1782 + 2;\n        float4 _1812 = fa_light_texel(param_7);\n        float3 _1815 = _1802.xyz;\n        float _1820 = dot(_1815, world_pos) + _1802.w;\n        float3 _1822 = _1807.xyz;\n        float _1827 = dot(_1822, world_pos) + _1807.w;\n        float3 _1829 = _1812.xyz;\n        float _1834 = dot(_1829, world_pos) + _1812.w;\n        bool _1839 = abs(_1820) > 0.5f;\n        bool _1847;\n        if (!_1839)\n        {\n            _1847 = abs(_1827) > 0.5f;\n        }\n        else\n        {\n            _1847 = _1839;\n        }\n        bool _1855;\n        if (!_1847)\n        {\n            _1855 = abs(_1834) > 0.5f;\n        }\n        else\n        {\n            _1855 = _1847;\n        }\n        if (_1855)\n        {\n            continue;\n        }\n        float _1870 = clamp(dot(geo_normal, normalize(_1829)) * _1787.z, 0.0f, 1.0f);\n        if (_1870 <= 0.0f)\n        {\n            continue;\n        }\n        float _1890 = (clamp((0.5f - abs(_1834)) * 10.0f, 0.0f, 1.0f) * _1870) * _1787.x;\n        float2 _1898 = float2(_1820 + 0.5f, 0.5f - _1827);\n        float2 _1908 = float2(dot(_1815, _1704), dot(_1822, _1704));\n        float2 _1918 = float2(dot(_1815, _1707), dot(_1822, _1707));\n        int param_8 = _1782 + 5;\n        float4 _1923 = fa_light_texel(param_8);\n        int param_9 = _1782 + 3;\n        float4 _1928 = fa_light_texel(param_9);\n        int param_10 = _1782 + 4;\n        float4 _1933 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1923.xyz;\n        bool _1943 = _1928.z > _1928.x;\n        if (_1943)\n        {\n            float4 param_11 = _1928;\n            float2 param_12 = _1898;\n            float2 param_13 = _1732;\n            float2 param_14 = _1908;\n            float2 param_15 = _1918;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1742 > 0.5f) && (_1742 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1969 = fa_dc_to_linear(param_16);\n                float4 _7436 = tx;\n                _7436.x = _1969.x;\n                _7436.y = _1969.y;\n                _7436.z = _1969.z;\n                tx = _7436;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1890 * tex_a) * _1923.w, 0.0f, 1.0f).xxx);\n        if (_1933.z > _1933.x)\n        {\n            float4 param_17 = _1933;\n            float2 param_18 = _1898;\n            float2 param_19 = _1732;\n            float2 param_20 = _1908;\n            float2 param_21 = _1918;\n            float4 _2013 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1742 > 1.5f)\n            {\n                float3 param_22 = _2013.xyz;\n                float3 _2023 = fa_dc_to_srgb(param_22);\n                _2017 = _2023;\n            }\n            else\n            {\n                _2017 = _2013.xyz;\n            }\n            float3 _2032 = (_2017 * 2.0f) - 1.0f.xxx;\n            float2 _2037 = _2032.xy * _1787.y;\n            float3 _2059 = (normalize(_1815) * _2037.x) + (normalize(_1822) * _2037.y);\n            float3 _2062 = normalize(normal);\n            normal = normalize(lerp(_2062, normalize((_2062 * max(_2032.z, 0.0500000007450580596923828125f)) + (_2059 - (_2062 * dot(_2062, _2059)))), clamp(_1890 * (_1943 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _5278 = ix < org.x;\n    bool _5287;\n    if (!_5278)\n    {\n        _5287 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _5287 = _5278;\n    }\n    bool _5295;\n    if (!_5287)\n    {\n        _5295 = iz < org.y;\n    }\n    else\n    {\n        _5295 = _5287;\n    }\n    bool _5304;\n    if (!_5295)\n    {\n        _5304 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _5304 = _5295;\n    }\n    if (_5304)\n    {\n        return 0.0f;\n    }\n    int _5314 = ((ix & 31) * 32) + (iz & 31);\n    int _5319 = base + (_5314 >> 2);\n    float4 _5330 = fa_light_tex.Load(int3(int2(_5319 & 1023, _5319 >> 10), 0));\n    int _5333 = _5314 & 3;\n    float _5337;\n    if (_5333 == 0)\n    {\n        _5337 = _5330.x;\n    }\n    else\n    {\n        float _5345;\n        if (_5333 == 1)\n        {\n            _5345 = _5330.y;\n        }\n        else\n        {\n            float _5353;\n            if (_5333 == 2)\n            {\n                _5353 = _5330.z;\n            }\n            else\n            {\n                _5353 = _5330.w;\n            }\n            _5345 = _5353;\n        }\n        _5337 = _5345;\n    }\n    return float(y < (_5337 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_487_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _5383 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _5388 = _5383.xz - 0.5f.xx;\n    float2 _5391 = floor(_5388);\n    float2 _5395 = _5388 - _5391;\n    int _5399 = int(_5391.x);\n    int _5403 = int(_5391.y);\n    int _5407 = int(_487_fa_weather3.x);\n    int2 _5415 = int2(int(_487_fa_weather3.y), int(_487_fa_weather3.z));\n    int param = _5399;\n    int param_1 = _5403;\n    float _5423 = _5383.y;\n    float param_2 = _5423;\n    int param_3 = _5407;\n    int2 param_4 = _5415;\n    int _5431 = _5399 + 1;\n    int param_5 = _5431;\n    int param_6 = _5403;\n    float param_7 = _5423;\n    int param_8 = _5407;\n    int2 param_9 = _5415;\n    int _5445 = _5403 + 1;\n    int param_10 = _5399;\n    int param_11 = _5445;\n    float param_12 = _5423;\n    int param_13 = _5407;\n    int2 param_14 = _5415;\n    int param_15 = _5431;\n    int param_16 = _5445;\n    float param_17 = _5423;\n    int param_18 = _5407;\n    int2 param_19 = _5415;\n    float _5475 = _5395.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _5475), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _5475), _5395.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _487_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _5064 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _5074 = _5064 + dot(_5064, _5064.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_5074.x + _5074.y) * _5074.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _5088 = floor(p);\n    float2 _5091 = frac(p);\n    float2 _5099 = (_5091 * _5091) * (3.0f.xx - (_5091 * 2.0f));\n    float2 _5104 = mod(_5088, period.xx);\n    float2 _5111 = mod(_5088 + 1.0f.xx, period.xx);\n    float2 param = _5104;\n    float2 param_1 = float2(_5111.x, _5104.y);\n    float _5123 = _5099.x;\n    float2 param_2 = float2(_5104.x, _5111.y);\n    float2 param_3 = _5111;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _5123), lerp(fa_hash21(param_2), fa_hash21(param_3), _5123), _5099.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _5166 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_5166 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _5174 = xz * 3.0f;\n    float2 _5180 = mod(floor(_5174), 3840.0f.xx);\n    float2 param = _5180 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _5199 = frac(_5174) - 0.5f.xx;\n    float2 param_1 = _5180 + 3.0f.xx;\n    float2 param_2 = _5180 + 29.0f.xx;\n    float2 _5217 = _5199 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _5180 + 17.0f.xx;\n    float _5229 = frac((_487_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _5232 = length(_5217);\n    float _5237 = _5232 - (_5229 * 0.3499999940395355224609375f);\n    return (_5217 / max(_5232, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_5237 * 70.0f) * (((1.0f - _5229) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_5237)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_5199.x), abs(_5199.y))))) * _5166);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _5491 = clamp(_487_fa_weather.x, 0.0f, 1.0f);\n    float wet = _5491;\n    float _5495 = clamp(_487_fa_weather.y, 0.0f, 1.0f);\n    float snow = _5495;\n    float _5499 = clamp(_487_fa_weather.w, 0.0f, 1.0f);\n    float pud = _5499;\n    if (((_5491 <= 0.0f) && (_5495 <= 0.0f)) && (_5499 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _5517 = 1.0f - fa_shelter(param);\n    float _5519 = wet;\n    float _5520 = _5519 * _5517;\n    wet = _5520;\n    float _5522 = snow;\n    float _5523 = _5522 * _5517;\n    snow = _5523;\n    float _5525 = pud;\n    float _5526 = _5525 * _5517;\n    pud = _5526;\n    if (((_5520 <= 0.0f) && (_5523 <= 0.0f)) && (_5526 <= 0.0f))\n    {\n        return;\n    }\n    float3 _5541 = s.normal;\n    float _5545 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_5541).y);\n    float _5548 = s.metallic;\n    float _5550 = 1.0f - clamp(_5548, 0.0f, 1.0f);\n    float _5554 = 1.0f - _5545;\n    float _5555 = wet * _5554;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _5555) * _5550));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _5555);\n    float _5578 = (0.300000011920928955078125f * _5555) * _5550;\n    if (_5578 > s.clearcoat)\n    {\n        s.clearcoat = _5578;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _5591;\n    if (pud > 0.0f)\n    {\n        _5591 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _5591 = 0.0f;\n    }\n    if (_5591 > 0.0f)\n    {\n        float2 _5609 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _5609 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_5609 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _5643 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _5591) * _5554;\n        if (_5643 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _5643.xxx);\n            float _5658 = clamp(_487_fa_weather2.x, 0.0f, 1.0f);\n            if (_5658 > 0.0f)\n            {\n                float2 param_5 = _5609;\n                float param_6 = _5658;\n                float param_7 = fa_footprint;\n                float2 _5670 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_5670.x, 0.0f, _5670.y) * _5643);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _5643));\n            s.metallic *= (1.0f - _5643);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _5643);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _5643);\n            s.clearcoat = max(s.clearcoat, _5643);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_487_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_5545 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _5554;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _5545);\n    s.clearcoat *= _5554;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3888_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3888_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_487_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3829 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3829;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_487_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3946 = (1.0f - _487_fa_rpa_tile.w) - _487_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3952 = _487_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3946 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3952)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _487_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3946;\n            }\n        }\n        else\n        {\n            amb = _487_fa_ambient.xyz * _3946;\n        }\n    }\n    bool _4004 = _487_fa_rpa_tile.w > 0.0f;\n    if (_4004)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _487_fa_rpa_tile.xy;\n            float param_4 = _487_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _487_fa_rpa_tile.w);\n        }\n    }\n    bool _4035 = _487_fa_rpb_tile.w > 0.0f;\n    if (_4035)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _487_fa_rpb_tile.xy;\n            float param_7 = _487_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _487_fa_rpb_tile.w);\n        }\n    }\n    if ((_3952 || _4004) || _4035)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3849 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3852 = _3849.x;\n    float _3854 = _3849.z;\n    float2 e = float2(_3852, _3854);\n    if (_3849.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3854)) * ((_3852 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3852)) * ((_3854 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _5760 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _5765 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _5770 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _5775 = fa_light_texel(param_3);\n    bool _5778 = _5775.z < 0.5f;\n    bool _5786;\n    if (!_5778)\n    {\n        _5786 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _5786 = _5778;\n    }\n    if (_5786)\n    {\n        return 0.0f.xxx;\n    }\n    float _5793 = max(_5760.w, 9.9999997473787516355514526367188e-05f);\n    float3 _5796 = _5765.xyz;\n    float3 _5800 = _5760.xyz;\n    float3 _5804 = (fa_world_pos - _5800) / _5793.xxx;\n    float3 _5813 = min(_5804 + 0.5f.xxx, (_5796 - 0.5f.xxx) - _5804);\n    float _5822 = min(_5813.x, min(_5813.y, _5813.z));\n    if (!(_5822 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _5837 = _5796 - 1.0f.xxx;\n    float3 _5838 = clamp(_5804, 0.0f.xxx, _5837);\n    float3 _5846 = min(floor(_5838), max(_5796 - 2.0f.xxx, 0.0f.xxx));\n    float3 _5850 = _5838 - _5846;\n    float3 _5862 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _5793));\n    int _5867 = int(_5770.y + 0.5f);\n    float _5872 = 0.3257350027561187744140625f * n.y;\n    float _5876 = 0.3257350027561187744140625f * n.z;\n    float _5880 = 0.3257350027561187744140625f * n.x;\n    float _5887 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _5894 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _5903 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _5910 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _5923 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _5930 = 8 + int(_5775.w);\n    float _5957;\n    float _5970;\n    float _5984;\n    for (int k = 0; k < _5930; k++)\n    {\n        float _5943 = float(k & 1);\n        float _5947 = float((k >> 1) & 1);\n        float _5951 = float((k >> 2) & 1);\n        if (_5943 > 0.5f)\n        {\n            _5957 = _5850.x;\n        }\n        else\n        {\n            _5957 = 1.0f - _5850.x;\n        }\n        if (_5947 > 0.5f)\n        {\n            _5970 = _5850.y;\n        }\n        else\n        {\n            _5970 = 1.0f - _5850.y;\n        }\n        if (_5951 > 0.5f)\n        {\n            _5984 = _5850.z;\n        }\n        else\n        {\n            _5984 = 1.0f - _5850.z;\n        }\n        float _5994 = (_5957 * _5970) * _5984;\n        if (!(_5994 > 0.0f))\n        {\n            continue;\n        }\n        float3 _6007 = min(_5846 + float3(_5943, _5947, _5951), _5837);\n        int _6027 = int(((_5770.x + _6007.x) + (_5765.x * (_6007.y + (_5765.y * _6007.z)))) + 0.5f);\n        float2 _6042 = float2(float(_6027 % _5867) * 10.0f, 1024.0f + (float(_6027 / _5867) * 11.0f));\n        float2 param_4 = _6042 + float2(9.5f, 10.5f);\n        float4 _6050 = fa_gi_fetch(param_4);\n        bool _6053 = _6050.y < 0.5f;\n        bool _6062;\n        if (!_6053)\n        {\n            _6062 = _6050.x > _5775.y;\n        }\n        else\n        {\n            _6062 = _6053;\n        }\n        if (_6062)\n        {\n            continue;\n        }\n        float3 _6074 = _5862 - (_5800 + (_6007 * _5793));\n        float _6077 = length(_6074);\n        float3 _6083 = _6074 / max(_6077, 9.9999997473787516355514526367188e-05f).xxx;\n        float _6093 = max(9.9999997473787516355514526367188e-05f, (dot(-_6083, n) + 1.0f) * 0.5f);\n        float w = _5994 * (_6093 * _6093);\n        float3 param_5 = _6083;\n        float2 param_6 = (_6042 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _6113 = fa_gi_fetch(param_6);\n        float _6120 = _6077 / max(_5770.z, 9.9999997473787516355514526367188e-05f);\n        float _6123 = _6113.x;\n        if (_6120 > _6123)\n        {\n            float _6136 = max(_6113.y - (_6123 * _6123), 0.0f);\n            float _6141 = _6120 - _6123;\n            float _6150 = _6136 / max(_6136 + (_6141 * _6141), 9.9999999600419720025001879548654e-13f);\n            w *= ((_6150 * _6150) * _6150);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _6042 + float2(0.5f, 10.5f);\n        float2 param_8 = _6042 + float2(1.5f, 10.5f);\n        float2 param_9 = _6042 + float2(2.5f, 10.5f);\n        float2 param_10 = _6042 + float2(3.5f, 10.5f);\n        float2 param_11 = _6042 + float2(4.5f, 10.5f);\n        float2 param_12 = _6042 + float2(5.5f, 10.5f);\n        float2 param_13 = _6042 + float2(6.5f, 10.5f);\n        float2 param_14 = _6042 + float2(7.5f, 10.5f);\n        float2 param_15 = _6042 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _5872)) + (fa_gi_fetch(param_9).xyz * _5876)) + (fa_gi_fetch(param_10).xyz * _5880)) + (fa_gi_fetch(param_11).xyz * _5887)) + (fa_gi_fetch(param_12).xyz * _5894)) + (fa_gi_fetch(param_13).xyz * _5903)) + (fa_gi_fetch(param_14).xyz * _5910)) + (fa_gi_fetch(param_15).xyz * _5923)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_5822 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _6277;\n    if (_487_fa_gi.z > 0.5f)\n    {\n        _6277 = _5775.x;\n    }\n    else\n    {\n        _6277 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_5770.w * _6277);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _6301 = normalize(_487_fa_camera_pos.xyz - fa_world_pos);\n    int _6306 = int(_487_fa_gi.x + 0.5f);\n    int _6311 = int(_487_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _6311) && (k < 8); k++)\n    {\n        int param = _6306 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _6301;\n        float3 _6336 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _6341 = param_3 * left;\n        acc += (_6336 * _6341);\n        left -= _6341;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_487_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _6370 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _6370;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_487_fa_gi_px.x > 0.5f)\n    {\n        float4 _6412 = float4(fa_world_pos, 1.0f);\n        float2 _6431 = float2(dot(_487_fa_ct_vpx, _6412), dot(_487_fa_ct_vpy, _6412)) / max(dot(_487_fa_ct_vpw, _6412), 9.9999997473787516355514526367188e-05f).xx;\n        float _6440;\n        if (_487_fa_ct_a.y > 0.5f)\n        {\n            _6440 = (_6431.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6440 = 0.5f - (_6431.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_6431.x * 0.5f) + 0.5f, _6440) * _487_fa_ct_a.zw), int2(0, 0), int2(_487_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_487_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _487_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_487_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return float3(0.0f, ambientColor.y, 0.0f);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_487_fa_cl_info.x) + int(_487_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_487_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4346;\n    if (fa_lm.z > 0.5f)\n    {\n        _4346 = 0.0f;\n    }\n    else\n    {\n        _4346 = 1.0f - clamp(_487_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4357 = _4346 < 1.0f;\n    bool _4363;\n    if (_4357)\n    {\n        int param = li;\n        _4363 = fa_light_baked(param);\n    }\n    else\n    {\n        _4363 = _4357;\n    }\n    return _4363 ? _4346 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _665 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _678 = (c - (ru * hx)) - p;\n        float3 _684 = ru * (2.0f * hx);\n        float _690 = max(dot(_684, _684), 9.9999999392252902907785028219223e-09f);\n        float _694 = dot(_678, _684);\n        float t = clamp((-_694) / _690, 0.0f, 1.0f);\n        if (_665)\n        {\n            float _709 = dot(r, _684);\n            float _715 = _690 - (_709 * _709);\n            if (abs(_715) > (9.9999997473787516355514526367188e-06f * _690))\n            {\n                t = clamp(((dot(r, _678) * _709) - _694) / _715, 0.0f, 1.0f);\n            }\n        }\n        return (p + _678) + (_684 * t);\n    }\n    float3 q = p;\n    float _747 = dot(r, axis);\n    bool _755;\n    if (_665)\n    {\n        _755 = abs(_747) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _755 = _665;\n    }\n    if (_755)\n    {\n        float _765 = dot(c - p, axis) / _747;\n        if (_765 > 0.0f)\n        {\n            q = p + (r * _765);\n        }\n    }\n    float3 _778 = q - c;\n    float2 xy = float2(dot(_778, ru), dot(_778, uu));\n    if (shape > 0.5f)\n    {\n        float _793 = length(xy);\n        if (_793 > hx)\n        {\n            xy *= (hx / _793);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _546_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _546_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _585 = dot(d, right);\n    float _589 = dot(d, up);\n    float _600;\n    if (((_585 * _585) + (_589 * _589)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _600 = atan2(_589, _585) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _600 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_600 - floor(_600)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _436 = abs(d);\n    float _438 = _436.x;\n    float _440 = _436.y;\n    bool _441 = _438 >= _440;\n    bool _449;\n    if (_441)\n    {\n        _449 = _438 >= _436.z;\n    }\n    else\n    {\n        _449 = _441;\n    }\n    int _450;\n    if (_449)\n    {\n        _450 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _464;\n        if (_440 >= _436.z)\n        {\n            _464 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _464 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _450 = _464;\n    }\n    return _450;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _831 = fa_light_base(param);\n    bool _835 = _487_fa_ambient.w > 4.5f;\n    int param_1 = _831;\n    float4 _839 = fa_light_texel(param_1);\n    int param_2 = _831 + 1;\n    float4 _844 = fa_light_texel(param_2);\n    float _847 = _844.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _859 = _835 && (_847 > 2.5f);\n    fa_light_is_area = _859;\n    bool _861 = _847 < 0.5f;\n    float3 l;\n    if (_861)\n    {\n        l = normalize(_839.xyz);\n        if (_835)\n        {\n            int param_3 = _831 + 6;\n            float4 _875 = fa_light_texel(param_3);\n            if (_875.z > 0.5f)\n            {\n                int param_4 = _831 + 4;\n                float4 _885 = fa_light_texel(param_4);\n                int param_5 = _831 + 5;\n                float4 _890 = fa_light_texel(param_5);\n                float2 param_6 = _875.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _885.xyz) * _885.w, (-dot(world_pos, _890.xyz)) * _890.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _920 = _839.xyz;\n        float3 _922 = _920 - world_pos;\n        float3 to_light = _922;\n        float _925 = length(_922);\n        float reach = _925;\n        bool front = true;\n        if (_859)\n        {\n            int param_8 = _831 + 7;\n            reach = max(_925 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _831 + 4;\n            float4 _949 = fa_light_texel(param_9);\n            int param_10 = _831 + 5;\n            float4 _954 = fa_light_texel(param_10);\n            int param_11 = _831 + 6;\n            float4 _959 = fa_light_texel(param_11);\n            float _960 = _959.w;\n            int param_12 = _831 + 2;\n            float3 _967 = normalize(fa_light_texel(param_12).xyz);\n            bool _969 = _960 > 1.5f;\n            bool _977;\n            if (!_969)\n            {\n                _977 = dot(_967, to_light) < 0.0f;\n            }\n            else\n            {\n                _977 = _969;\n            }\n            front = _977;\n            float3 r = 0.0f.xxx;\n            float3 _986 = _487_fa_camera_pos.xyz - world_pos;\n            bool _990 = dot(n, n) > 0.5f;\n            bool _998;\n            if (_990)\n            {\n                _998 = dot(_986, _986) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _998 = _990;\n            }\n            if (_998)\n            {\n                r = reflect(-normalize(_986), normalize(n));\n            }\n            float3 param_13 = _920;\n            float3 param_14 = _967;\n            float3 param_15 = _949.xyz;\n            float3 param_16 = _954.xyz;\n            float param_17 = _949.w;\n            float param_18 = _954.w;\n            float param_19 = _960;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1034 = length(to_light);\n        dist = _1034;\n        l = to_light / max(_1034, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1048 = reach / max(_839.w, 0.001000000047497451305389404296875f);\n        float _1054 = clamp(1.0f - (_1048 * _1048), 0.0f, 1.0f);\n        float _1056;\n        if (front)\n        {\n            _1056 = _1054 * _1054;\n        }\n        else\n        {\n            _1056 = 0.0f;\n        }\n        atten = _1056;\n        bool _1067 = _847 < 2.5f;\n        if ((_847 > 1.5f) && _1067)\n        {\n            int param_22 = _831 + 2;\n            float4 _1075 = fa_light_texel(param_22);\n            float _1085 = _1075.w;\n            int param_23 = _831 + 3;\n            float4 _1090 = fa_light_texel(param_23);\n            float _1091 = _1090.x;\n            float cos_inner = _1091;\n            if (_1091 > 1.5f)\n            {\n                cos_inner = lerp(_1085, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1085, cos_inner, dot(-l, normalize(_1075.xyz)));\n        }\n        if (_835 && (_847 < 1.5f))\n        {\n            int param_24 = _831 + 6;\n            float4 _1115 = fa_light_texel(param_24);\n            if (_1115.z > 0.5f)\n            {\n                float3 _1123 = -to_light;\n                int param_25 = _831 + 4;\n                int param_26 = _831 + 5;\n                float3 _1137 = fa_light_texel(param_25).xyz;\n                float3 _1141 = fa_light_texel(param_26).xyz;\n                float3 _1150 = float3(dot(_1123, _1137), dot(_1123, _1141), dot(_1123, cross(_1137, _1141)));\n                float3 param_27 = _1150;\n                int _1154 = fa_cube_face(param_27);\n                int param_28 = _1154;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1181 = float2(dot(_1150, cross(param_29, param_30)), dot(_1150, param_30)) / max(dot(_1150, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1185 = _1154 / 3;\n                float2 param_31 = _1115.xy + (float2(float(_1154 - (_1185 * 3)), float(_1185)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1181.x), 0.5f - (0.5f * _1181.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _831 + 7;\n            float4 _1215 = fa_light_texel(param_33);\n            if (_1215.z > 0.5f)\n            {\n                int param_34 = _831 + 2;\n                int param_35 = _831 + 4;\n                int param_36 = _831 + 5;\n                float2 param_37 = _1215.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_835 && _1067)\n            {\n                int param_42 = _831 + 6;\n                float4 _1262 = fa_light_texel(param_42);\n                int param_43 = _831 + 7;\n                float4 _1267 = fa_light_texel(param_43);\n                bool _1270 = _1262.z > 0.5f;\n                bool _1277;\n                if (!_1270)\n                {\n                    _1277 = _1267.z > 0.5f;\n                }\n                else\n                {\n                    _1277 = _1270;\n                }\n                if (_1277)\n                {\n                    int param_44 = _831 + 2;\n                    float4 _1284 = fa_light_texel(param_44);\n                    float3 _1288 = normalize(_1284.xyz);\n                    int param_45 = _831 + 4;\n                    float4 _1293 = fa_light_texel(param_45);\n                    int param_46 = _831 + 5;\n                    float4 _1298 = fa_light_texel(param_46);\n                    if (_1270)\n                    {\n                        float3 _1306 = -to_light;\n                        float _1313 = _1284.w;\n                        float _1329 = 0.5f / max(dot(_1306, _1288) * (sqrt(max(1.0f - (_1313 * _1313), 0.0f)) / max(_1313, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1262.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1306, _1293.xyz) * _1329), 0.5f - (dot(_1306, _1298.xyz) * _1329));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1267.z > 0.5f)\n                    {\n                        float2 param_49 = _1267.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1288;\n                        float3 param_52 = _1293.xyz;\n                        float3 param_53 = _1298.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7290 = _844.xyz * atten;\n    if (_835)\n    {\n        _7290 *= fa_light_tint;\n    }\n    int _1397;\n    if (_861)\n    {\n        _1397 = 0;\n    }\n    else\n    {\n        _1397 = ((_847 > 1.5f) && (_847 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _7301 = { l, _7290, atten, 1.0f, dist, _1397 };\n    return _7301;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3371 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3374 = _3371.w > 0.5f;\n    bool _3384;\n    if (_3374)\n    {\n        _3384 = abs(d - _3371.x) <= tol;\n    }\n    else\n    {\n        _3384 = _3374;\n    }\n    if (_3384)\n    {\n        best = min(best, mod(floor(_3371.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2186 = fa_shadow_depth(param, param_1);\n    float _2190;\n    if (conv.x < 0.5f)\n    {\n        _2190 = _2186;\n    }\n    else\n    {\n        _2190 = (conv.y * conv.z) / (conv.z - (_2186 * (conv.z - conv.y)));\n    }\n    return _2190;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2236 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2242 = float2(cos(_2236), sin(_2236));\n    float2 dir = _2242;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2251;\n        if (k < 0.0f)\n        {\n            _2251 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2251 = k;\n        }\n        float _2270 = clamp((_2251 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2289 = sqrt((float(i) + 0.5f) * 0.0625f) * _2270;\n            float2 param_3 = uv + (dir * (_2139_fa_shadow_bias.zw * _2289));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2303 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2303 < (zr - (_2289 * plane)))\n            {\n                sum += _2303;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2331 = sum / cnt;\n        float _2341;\n        if (k < 0.0f)\n        {\n            _2341 = (-k) / max(_2331, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2341 = k;\n        }\n        radius = clamp(((max(zr - _2331, 0.0f) * unit) * _2341) / texel_m, 1.5f, 16.0f);\n        dir = _2242;\n    }\n    float lit = 0.0f;\n    int _2367 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2367; i_1++)\n    {\n        float _2386 = sqrt((float(i_1) + 0.5f) / float(_2367)) * radius;\n        float2 param_7 = uv + (dir * (_2139_fa_shadow_bias.zw * _2386));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2386 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2367);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2591 = _487_fa_pbr.z < 0.5f;\n    bool _2598;\n    if (!_2591)\n    {\n        _2598 = _2139_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2598 = _2591;\n    }\n    if (_2598)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2139_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2611 = fa_light_texel(param);\n    float _2612 = _2611.x;\n    if (_2612 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2621 = int(_2612 + 0.5f);\n    int param_1 = _2621;\n    float4 _2625 = fa_light_texel(param_1);\n    int param_2 = _2621 + 1;\n    float4 _2630 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2633 = _2625.y;\n    if (_2633 > 0.0f)\n    {\n        float _2650 = 1.0f - smoothstep(0.75f * _2633, _2633, length(world - _2139_fa_shadow_eye.xyz));\n        fade = _2650;\n        if (_2650 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2625.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2674 = (_2621 + 2) + (face * 6);\n    int param_4 = _2674;\n    int param_5 = _2674 + 1;\n    int param_6 = _2674 + 3;\n    float4 _2688 = fa_light_texel(param_6);\n    int param_7 = _2674 + 4;\n    float4 _2693 = fa_light_texel(param_7);\n    int param_8 = _2674 + 5;\n    float4 _2698 = fa_light_texel(param_8);\n    float _2710 = _2698.x * max(dot(_2688, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2715 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2738 = clamp(dot(n, _2688.xyz), -1.0f, 1.0f);\n    float _2757 = min(sqrt(1.0f - (_2738 * _2738)) / max(abs(dot(n, world - lpos)) / max(dot(_2688, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2760 = _2630.y;\n    float _2762;\n    if (_2760 > 0.0f)\n    {\n        _2762 = _2760;\n    }\n    else\n    {\n        _2762 = 1.5f * _2710;\n    }\n    float4 _2782 = float4(world + (n * (_2762 * sqrt(1.0f - (_2715 * _2715)))), 1.0f);\n    float _2786 = dot(_2688, _2782);\n    float _2789 = _2698.y;\n    if (_2786 < _2789)\n    {\n        return 1.0f;\n    }\n    float2 _2804 = float2(dot(fa_light_texel(param_4), _2782), dot(fa_light_texel(param_5), _2782)) / _2786.xx;\n    float _2806 = _2804.x;\n    bool _2809 = _2806 < _2693.x;\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2806 > _2693.z;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2827;\n    if (!_2818)\n    {\n        _2827 = _2804.y < _2693.y;\n    }\n    else\n    {\n        _2827 = _2818;\n    }\n    bool _2836;\n    if (!_2827)\n    {\n        _2836 = _2804.y > _2693.w;\n    }\n    else\n    {\n        _2836 = _2827;\n    }\n    if (_2836)\n    {\n        return 1.0f;\n    }\n    float _2842 = _2630.x;\n    float _2844;\n    if (_2842 > 0.0f)\n    {\n        _2844 = _2842;\n    }\n    else\n    {\n        _2844 = 1.5f * _2710;\n    }\n    float2 param_9 = _2804;\n    float4 param_10 = _2693;\n    float param_11 = _2786 - (_2844 * (1.0f + (0.5f * _2757)));\n    float param_12 = _2710;\n    float param_13 = 1.0f;\n    float param_14 = _2698.z * 0.25f;\n    float param_15 = (_2710 * min(_2757, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2789, _2698.z);\n    int param_17 = int(_2625.z + 0.5f);\n    float param_18 = _2625.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3404 = _487_fa_ct_b.w > 0.5f;\n    bool _3410;\n    if (_3404)\n    {\n        _3410 = _487_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3410 = _3404;\n    }\n    bool _3416;\n    if (_3410)\n    {\n        _3416 = _2139_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3416 = _3410;\n    }\n    if (_3416)\n    {\n        int param = (int(_2139_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3428 = fa_light_texel(param);\n        float _3429 = _3428.z;\n        if (_3429 > 0.5f)\n        {\n            traced = true;\n            float _3442 = dot(_487_fa_ct_fwd.xyz, world) + _487_fa_ct_fwd.w;\n            float _3448 = ((0.00200000009499490261077880859375f * _3442) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3454 = float4(world, 1.0f);\n            float _3459 = dot(_487_fa_ct_vpw, _3454);\n            if (_3459 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3476 = float2(dot(_487_fa_ct_vpx, _3454), dot(_487_fa_ct_vpy, _3454)) / _3459.xx;\n                float _3481 = (_3476.x * 0.5f) + 0.5f;\n                float _3485;\n                if (_487_fa_ct_a.y > 0.5f)\n                {\n                    _3485 = (_3476.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3485 = 0.5f - (_3476.y * 0.5f);\n                }\n                bool _3501 = _3481 >= 0.0f;\n                bool _3507;\n                if (_3501)\n                {\n                    _3507 = _3481 < 1.0f;\n                }\n                else\n                {\n                    _3507 = _3501;\n                }\n                bool _3513;\n                if (_3507)\n                {\n                    _3513 = _3485 >= 0.0f;\n                }\n                else\n                {\n                    _3513 = _3507;\n                }\n                bool _3519;\n                if (_3513)\n                {\n                    _3519 = _3485 < 1.0f;\n                }\n                else\n                {\n                    _3519 = _3513;\n                }\n                if (_3519)\n                {\n                    int2 _3526 = int2(_487_fa_ct_a.zw);\n                    int2 _3537 = clamp(int2(float2(_3481, _3485) * _487_fa_ct_a.zw), int2(0, 0), _3526 - int2(1, 1));\n                    float _3541;\n                    if (_3429 < 1.5f)\n                    {\n                        _3541 = 1.0f;\n                    }\n                    else\n                    {\n                        _3541 = (_3429 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3556 = fa_screen_tex.Load(int3(_3537, 0));\n                    bool _3559 = _3556.w > 0.5f;\n                    bool _3569;\n                    if (_3559)\n                    {\n                        _3569 = abs(_3442 - _3556.x) <= _3448;\n                    }\n                    else\n                    {\n                        _3569 = _3559;\n                    }\n                    if (_3569)\n                    {\n                        best = mod(floor(_3556.z / _3541), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3537 + int2(-1, -1);\n                        int2 param_2 = _3526;\n                        float param_3 = _3442;\n                        float param_4 = _3448;\n                        float param_5 = _3541;\n                        float param_6 = best;\n                        float _3595 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3595;\n                        int2 param_7 = _3537 + int2(0, -1);\n                        int2 param_8 = _3526;\n                        float param_9 = _3442;\n                        float param_10 = _3448;\n                        float param_11 = _3541;\n                        float param_12 = _3595;\n                        float _3610 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3610;\n                        int2 param_13 = _3537 + int2(1, -1);\n                        int2 param_14 = _3526;\n                        float param_15 = _3442;\n                        float param_16 = _3448;\n                        float param_17 = _3541;\n                        float param_18 = _3610;\n                        float _3625 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3625;\n                        int2 param_19 = _3537 + int2(-1, 0);\n                        int2 param_20 = _3526;\n                        float param_21 = _3442;\n                        float param_22 = _3448;\n                        float param_23 = _3541;\n                        float param_24 = _3625;\n                        float _3640 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3640;\n                        int2 param_25 = _3537 + int2(1, 0);\n                        int2 param_26 = _3526;\n                        float param_27 = _3442;\n                        float param_28 = _3448;\n                        float param_29 = _3541;\n                        float param_30 = _3640;\n                        float _3655 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3655;\n                        int2 param_31 = _3537 + int2(-1, 1);\n                        int2 param_32 = _3526;\n                        float param_33 = _3442;\n                        float param_34 = _3448;\n                        float param_35 = _3541;\n                        float param_36 = _3655;\n                        float _3670 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3670;\n                        int2 param_37 = _3537 + int2(0, 1);\n                        int2 param_38 = _3526;\n                        float param_39 = _3442;\n                        float param_40 = _3448;\n                        float param_41 = _3541;\n                        float param_42 = _3670;\n                        float _3685 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3685;\n                        int2 param_43 = _3537 + int2(1, 1);\n                        int2 param_44 = _3526;\n                        float param_45 = _3442;\n                        float param_46 = _3448;\n                        float param_47 = _3541;\n                        float param_48 = _3685;\n                        float _3700 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3700;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3703 = !traced;\n    bool _3710;\n    if (!_3703)\n    {\n        _3710 = _487_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3710 = _3703;\n    }\n    if (_3710)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2129;\n    if (i == 0)\n    {\n        _2129 = _2139_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2145;\n        if (i == 1)\n        {\n            _2145 = _2139_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2153;\n            if (i == 2)\n            {\n                _2153 = _2139_fa_shadow_split.z;\n            }\n            else\n            {\n                _2153 = _2139_fa_shadow_split.w;\n            }\n            _2145 = _2153;\n        }\n        _2129 = _2145;\n    }\n    return _2129;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2432 = max(_2139_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2437 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2443 = sqrt(1.0f - (_2437 * _2437));\n    float _2451 = min(_2443 / max(_2437, 0.20000000298023223876953125f), 4.0f);\n    float _2456;\n    if (_2139_fa_shadow_bias.y > 0.0f)\n    {\n        _2456 = _2139_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2456 = 1.5f * _2139_fa_shadow_info[ci].x;\n    }\n    float4 _2481 = mul(float4(world + (n * (_2456 * _2443)), 1.0f), _2139_fa_shadow_mat[ci]);\n    float _2488 = _2481.x;\n    bool _2491 = _2488 < _2139_fa_shadow_rect[ci].x;\n    bool _2500;\n    if (!_2491)\n    {\n        _2500 = _2488 > _2139_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2500 = _2491;\n    }\n    bool _2509;\n    if (!_2500)\n    {\n        _2509 = _2481.y < _2139_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2509 = _2500;\n    }\n    bool _2518;\n    if (!_2509)\n    {\n        _2518 = _2481.y > _2139_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2518 = _2509;\n    }\n    bool _2525;\n    if (!_2518)\n    {\n        _2525 = _2481.z > 1.0f;\n    }\n    else\n    {\n        _2525 = _2518;\n    }\n    if (_2525)\n    {\n        return -1.0f;\n    }\n    float _2533;\n    if (_2139_fa_shadow_bias.x > 0.0f)\n    {\n        _2533 = _2139_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2533 = 1.5f * _2139_fa_shadow_info[ci].x;\n    }\n    float2 param = _2481.xy;\n    float4 param_1 = _2139_fa_shadow_rect[ci];\n    float param_2 = _2481.z - ((_2533 * (1.0f + (0.5f * _2451))) / _2432);\n    float param_3 = _2139_fa_shadow_info[ci].x;\n    float param_4 = _2432;\n    float param_5 = _2432 * 0.25f;\n    float param_6 = ((_2139_fa_shadow_info[ci].x * min(_2451, 3.0f)) * 0.5f) / _2432;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2139_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2139_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_487_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2911 = int(_2139_fa_shadow_cfg.x + 0.5f);\n    if (_2911 < 1)\n    {\n        return 1.0f;\n    }\n    float _2926 = dot(world - _2139_fa_shadow_eye.xyz, _2139_fa_shadow_fwd.xyz);\n    int param = _2911 - 1;\n    if (_2926 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2938 = _2911 > 1;\n    bool _2945;\n    if (_2938)\n    {\n        _2945 = _2926 > _2139_fa_shadow_split.x;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    if (_2945)\n    {\n        ci = 1;\n    }\n    bool _2949 = _2911 > 2;\n    bool _2956;\n    if (_2949)\n    {\n        _2956 = _2926 > _2139_fa_shadow_split.y;\n    }\n    else\n    {\n        _2956 = _2949;\n    }\n    if (_2956)\n    {\n        ci = 2;\n    }\n    bool _2960 = _2911 > 3;\n    bool _2967;\n    if (_2960)\n    {\n        _2967 = _2926 > _2139_fa_shadow_split.z;\n    }\n    else\n    {\n        _2967 = _2960;\n    }\n    if (_2967)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2978 = min(_2911, 4);\n    float _3019;\n    for (int c = ci; c < _2978; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2998 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2998;\n            break;\n        }\n        if (_2998 < 0.0f)\n        {\n            continue;\n        }\n        s = _2998;\n        ci = c;\n        if (_2139_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3019 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3019 = _2139_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3038 = _2139_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3019, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2926 - (fa_shadow_split_at(param_7) - _3038)) / _3038, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3070;\n        if ((ci + 1) < _2911)\n        {\n            _3070 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3070 = 1.0f;\n        }\n        s = lerp(s, _3070, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3178 = _487_fa_ct_b.y > 0.5f;\n    bool _3184;\n    if (_3178)\n    {\n        _3184 = _487_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3184 = _3178;\n    }\n    if (_3184)\n    {\n        float _3198 = dot(_487_fa_ct_fwd.xyz, fa_world_pos) + _487_fa_ct_fwd.w;\n        float4 _3206 = float4(fa_world_pos, 1.0f);\n        float _3212 = dot(_487_fa_ct_vpw, _3206);\n        if (_3212 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3231 = float2(dot(_487_fa_ct_vpx, _3206), dot(_487_fa_ct_vpy, _3206)) / _3212.xx;\n            float _3236 = (_3231.x * 0.5f) + 0.5f;\n            float _3240;\n            if (_487_fa_ct_a.y > 0.5f)\n            {\n                _3240 = (_3231.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3240 = 0.5f - (_3231.y * 0.5f);\n            }\n            bool _3256 = _3236 >= 0.0f;\n            bool _3262;\n            if (_3256)\n            {\n                _3262 = _3236 < 1.0f;\n            }\n            else\n            {\n                _3262 = _3256;\n            }\n            bool _3268;\n            if (_3262)\n            {\n                _3268 = _3240 >= 0.0f;\n            }\n            else\n            {\n                _3268 = _3262;\n            }\n            bool _3274;\n            if (_3268)\n            {\n                _3274 = _3240 < 1.0f;\n            }\n            else\n            {\n                _3274 = _3268;\n            }\n            if (_3274)\n            {\n                float4 _3299 = fa_screen_tex.Load(int3(clamp(int2(float2(_3236, _3240) * _487_fa_ct_a.zw), int2(0, 0), int2(_487_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3302 = _3299.w > 0.5f;\n                bool _3318;\n                if (_3302)\n                {\n                    _3318 = abs(_3198 - _3299.x) <= (((0.00200000009499490261077880859375f * _3198) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3318 = _3302;\n                }\n                if (_3318)\n                {\n                    rt_hit = true;\n                    rt_vis = _3299.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3325 = !rt_hit;\n    bool _3332;\n    if (!_3325)\n    {\n        _3332 = _487_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3332 = _3325;\n    }\n    if (_3332)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3348;\n        if (_487_fa_ct_b.z > 0.5f)\n        {\n            _3348 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3348 = rt_vis;\n        }\n        return _3348;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4088 = _487_fa_ct_a.x < 0.5f;\n    bool _4095;\n    if (!_4088)\n    {\n        _4095 = _2139_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4095 = _4088;\n    }\n    if (_4095)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2139_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4108 = fa_light_texel(param);\n    float _4109 = _4108.y;\n    float len = _4109;\n    if (_4109 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4121 = length(world - _487_fa_camera_pos.xyz);\n    float _4130 = 1.0f - smoothstep(0.5f * _487_fa_ct_b.x, _487_fa_ct_b.x, _4121);\n    if (_4130 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4136 = len;\n    float _4139 = min(_4136, 0.89999997615814208984375f * dist);\n    len = _4139;\n    float _4145 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4121);\n    float _4150 = _4145 + (0.5f * _4139);\n    float3 _4156 = world + (gn * _4145);\n    float _4158 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4220;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4174 = (float(k) + _4158) * 0.083333335816860198974609375f;\n        float3 _4182 = _4156 + (l * (_4174 * len));\n        float4 _4188 = float4(_4182, 1.0f);\n        float _4193 = dot(_487_fa_ct_vpw, _4188);\n        if (_4193 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4211 = float2(dot(_487_fa_ct_vpx, _4188), dot(_487_fa_ct_vpy, _4188)) / _4193.xx;\n        float _4215 = _4211.x * 0.5f;\n        float _4216 = _4215 + 0.5f;\n        if (_487_fa_ct_a.y > 0.5f)\n        {\n            _4220 = (_4211.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4220 = 0.5f - (_4211.y * 0.5f);\n        }\n        bool _4236 = _4216 < 0.0f;\n        bool _4243;\n        if (!_4236)\n        {\n            _4243 = _4216 >= 1.0f;\n        }\n        else\n        {\n            _4243 = _4236;\n        }\n        bool _4250;\n        if (!_4243)\n        {\n            _4250 = _4220 < 0.0f;\n        }\n        else\n        {\n            _4250 = _4243;\n        }\n        bool _4257;\n        if (!_4250)\n        {\n            _4257 = _4220 >= 1.0f;\n        }\n        else\n        {\n            _4257 = _4250;\n        }\n        if (_4257)\n        {\n            break;\n        }\n        float4 _4281 = fa_screen_tex.Load(int3(clamp(int2(float2(_4216, _4220) * _487_fa_ct_a.zw), int2(0, 0), int2(_487_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4281.w < 0.5f)\n        {\n            continue;\n        }\n        float _4299 = (dot(_487_fa_ct_fwd.xyz, _4182) + _487_fa_ct_fwd.w) - _4281.x;\n        if ((_4299 > _4145) && (_4299 < _4150))\n        {\n            occ = max(occ, (1.0f - (_4174 * _4174)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4216, 0.5f - _4215), min(_4220, 1.0f - _4220))));\n        }\n    }\n    return 1.0f - (occ * _4130);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _4431 = fa_baked_keep(param);\n    if (_4431 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _7314 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _7314;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _4457 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _7316 = _4457.color;\n    float _7317 = _4457.attenuation;\n    float _7318 = _4457.shadow;\n    bool _4460 = _4457.type == 0;\n    if (_4460 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _4457.direction;\n        float _4471 = fa_shadow_factor(param_5, param_6);\n        _7318 = _4471;\n        _7316 *= _4471;\n    }\n    else\n    {\n        bool _4482 = _4457.type != 0;\n        bool _4488;\n        if (_4482)\n        {\n            _4488 = _7317 > 0.0f;\n        }\n        else\n        {\n            _4488 = _4482;\n        }\n        if (_4488)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4457.direction;\n            float _4507 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _7318 = _4507;\n            _7316 *= _4507;\n        }\n    }\n    bool _4517 = _487_fa_ct_a.x > 0.5f;\n    bool _4523;\n    if (_4517)\n    {\n        _4523 = _7317 > 0.0f;\n    }\n    else\n    {\n        _4523 = _4517;\n    }\n    if (_4523)\n    {\n        float _4530;\n        if (_4460)\n        {\n            _4530 = 1000000000.0f;\n        }\n        else\n        {\n            _4530 = _4457._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _4457.direction;\n        float param_18 = _4530;\n        float _4548 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _7318 *= _4548;\n        _7316 *= _4548;\n    }\n    float _4561 = _7317;\n    float _4562 = _4561 * _4431;\n    _7317 = _4562;\n    float3 _4566 = _7316;\n    float3 _4567 = _4566 * _4431;\n    _7316 = _4567;\n    LightSample _7333 = { _4457.direction, _4567, _4562, _7318, _4457._distance, _4457.type };\n    return _7333;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2139_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3098 = int(_2139_fa_shadow_cfg.x + 0.5f);\n    float _3108 = dot(world - _2139_fa_shadow_eye.xyz, _2139_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3113 = _3098 > 0;\n    bool _3122;\n    if (_3113)\n    {\n        int param = _3098 - 1;\n        _3122 = _3108 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3122 = _3113;\n    }\n    if (_3122)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3128 = _3098 > 1;\n        bool _3135;\n        if (_3128)\n        {\n            _3135 = _3108 > _2139_fa_shadow_split.x;\n        }\n        else\n        {\n            _3135 = _3128;\n        }\n        if (_3135)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3141 = _3098 > 2;\n        bool _3148;\n        if (_3141)\n        {\n            _3148 = _3108 > _2139_fa_shadow_split.y;\n        }\n        else\n        {\n            _3148 = _3141;\n        }\n        if (_3148)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3154 = _3098 > 3;\n        bool _3161;\n        if (_3154)\n        {\n            _3161 = _3108 > _2139_fa_shadow_split.z;\n        }\n        else\n        {\n            _3161 = _3154;\n        }\n        if (_3161)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4647 = int2(frag) & int2(3, 3);\n    int _4650 = _4647.x;\n    int _4653 = _4647.y;\n    int _4654 = _4653 & 1;\n    int _4667 = _4653 >> 1;\n    return (float((4 * ((2 * ((_4650 & 1) ^ _4654)) + _4654)) + ((2 * ((_4650 >> 1) ^ _4667)) + _4667)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4690 = _487_fa_retro.z > 0.5f;\n    if (_4690)\n    {\n        float3 param = c;\n        float3 _4695 = fa_linear_to_srgb(param);\n        c = _4695;\n    }\n    float _4700 = exp2(_487_fa_retro.x) - 1.0f;\n    float _4705;\n    if (_487_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4705 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4705 = 0.5f;\n    }\n    c = floor((c * _4700) + _4705.xxx) / _4700.xxx;\n    if (_4690)\n    {\n        float3 param_2 = c;\n        float3 _4731 = fa_srgb_to_linear(param_2);\n        c = _4731;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _7019 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _7019 = -_7019;\n    }\n    float2 param = fa_uv;\n    float2 _6546 = fa_retro_uv(param);\n    float3 _6556 = normalize(_487_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _7032 = { fa_world_pos, _7019, fa_world_tangent, _6546, fa_vertex_color, _6556, gl_FrontFacing };\n    SurfaceInput param_2 = _7032;\n    Surface _6564 = fa_standard_surface(param_2);\n    float3 _7058 = _6564.albedo;\n    float _7059 = _6564.alpha;\n    float3 _7060 = _6564.normal;\n    float _7061 = _6564.metallic;\n    float _7062 = _6564.roughness;\n    float _7063 = _6564.occlusion;\n    float3 _7064 = _6564.emission;\n    float _7065 = _6564.clearcoat;\n    float _7066 = _6564.clearcoat_roughness;\n    float3 _7067 = _6564.sheen_color;\n    float _7068 = _6564.sheen_roughness;\n    float _7069 = _6564.anisotropy;\n    float _7070 = _6564.anisotropy_rotation;\n    float _7071 = _6564.specular;\n    float _7072 = _6564.ior;\n    float3 _7073 = _6564.specular_color;\n    float _7074 = _6564.transmission;\n    float _7075 = _6564.thickness;\n    float3 _7076 = _6564.attenuation_color;\n    float _7077 = _6564.attenuation_distance;\n    float _7078 = _6564.hair;\n    float _7079 = _6564.hair_shift;\n    float _7080 = _6564.hair_secondary_shift;\n    float3 _7081 = _6564.hair_secondary_color;\n    float _7082 = _6564.hair_wrap;\n    float2 _7083 = _6564.hair_flow;\n    SurfaceInput _7040 = { fa_world_pos, _7019, fa_world_tangent, _6546, fa_vertex_color, _6556, gl_FrontFacing };\n    SurfaceInput param_3 = _7040;\n    Surface param_4 = _6564;\n    surface(param_3, param_4);\n    _7058 = param_4.albedo;\n    _7059 = param_4.alpha;\n    _7060 = param_4.normal;\n    _7061 = param_4.metallic;\n    _7062 = param_4.roughness;\n    _7063 = param_4.occlusion;\n    _7064 = param_4.emission;\n    _7065 = param_4.clearcoat;\n    _7066 = param_4.clearcoat_roughness;\n    _7067 = param_4.sheen_color;\n    _7068 = param_4.sheen_roughness;\n    _7069 = param_4.anisotropy;\n    _7070 = param_4.anisotropy_rotation;\n    _7071 = param_4.specular;\n    _7072 = param_4.ior;\n    _7073 = param_4.specular_color;\n    _7074 = param_4.transmission;\n    _7075 = param_4.thickness;\n    _7076 = param_4.attenuation_color;\n    _7077 = param_4.attenuation_distance;\n    _7078 = param_4.hair;\n    _7079 = param_4.hair_shift;\n    _7080 = param_4.hair_secondary_shift;\n    _7081 = param_4.hair_secondary_color;\n    _7082 = param_4.hair_wrap;\n    _7083 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _7019;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _7058 = param_7;\n    _7060 = param_8;\n    if (_487_fa_emissive.w < 0.5f)\n    {\n        Surface _7189 = { _7058, _7059, _7060, _7061, _7062, _7063, _7064, _7065, _7066, _7067, _7068, _7069, _7070, _7071, _7072, _7073, _7074, _7075, _7076, _7077, _7078, _7079, _7080, _7081, _7082, _7083 };\n        Surface param_9 = _7189;\n        float3 param_10 = _7019;\n        fa_apply_weather(param_9, param_10);\n        _7058 = param_9.albedo;\n        _7059 = param_9.alpha;\n        _7060 = param_9.normal;\n        _7061 = param_9.metallic;\n        _7062 = param_9.roughness;\n        _7063 = param_9.occlusion;\n        _7064 = param_9.emission;\n        _7065 = param_9.clearcoat;\n        _7066 = param_9.clearcoat_roughness;\n        _7067 = param_9.sheen_color;\n        _7068 = param_9.sheen_roughness;\n        _7069 = param_9.anisotropy;\n        _7070 = param_9.anisotropy_rotation;\n        _7071 = param_9.specular;\n        _7072 = param_9.ior;\n        _7073 = param_9.specular_color;\n        _7074 = param_9.transmission;\n        _7075 = param_9.thickness;\n        _7076 = param_9.attenuation_color;\n        _7077 = param_9.attenuation_distance;\n        _7078 = param_9.hair;\n        _7079 = param_9.hair_shift;\n        _7080 = param_9.hair_secondary_shift;\n        _7081 = param_9.hair_secondary_color;\n        _7082 = param_9.hair_wrap;\n        _7083 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_487_fa_emissive.w > 0.5f)\n    {\n        result = _7058;\n    }\n    else\n    {\n        float3 _6615 = _7060;\n        float3 _6616 = normalize(_6615);\n        _7060 = _6616;\n        float3 param_11 = _6616;\n        SurfaceInput _7048 = { fa_world_pos, _7019, fa_world_tangent, _6546, fa_vertex_color, _6556, gl_FrontFacing };\n        SurfaceInput param_12 = _7048;\n        Surface _7242 = { _7058, _7059, _7060, _7061, _7062, _7063, _7064, _7065, _7066, _7067, _7068, _7069, _7070, _7071, _7072, _7073, _7074, _7075, _7076, _7077, _7078, _7079, _7080, _7081, _7082, _7083 };\n        Surface param_13 = _7242;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _6635 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _6635; ln++)\n        {\n            int param_15 = ln;\n            int _6648 = fa_cl_light(param_15);\n            int param_16 = _6648;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _6648;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _7019;\n            LightSample _6664 = fa_light_shadowed(param_17, param_18, param_19);\n            SurfaceInput _7056 = { fa_world_pos, _7019, fa_world_tangent, _6546, fa_vertex_color, _6556, gl_FrontFacing };\n            SurfaceInput param_20 = _7056;\n            Surface _7269 = { _7058, _7059, _7060, _7061, _7062, _7063, _7064, _7065, _7066, _7067, _7068, _7069, _7070, _7071, _7072, _7073, _7074, _7075, _7076, _7077, _7078, _7079, _7080, _7081, _7082, _7083 };\n            Surface param_21 = _7269;\n            LightSample param_22 = _6664;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _6679 = result;\n    float3 _6680 = _6679 + _7064;\n    result = _6680;\n    float3 param_23 = _6680;\n    float3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _6689 = _487_fa_fog.w > 0.0f;\n    bool _6696;\n    if (!_6689)\n    {\n        _6696 = _487_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _6696 = _6689;\n    }\n    if (_6696)\n    {\n        float3 _6705 = fa_world_pos - _487_fa_camera_pos.xyz;\n        float _6711 = dot(_6705, _487_fa_fog_c.xyz);\n        bool _6715 = _487_fa_fog_c.w > 0.5f;\n        float _6716;\n        if (_6715)\n        {\n            _6716 = _6711;\n        }\n        else\n        {\n            _6716 = length(_6705);\n        }\n        float _6728 = _6716 - _487_fa_fog_b.x;\n        if (_6728 > 0.0f)\n        {\n            float _6737 = _487_fa_fog.w * _6728;\n            float tau = _6737 * _6737;\n            if (_487_fa_fog_b.y > 0.0f)\n            {\n                float _6753;\n                if (_6715)\n                {\n                    _6753 = fa_world_pos.y - (_487_fa_fog_c.y * _6711);\n                }\n                else\n                {\n                    _6753 = _487_fa_camera_pos.y;\n                }\n                float _6774 = lerp(_6753, fa_world_pos.y, clamp(_487_fa_fog_b.x / _6716, 0.0f, 1.0f));\n                float _6778 = fa_world_pos.y - _6774;\n                float _6783 = _6774 - _487_fa_fog_b.z;\n                float _6788 = fa_world_pos.y - _487_fa_fog_b.z;\n                bool _6791 = _6783 <= 0.0f;\n                bool _6792 = !_6791;\n                bool _6798;\n                if (_6792)\n                {\n                    _6798 = _487_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6798 = _6791;\n                }\n                float _6799;\n                if (_6798)\n                {\n                    _6799 = _487_fa_fog_b.y;\n                }\n                else\n                {\n                    _6799 = _487_fa_fog_b.y * exp(-min(_487_fa_fog_b.w * _6783, 80.0f));\n                }\n                bool _6826;\n                if (_6792)\n                {\n                    _6826 = _487_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6826 = _6791;\n                }\n                float _6827;\n                if (_6826)\n                {\n                    _6827 = _487_fa_fog_b.y * _6783;\n                }\n                else\n                {\n                    _6827 = (_487_fa_fog_b.y * (1.0f - exp(-min(_487_fa_fog_b.w * _6783, 80.0f)))) / _487_fa_fog_b.w;\n                }\n                bool _6852 = _6788 <= 0.0f;\n                bool _6859;\n                if (!_6852)\n                {\n                    _6859 = _487_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6859 = _6852;\n                }\n                float _6860;\n                if (_6859)\n                {\n                    _6860 = _487_fa_fog_b.y * _6788;\n                }\n                else\n                {\n                    _6860 = (_487_fa_fog_b.y * (1.0f - exp(-min(_487_fa_fog_b.w * _6788, 80.0f)))) / _487_fa_fog_b.w;\n                }\n                float _6887;\n                if (abs(_6778) < 0.001000000047497451305389404296875f)\n                {\n                    _6887 = _6799;\n                }\n                else\n                {\n                    _6887 = (_6860 - _6827) / _6778;\n                }\n                tau += (_6728 * max(_6887, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_487_fa_retro.w > 0.5f)\n            {\n                f = clamp((_6716 - _487_fa_retro_b.x) / max(_487_fa_retro_b.y - _487_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _487_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_487_fa_retro.x > 0.0f)\n    {\n        float3 param_25 = result;\n        float3 _6957 = fa_retro_depth(param_25);\n        result = _6957;\n    }\n    fa_frag_color = float4(result, _7059);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_487",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2139",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _335_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(_335_fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexIndex >= _367)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexIndex) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _726 = { mul(float4(position, 1.0f), model).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _726;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _97 = _89_fa_retro.x > 0.0f;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0f;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / _122.xx) * _118) + 0.5f.xx) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _146;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    float4 _601 = mul(float4(_733, 1.0f), _89_fa_view_proj);\n    float4 clip = _601;\n    float4 param_6 = _601;\n    float4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_487",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2139",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _69_fa_view_proj : packoffset(c0);\n    row_major float4x4 _69_fa_light_vp : packoffset(c4);\n    float4 _69_fa_uv_scale : packoffset(c8);\n    float4 _69_fa_time : packoffset(c9);\n    float4 _69_fa_lm_so : packoffset(c10);\n    float4 _69_fa_retro : packoffset(c11);\n    float4 _69_fa_weather : packoffset(c12);\n    float4 _69_fa_weather2 : packoffset(c13);\n    float4 _69_fa_wind_a : packoffset(c14);\n    float4 _69_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _309_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_309_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _348 = abs(weights[i]);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * _348);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * _348);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * _348);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _584 = { mul(float4(position, 1.0f), model).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _584;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _69_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69_fa_retro.x * _69_fa_retro.y, _69_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_69_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _438 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _591 = _438.world_pos;\n    fa_world_pos = _591;\n    fa_world_normal = _438.world_normal;\n    fa_world_tangent = _438.world_tangent;\n    fa_vertex_color = _438.color;\n    float4 _465 = mul(float4(_591, 1.0f), _69_fa_view_proj);\n    float4 clip = _465;\n    float4 param_6 = _465;\n    float4 _468 = fa_retro_snap(param_6);\n    clip = _468;\n    float2 param_7 = _438.uv;\n    float4 param_8 = _468;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _549 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_549, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_487",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2139",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n    float4 _95_fa_wind_a : packoffset(c14);\n    float4 _95_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _335_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _175 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_175 >> 16) & 255), float((_175 >> 8) & 255), float(_175 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _469 = int(_335_fa_skin_info.y);\n    return (_469 == (-2)) ? fa_anim_header : _469;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _479 = fa_morph_header();\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    float4 _488 = fa_pal_texel(param);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (gl_VertexIndex >= _498)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        float4 _550 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + gl_VertexIndex) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _632 = tangent;\n    float3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n    bool _648;\n    if (shading)\n    {\n        _648 = int(_335_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _648 = shading;\n    }\n    if (_648)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_507 & 2) != 0)\n        {\n            float4 _664 = tangent;\n            float4 _666 = tangent;\n            float4 _671 = tangent;\n            float3 _673 = _671.xyz * rsqrt(max(dot(_664.xyz, _666.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _673.x;\n            tangent.y = _673.y;\n            tangent.z = _673.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_335_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _374 = abs(weights[i]);\n        int param = _369;\n        r0 += (fa_pal_texel(param) * _374);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1) * _374);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2) * _374);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _866 = { mul(float4(position, 1.0f), model).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _866;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _103 = _95_fa_retro.x > 0.0f;\n    bool _110;\n    if (_103)\n    {\n        _110 = p.w > 0.0f;\n    }\n    else\n    {\n        _110 = _103;\n    }\n    if (_110)\n    {\n        float2 _124 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _125 = p;\n        float _128 = p.w;\n        float _139 = p.w;\n        float2 _140 = (floor(((_125.xy / _128.xx) * _124) + 0.5f.xx) / _124) * _139;\n        p.x = _140.x;\n        p.y = _140.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _152;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _152 = uv * p.w;\n    }\n    else\n    {\n        _152 = uv;\n    }\n    return _152;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _705 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _873 = _705.world_pos;\n    fa_world_pos = _873;\n    fa_world_normal = _705.world_normal;\n    fa_world_tangent = _705.world_tangent;\n    fa_vertex_color = _705.color;\n    float4 _732 = mul(float4(_873, 1.0f), _95_fa_view_proj);\n    float4 clip = _732;\n    float4 param_6 = _732;\n    float4 _735 = fa_retro_snap(param_6);\n    clip = _735;\n    float2 param_7 = _705.uv;\n    float4 param_8 = _735;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _836 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_836, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_487",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2139",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _75_fa_view_proj : packoffset(c0);\n    row_major float4x4 _75_fa_light_vp : packoffset(c4);\n    float4 _75_fa_uv_scale : packoffset(c8);\n    float4 _75_fa_time : packoffset(c9);\n    float4 _75_fa_lm_so : packoffset(c10);\n    float4 _75_fa_retro : packoffset(c11);\n    float4 _75_fa_weather : packoffset(c12);\n    float4 _75_fa_weather2 : packoffset(c13);\n    float4 _75_fa_wind_a : packoffset(c14);\n    float4 _75_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _343_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _343_fa_vel_prev_vp : packoffset(c4);\n    float4 _343_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _75_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _605 = { mul(float4(position, 1.0f), model).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _605;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _83 = _75_fa_retro.x > 0.0f;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0f;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75_fa_retro.x * _75_fa_retro.y, _75_fa_retro.x) * 0.5f;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / _108.xx) * _104) + 0.5f.xx) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _132;\n    if (_75_fa_retro.z > 0.5f)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _612 = _362.world_pos;\n    float4 _373 = float4(_612, 1.0f);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = mul(_373, _75_fa_view_proj);\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_373, _75_fa_light_vp).z;\n    fa_pre_r0 = float3(_75_fa_light_vp[0].x, _75_fa_light_vp[1].x, _75_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75_fa_light_vp[0].y, _75_fa_light_vp[1].y, _75_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75_fa_light_vp[0].z, _75_fa_light_vp[1].z, _75_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_373, _343_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_612 + mul(_462, fa_prev_model()).xyz) - mul(_462, model).xyz, 1.0f), _343_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1000 = base_t;\n    _1000.x = _258.x;\n    _1000.y = _258.y;\n    _1000.z = _258.z;\n    base_t = _1000;\n    float4 _274 = (_1000 * _199_fa_base_color) * i.vertex_color;\n    float3 _943 = i.world_normal;\n    float2 _966 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _966 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _1008 = _337;\n            _1008.x = _339.x;\n            _1008.y = _339.y;\n            m = _1008;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1008;\n            _943 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1011 = mrt;\n    _1011.x = _370.x;\n    _1011.y = _370.y;\n    _1011.z = _370.z;\n    mrt = _1011;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _948 = _199_fa_layers_a.x;\n    float _949 = _199_fa_layers_a.y;\n    float _952 = _199_fa_layers_a.z;\n    float _951 = _199_fa_layers_b.w;\n    float _954 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _948 *= _414.y;\n            _949 *= _414.z;\n            _951 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _952 *= mrt.x;\n            _954 *= mrt.w;\n        }\n    }\n    Surface _993 = { _274.xyz, _274.w, _943, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _948, _949, _199_fa_layers_b.xyz, _951, _952, _199_fa_layers_a.w, _954, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _966 };\n    return _993;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _814 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _814 = -_814;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    float3 _626 = normalize(_199_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _827 = { fa_world_pos, _814, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_1 = _827;\n    SurfaceInput _835 = { fa_world_pos, _814, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_2 = _835;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _641 = normalize(param_3.normal);\n    float3 _656 = normalize(float3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / ((abs(_656.x) + abs(_656.y)) + abs(_668)).xx;\n    if (_668 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _112_fa_view_proj : packoffset(c0);\n    row_major float4x4 _112_fa_light_vp : packoffset(c4);\n    float4 _112_fa_uv_scale : packoffset(c8);\n    float4 _112_fa_time : packoffset(c9);\n    float4 _112_fa_lm_so : packoffset(c10);\n    float4 _112_fa_retro : packoffset(c11);\n    float4 _112_fa_weather : packoffset(c12);\n    float4 _112_fa_weather2 : packoffset(c13);\n    float4 _112_fa_wind_a : packoffset(c14);\n    float4 _112_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _361_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _797_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _797_fa_vel_prev_vp : packoffset(c4);\n    float4 _797_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(_361_fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexIndex >= _393)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexIndex) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _112_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1081 = { mul(float4(position, 1.0f), model).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1081;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _119 = _112_fa_retro.x > 0.0f;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0f;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112_fa_retro.x * _112_fa_retro.y, _112_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_112_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexIndex >= _604)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexIndex) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _688 = int(_361_fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1088 = _816.world_pos;\n    float4 _827 = float4(_1088, 1.0f);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = mul(_827, _112_fa_view_proj);\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_827, _112_fa_light_vp).z;\n    fa_pre_r0 = float3(_112_fa_light_vp[0].x, _112_fa_light_vp[1].x, _112_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112_fa_light_vp[0].y, _112_fa_light_vp[1].y, _112_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112_fa_light_vp[0].z, _112_fa_light_vp[1].z, _112_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_827, _797_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1088 + mul(_915, fa_prev_model()).xyz) - mul(_915, model).xyz, 1.0f), _797_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _95_fa_view_proj : packoffset(c0);\n    row_major float4x4 _95_fa_light_vp : packoffset(c4);\n    float4 _95_fa_uv_scale : packoffset(c8);\n    float4 _95_fa_time : packoffset(c9);\n    float4 _95_fa_lm_so : packoffset(c10);\n    float4 _95_fa_retro : packoffset(c11);\n    float4 _95_fa_weather : packoffset(c12);\n    float4 _95_fa_weather2 : packoffset(c13);\n    float4 _95_fa_wind_a : packoffset(c14);\n    float4 _95_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _338_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _636_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _636_fa_vel_prev_vp : packoffset(c4);\n    float4 _636_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _371 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _376 = abs(weights[i]);\n        int param = _371;\n        r0 += (fa_pal_texel(param) * _376);\n        int param_1 = _371 + 1;\n        r1 += (fa_pal_texel(param_1) * _376);\n        int param_2 = _371 + 2;\n        r2 += (fa_pal_texel(param_2) * _376);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _95_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _923 = { mul(float4(position, 1.0f), model).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _923;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _102 = _95_fa_retro.x > 0.0f;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0f;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95_fa_retro.x * _95_fa_retro.y, _95_fa_retro.x) * 0.5f;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / _127.xx) * _123) + 0.5f.xx) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _151;\n    if (_95_fa_retro.z > 0.5f)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_338_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _497 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _502 = abs(weights[i]);\n        int param = _497;\n        r0 += (fa_prev_pal_texel(param) * _502);\n        int param_1 = _497 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * _502);\n        int param_2 = _497 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * _502);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _825 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_825, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _640;\n    if (has_prev)\n    {\n        _640 = _636_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _640 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _930 = _655.world_pos;\n    float4 _666 = float4(_930, 1.0f);\n    fa_world_pos = _930;\n    fa_world_normal = _655.world_normal;\n    fa_world_tangent = _655.world_tangent;\n    fa_vertex_color = _655.color;\n    float4 _685 = mul(_666, _95_fa_view_proj);\n    float4 clip = _685;\n    float4 param_6 = _685;\n    float4 _691 = fa_retro_snap(param_6);\n    clip = _691;\n    float2 param_7 = _655.uv;\n    float4 param_8 = _691;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_666, _95_fa_light_vp).z;\n    fa_pre_r0 = float3(_95_fa_light_vp[0].x, _95_fa_light_vp[1].x, _95_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95_fa_light_vp[0].y, _95_fa_light_vp[1].y, _95_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95_fa_light_vp[0].z, _95_fa_light_vp[1].z, _95_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_640)\n    {\n        float4 _755 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_666, _636_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_930 + mul(_755, fa_prev_model()).xyz) - mul(_755, model).xyz, 1.0f), _636_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _885 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_885, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _126_fa_view_proj : packoffset(c0);\n    row_major float4x4 _126_fa_light_vp : packoffset(c4);\n    float4 _126_fa_uv_scale : packoffset(c8);\n    float4 _126_fa_time : packoffset(c9);\n    float4 _126_fa_lm_so : packoffset(c10);\n    float4 _126_fa_retro : packoffset(c11);\n    float4 _126_fa_weather : packoffset(c12);\n    float4 _126_fa_weather2 : packoffset(c13);\n    float4 _126_fa_wind_a : packoffset(c14);\n    float4 _126_fa_wind_b : packoffset(c15);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _369_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1056_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1056_fa_vel_prev_vp : packoffset(c4);\n    float4 _1056_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _628 = int(_369_fa_skin_info.y);\n    return (_628 == (-2)) ? fa_anim_header : _628;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _638 = fa_morph_header();\n    if (_638 < 0)\n    {\n        return;\n    }\n    int param = _638;\n    float4 _647 = fa_pal_texel(param);\n    int _653 = min(int(_647.x), 64);\n    int _657 = int(_647.y);\n    int _662 = max(int(_647.z), 1);\n    int _666 = int(_647.w);\n    int _669 = _666 & 1;\n    int _670 = 1 + _669;\n    int _674 = _670 + ((_666 >> 1) & 1);\n    if (gl_VertexIndex >= _657)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _714;\n    for (int i = 0; i < _653; i++)\n    {\n        int param_1 = (_638 + 1) + (i >> 1);\n        float4 _709 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _714 = _709.xy;\n        }\n        else\n        {\n            _714 = _709.zw;\n        }\n        int _732 = ((int(_714.x) * _657) + gl_VertexIndex) * _674;\n        int param_2 = _732;\n        int param_3 = _662;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _714.y);\n        if (shading)\n        {\n            if (_669 != 0)\n            {\n                int param_4 = _732 + 1;\n                int param_5 = _662;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _714.y);\n            }\n            if ((_666 & 2) != 0)\n            {\n                int param_6 = _732 + _670;\n                int param_7 = _662;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _714.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _791 = tangent;\n    float3 _793 = _791.xyz + dt;\n    tangent.x = _793.x;\n    tangent.y = _793.y;\n    tangent.z = _793.z;\n    bool _807;\n    if (shading)\n    {\n        _807 = int(_369_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _807 = shading;\n    }\n    if (_807)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_666 & 2) != 0)\n        {\n            float4 _823 = tangent;\n            float4 _825 = tangent;\n            float4 _830 = tangent;\n            float3 _832 = _830.xyz * rsqrt(max(dot(_823.xyz, _825.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _832.x;\n            tangent.y = _832.y;\n            tangent.z = _832.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_369_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _402 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _407 = abs(weights[i]);\n        int param = _402;\n        r0 += (fa_pal_texel(param) * _407);\n        int param_1 = _402 + 1;\n        r1 += (fa_pal_texel(param_1) * _407);\n        int param_2 = _402 + 2;\n        r2 += (fa_pal_texel(param_2) * _407);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _126_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1360 = { mul(float4(position, 1.0f), model).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _126_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1360;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _133 = _126_fa_retro.x > 0.0f;\n    bool _140;\n    if (_133)\n    {\n        _140 = p.w > 0.0f;\n    }\n    else\n    {\n        _140 = _133;\n    }\n    if (_140)\n    {\n        float2 _154 = float2(_126_fa_retro.x * _126_fa_retro.y, _126_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_126_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_369_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _528 = base + ((int((joints[i] * 255.0f) + 0.5f) + ((weights[i] < 0.0f) ? 256 : 0)) * 3);\n        float _533 = abs(weights[i]);\n        int param = _528;\n        r0 += (fa_prev_pal_texel(param) * _533);\n        int param_1 = _528 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * _533);\n        int param_2 = _528 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * _533);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _859 = fa_pal_texel(param);\n    int _864 = min(int(_859.x), 64);\n    int _868 = int(_859.y);\n    int _873 = max(int(_859.z), 1);\n    int _877 = int(_859.w);\n    int _885 = (1 + (_877 & 1)) + ((_877 >> 1) & 1);\n    if (gl_VertexIndex >= _868)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _916;\n    for (int i = 0; i < _864; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _911 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _916 = _911.xy;\n        }\n        else\n        {\n            _916 = _911.zw;\n        }\n        int param_2 = ((int(_916.x) * _868) + gl_VertexIndex) * _885;\n        int param_3 = _873;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _916.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _952 = int(_369_fa_skin_info.z);\n    int hp = _952;\n    if (_952 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1244 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1244, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1060;\n    if (has_prev)\n    {\n        _1060 = _1056_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1060 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1075 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1367 = _1075.world_pos;\n    float4 _1086 = float4(_1367, 1.0f);\n    fa_world_pos = _1367;\n    fa_world_normal = _1075.world_normal;\n    fa_world_tangent = _1075.world_tangent;\n    fa_vertex_color = _1075.color;\n    float4 _1105 = mul(_1086, _126_fa_view_proj);\n    float4 clip = _1105;\n    float4 param_6 = _1105;\n    float4 _1111 = fa_retro_snap(param_6);\n    clip = _1111;\n    float2 param_7 = _1075.uv;\n    float4 param_8 = _1111;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1086, _126_fa_light_vp).z;\n    fa_pre_r0 = float3(_126_fa_light_vp[0].x, _126_fa_light_vp[1].x, _126_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_126_fa_light_vp[0].y, _126_fa_light_vp[1].y, _126_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_126_fa_light_vp[0].z, _126_fa_light_vp[1].z, _126_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1060)\n    {\n        float4 _1174 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1086, _1056_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1367 + mul(_1174, fa_prev_model()).xyz) - mul(_1174, model).xyz, 1.0f), _1056_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1326 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1326, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
